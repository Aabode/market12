-- Administrator and moderation backend.
-- Run after 20270101000600_security_privacy.sql.
--
-- There is deliberately no default administrator and no client-writable role
-- table. Operators assign administrators through the Supabase dashboard/SQL as
-- a trusted backend operation. PostgREST clients receive only the boolean
-- result of is_admin(); they cannot read or modify admin_users.
--
-- Migration 200 creates the minimal allowlist so is_admin() exists while the
-- earlier policies are installed. These additive ALTERs also upgrade that
-- minimal table without relying on CREATE TABLE IF NOT EXISTS to add columns.

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  disabled_at timestamptz,
  disabled_by uuid references auth.users(id) on delete set null,
  disabled_reason text
);
alter table public.admin_users
  add column if not exists created_by uuid references auth.users(id) on delete set null;
alter table public.admin_users
  add column if not exists disabled_at timestamptz;
alter table public.admin_users
  add column if not exists disabled_by uuid references auth.users(id) on delete set null;
alter table public.admin_users
  add column if not exists disabled_reason text;
do $admin_reason_check$
begin
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.admin_users'::regclass
      and conname = 'admin_users_disabled_reason_length'
  ) then
    alter table public.admin_users
      add constraint admin_users_disabled_reason_length check (
        disabled_reason is null or char_length(disabled_reason) <= 2000
      );
  end if;
end;
$admin_reason_check$;

create table if not exists public.account_moderations (
  user_id uuid primary key references auth.users(id) on delete cascade,
  report_id uuid references public.reports(id) on delete set null,
  status text not null default 'active'
    check (status in ('active', 'suspended')),
  reason text check (reason is null or char_length(reason) <= 2000),
  moderated_by uuid references auth.users(id) on delete set null,
  moderated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.account_moderations
  add column if not exists report_id uuid references public.reports(id) on delete set null;

-- A report has exactly one target. Existing advertisement reports remain
-- valid; account reports use reported_user_id and cannot target an ad as well.
alter table public.reports
  add column if not exists reported_user_id uuid;
alter table public.reports alter column advertisement_id drop not null;
do $report_target_constraints$
begin
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.reports'::regclass
      and conname = 'reports_exactly_one_target'
  ) then
    alter table public.reports
      add constraint reports_exactly_one_target check (
        (advertisement_id is not null and reported_user_id is null)
        or (advertisement_id is null and reported_user_id is not null)
      );
  end if;
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.reports'::regclass
      and conname = 'reports_reported_user_fkey'
  ) then
    alter table public.reports
      add constraint reports_reported_user_fkey
      foreign key (reported_user_id) references auth.users(id) on delete cascade;
  end if;
end;
$report_target_constraints$;
create unique index if not exists reports_account_reporter_reason_unique
  on public.reports (reporter_id, reported_user_id, reason)
  where reported_user_id is not null;
create index if not exists reports_reported_user_status_idx
  on public.reports (reported_user_id, status, created_at desc);

alter table public.admin_users enable row level security;
alter table public.account_moderations enable row level security;

-- Role assignment and account-moderation writes are backend-only. Authenticated
-- users can read account_moderations only through the admin RLS policy below;
-- they have no table privileges on admin_users.
revoke all on public.admin_users from public;
revoke all on public.admin_users from anon, authenticated;
revoke all on public.account_moderations from public;
revoke all on public.account_moderations from anon, authenticated;
grant select on public.account_moderations to authenticated;
grant select, insert, update, delete on public.admin_users,
  public.account_moderations to service_role;

-- The database role table is authoritative. app_metadata/user_metadata and
-- Flutter state are not administrator credentials. A suspended administrator
-- loses administrative access as well.
create or replace function public.is_admin()
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    return false;
  end if;
  if exists (
    select 1
    from public.account_moderations m
    where m.user_id = v_user_id and m.status = 'suspended'
  ) then
    return false;
  end if;
  return exists (
    select 1
    from public.admin_users a
    where a.user_id = v_user_id and a.disabled_at is null
  );
end;
$$;

revoke all on function public.is_admin() from public;
revoke all on function public.is_admin() from anon, authenticated, service_role;
grant execute on function public.is_admin() to authenticated, service_role;

-- Do not rely on legacy policy names during an upgrade. Remove any remaining
-- administrator policy whose expression directly trusts a JWT claim. Owner and
-- participant policies based on auth.uid() are deliberately left untouched.
do $remove_legacy_jwt_admin_policies$
declare
  r record;
begin
  for r in
    select schemaname, tablename, policyname, qual, with_check
    from pg_policies
    where (
        (schemaname = 'public' and tablename in (
          'provinces', 'cities', 'user_locations', 'categories',
          'advertisements', 'reports', 'profiles', 'advertisement_images',
          'account_moderations', 'admin_users'
        ))
        or (schemaname = 'storage' and tablename = 'objects')
      )
      and (
        coalesce(qual, '') ilike '%auth.jwt%'
        or coalesce(with_check, '') ilike '%auth.jwt%'
        or coalesce(qual, '') ilike '%request.jwt%'
        or coalesce(with_check, '') ilike '%request.jwt%'
      )
      and (
        coalesce(qual, '') ilike '%admin%'
        or coalesce(with_check, '') ilike '%admin%'
      )
  loop
    execute format(
      'drop policy %I on %I.%I',
      r.policyname, r.schemaname, r.tablename
    );
  end loop;
end;
$remove_legacy_jwt_admin_policies$;

-- Replace the legacy JWT-claim policies with the database-backed helper.
drop policy if exists "Admins manage provinces" on public.provinces;
create policy "Admins manage provinces"
on public.provinces for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins manage cities" on public.cities;
create policy "Admins manage cities"
on public.cities for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins manage user locations" on public.user_locations;
drop policy if exists "Admins manage verified flags" on public.user_locations;
create policy "Admins manage user locations"
on public.user_locations for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins manage categories" on public.categories;
create policy "Admins manage categories"
on public.categories for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins manage advertisements" on public.advertisements;
create policy "Admins manage advertisements"
on public.advertisements for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins manage reports" on public.reports;
create policy "Admins manage reports"
on public.reports for all to authenticated
using (public.is_admin())
with check (public.is_admin());

-- Administrators need to review the non-credential profile and image metadata
-- of reported accounts and of advertisements awaiting moderation. These are
-- additional SELECT policies; owners and public readers keep their existing
-- policies, and no Auth email/password data is copied into public profiles.
drop policy if exists "Admins read profiles" on public.profiles;
create policy "Admins read profiles"
on public.profiles for select to authenticated
using (public.is_admin());

drop policy if exists "Admins read advertisement images" on public.advertisement_images;
create policy "Admins read advertisement images"
on public.advertisement_images for select to authenticated
using (public.is_admin());

drop policy if exists "Admins read private marketplace images" on storage.objects;
create policy "Admins read private marketplace images"
on storage.objects for select to authenticated
using (
  bucket_id in ('advertisement-images', 'profile-images')
  and public.is_admin()
);

drop policy if exists "Admins read account moderations" on public.account_moderations;
create policy "Admins read account moderations"
on public.account_moderations for select to authenticated
using (public.is_admin());

-- Replace the advertisement-only report validator with one that understands
-- both target types. The table constraint enforces exactly one target; this
-- trigger additionally prevents forged reporters, self-reports, and reports of
-- unapproved ads. It remains security invoker so caller identity is not
-- confused with the migration/backend role.
create or replace function public.validate_and_protect_report()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_trusted boolean := current_user in ('postgres', 'service_role', 'supabase_admin');
begin
  if auth.uid() is null and current_user not in ('postgres', 'service_role', 'supabase_admin') then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if not v_trusted then
    v_trusted := public.is_admin();
  end if;

  if new.reason is null or new.reason not in (
    'spam', 'fraud', 'prohibited_item', 'inappropriate_content', 'other'
  ) then
    raise exception 'Invalid report reason';
  end if;
  if new.details is not null and char_length(new.details) > 2000 then
    raise exception 'Report details are too long';
  end if;

  if tg_op = 'INSERT' then
    -- This check applies to administrators too: an admin RPC must not be able
    -- to fabricate a report attributed to another user.
    if auth.uid() is not null and new.reporter_id <> auth.uid() then
      raise exception 'Reporters can only submit their own reports'
        using errcode = '42501';
    end if;

    if new.advertisement_id is not null then
      if new.reported_user_id is not null then
        raise exception 'A report must have exactly one target';
      end if;
      if auth.uid() is not null and not exists (
        select 1 from public.advertisements a
        where a.id = new.advertisement_id and a.status = 'approved'
      ) then
        raise exception 'Reports require an approved advertisement';
      end if;
      if auth.uid() is not null and exists (
        select 1 from public.advertisements a
        where a.id = new.advertisement_id and a.owner_id = auth.uid()
      ) then
        raise exception 'Owners cannot report their own advertisements';
      end if;
    else
      if new.reported_user_id is null then
        raise exception 'A report must have exactly one target';
      end if;
      if auth.uid() is not null and new.reported_user_id = auth.uid() then
        raise exception 'Users cannot report their own account';
      end if;
      -- The reported_user_id foreign key verifies that the Auth account exists
      -- without exposing auth.users to the reporting client.
    end if;
  end if;

  if tg_op = 'UPDATE' then
    if new.id is distinct from old.id
      or new.reporter_id is distinct from old.reporter_id
      or new.advertisement_id is distinct from old.advertisement_id
      or new.reported_user_id is distinct from old.reported_user_id
      or new.reason is distinct from old.reason
      or new.details is distinct from old.details
      or new.created_at is distinct from old.created_at then
      raise exception 'Report identity and content cannot be changed';
    end if;
    if not v_trusted and (
      new.status is distinct from old.status
      or new.reviewed_by is distinct from old.reviewed_by
      or new.reviewed_at is distinct from old.reviewed_at
    ) then
      raise exception 'Only administrators can review reports';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists reports_validate_and_protect on public.reports;
create trigger reports_validate_and_protect
before insert or update on public.reports
for each row execute function public.validate_and_protect_report();

-- Reporters can insert only their own report and only for an approved ad or a
-- different Auth account. There is still no reporter SELECT policy.
drop policy if exists "Users submit own reports" on public.reports;
create policy "Users submit own reports"
on public.reports for insert to authenticated
with check (
  reporter_id = (select auth.uid())
  and (
    (
      advertisement_id is not null
      and reported_user_id is null
      and exists (
        select 1 from public.advertisements a
        where a.id = advertisement_id
          and a.status = 'approved'
          and a.owner_id <> (select auth.uid())
      )
    )
    or (
      advertisement_id is null
      and reported_user_id is not null
      and reported_user_id <> (select auth.uid())
    )
  )
);

-- disabled is a server-enforced, non-public advertisement state. archived remains
-- supported for compatibility with existing rows, but new disable operations use
-- disabled so the reason and timestamp are explicit.
alter table public.advertisements add column if not exists disabled_at timestamptz;
alter table public.advertisements drop constraint if exists advertisements_status_check;
alter table public.advertisements add constraint advertisements_status_check check (
  status in ('draft', 'pending', 'approved', 'rejected', 'archived', 'sold', 'disabled')
);
create index if not exists advertisements_disabled_idx
  on public.advertisements (disabled_at)
  where status = 'disabled';

-- The earlier moderation trigger still protects ownership and the other
-- moderation fields. This companion trigger protects the new disabled state and
-- timestamp, including direct table updates rather than only the RPC below.
create or replace function public.protect_advertisement_disabled()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_trusted boolean := current_user in ('postgres', 'service_role', 'supabase_admin');
begin
  if auth.uid() is null and current_user not in ('postgres', 'service_role', 'supabase_admin') then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if not v_trusted then
    v_trusted := public.is_admin();
  end if;

  if tg_op = 'INSERT' then
    if new.status = 'disabled' and not v_trusted then
      raise exception 'Only administrators can disable advertisements';
    end if;
    if new.status = 'disabled' then
      new.disabled_at := coalesce(new.disabled_at, now());
      new.is_featured := false;
    else
      new.disabled_at := null;
    end if;
    return new;
  end if;

  if not v_trusted and (
    old.status = 'disabled'
    or new.status = 'disabled'
    or new.disabled_at is distinct from old.disabled_at
  ) then
    raise exception 'Only administrators can change disabled advertisements';
  end if;

  if new.status = 'disabled' then
    new.disabled_at := coalesce(new.disabled_at, now());
    new.published_at := null;
    new.approved_at := null;
    new.rejected_at := null;
    new.is_featured := false;
  else
    -- disabled_at is meaningful only with the disabled state, even for a
    -- trusted direct update that supplies an inconsistent row.
    new.disabled_at := null;
  end if;
  return new;
end;
$$;

drop trigger if exists advertisements_protect_disabled on public.advertisements;
create trigger advertisements_protect_disabled
before insert or update on public.advertisements
for each row execute function public.protect_advertisement_disabled();

-- Explicit, audited advertisement moderation. The security-definer function
-- checks the database administrator before bypassing RLS; clients cannot supply
-- an actor ID or bypass the check by calling the function directly.
create or replace function public.moderate_advertisement(
  p_advertisement_id uuid,
  p_status text,
  p_moderation_note text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin_id uuid := auth.uid();
  v_status text;
  v_count integer;
begin
  if v_admin_id is null or not public.is_admin() then
    raise exception 'Administrator access required' using errcode = '42501';
  end if;

  -- archived was the original compatibility value for a hidden advertisement.
  v_status := case when p_status = 'archived' then 'disabled' else p_status end;
  if v_status is null or v_status not in ('pending', 'approved', 'rejected', 'disabled') then
    raise exception 'Invalid advertisement moderation status';
  end if;
  if p_moderation_note is not null and char_length(p_moderation_note) > 2000 then
    raise exception 'Moderation note is too long';
  end if;

  update public.advertisements
  set status = v_status,
      moderation_note = case
        when v_status = 'approved' then null
        else nullif(btrim(p_moderation_note), '')
      end,
      approved_at = case
        when v_status = 'approved' then coalesce(approved_at, now())
        else null
      end,
      rejected_at = case
        when v_status = 'rejected' then coalesce(rejected_at, now())
        else null
      end,
      published_at = case
        when v_status = 'approved' then coalesce(published_at, now())
        else null
      end,
      disabled_at = case
        when v_status = 'disabled' then coalesce(disabled_at, now())
        else null
      end,
      is_featured = case
        when v_status = 'approved' then is_featured
        else false
      end
  where id = p_advertisement_id;
  get diagnostics v_count = row_count;
  if v_count = 0 then
    raise exception 'Advertisement not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Review report state without allowing a client to choose another reviewer.
create or replace function public.review_report(
  p_report_id uuid,
  p_status text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin_id uuid := auth.uid();
  v_count integer;
begin
  if v_admin_id is null or not public.is_admin() then
    raise exception 'Administrator access required' using errcode = '42501';
  end if;
  if p_status is null or p_status not in ('open', 'reviewed', 'resolved', 'dismissed') then
    raise exception 'Invalid report review status';
  end if;

  update public.reports
  set status = p_status,
      reviewed_by = case when p_status = 'open' then null else v_admin_id end,
      reviewed_at = case when p_status = 'open' then null else now() end,
      updated_at = now()
  where id = p_report_id;
  get diagnostics v_count = row_count;
  if v_count = 0 then
    raise exception 'Report not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Suspend/reactivate an account identified by an explicit account report.
-- Suspension requires an open/reviewed report and disables all of that user's
-- advertisements, revokes available Auth sessions, and sets banned_until when
-- the Supabase Auth schema provides it. Reactivation requires a report or an
-- existing suspension and does not automatically republish advertisements.
create or replace function public.moderate_reported_account(
  p_user_id uuid,
  p_action text,
  p_reason text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin_id uuid := auth.uid();
  v_report_id uuid;
begin
  if v_admin_id is null or not public.is_admin() then
    raise exception 'Administrator access required' using errcode = '42501';
  end if;
  if p_user_id is null or p_user_id = v_admin_id then
    raise exception 'Cannot moderate this account';
  end if;
  -- Protect every administrator, including a temporarily disabled one.
  if exists (
    select 1 from public.admin_users a
    where a.user_id = p_user_id
  ) then
    raise exception 'Administrator accounts cannot be moderated through this RPC';
  end if;
  if p_action is null or p_action not in ('suspend', 'reactivate') then
    raise exception 'Invalid account moderation action';
  end if;
  if p_reason is not null and char_length(p_reason) > 2000 then
    raise exception 'Account moderation reason is too long';
  end if;
  if not exists (select 1 from auth.users u where u.id = p_user_id) then
    raise exception 'Account not found' using errcode = 'P0002';
  end if;

  -- An arbitrary Auth UUID is not enough. Suspension requires an explicit
  -- account report that is still actionable; reactivation requires either an
  -- existing suspension or any report that identifies this account.
  if p_action = 'suspend' then
    select r.id into v_report_id
    from public.reports r
    where r.reported_user_id = p_user_id
      and r.status in ('open', 'reviewed')
    order by r.created_at desc, r.id desc
    limit 1;
    if v_report_id is null then
      raise exception 'An open or reviewed account report is required'
        using errcode = 'P0002';
    end if;
  elsif not exists (
    select 1 from public.account_moderations m
    where m.user_id = p_user_id and m.status = 'suspended'
  ) and not exists (
    select 1 from public.reports r where r.reported_user_id = p_user_id
  ) then
    raise exception 'An account report is required'
      using errcode = 'P0002';
  end if;

  if p_action = 'suspend' then
    insert into public.account_moderations (
      user_id, report_id, status, reason, moderated_by, moderated_at, updated_at
    ) values (
      p_user_id, v_report_id, 'suspended', nullif(btrim(p_reason), ''),
      v_admin_id, now(), now()
    )
    on conflict (user_id) do update set
      report_id = excluded.report_id,
      status = 'suspended',
      reason = excluded.reason,
      moderated_by = excluded.moderated_by,
      moderated_at = now(),
      updated_at = now();

    update public.advertisements
    set status = 'disabled',
        disabled_at = now(),
        published_at = null,
        approved_at = null,
        rejected_at = null,
        moderation_note = case
          when p_reason is null or btrim(p_reason) = '' then moderation_note
          else left(p_reason, 2000)
        end,
        is_featured = false
    where owner_id = p_user_id and status <> 'disabled';

    if to_regclass('auth.refresh_tokens') is not null then
      execute 'delete from auth.refresh_tokens where user_id = $1' using p_user_id;
    end if;
    if to_regclass('auth.sessions') is not null then
      execute 'delete from auth.sessions where user_id = $1' using p_user_id;
    end if;
    if exists (
      select 1 from information_schema.columns
      where table_schema = 'auth' and table_name = 'users'
        and column_name = 'banned_until'
    ) then
      execute 'update auth.users set banned_until = now() where id = $1' using p_user_id;
    end if;
  else
    select r.id into v_report_id
    from public.reports r
    where r.reported_user_id = p_user_id
    order by r.created_at desc, r.id desc
    limit 1;
    insert into public.account_moderations (
      user_id, report_id, status, reason, moderated_by, moderated_at, updated_at
    ) values (
      p_user_id, v_report_id, 'active', null, v_admin_id, now(), now()
    )
    on conflict (user_id) do update set
      report_id = coalesce(account_moderations.report_id, excluded.report_id),
      status = 'active',
      reason = null,
      moderated_by = excluded.moderated_by,
      moderated_at = now(),
      updated_at = now();

    if exists (
      select 1 from information_schema.columns
      where table_schema = 'auth' and table_name = 'users'
        and column_name = 'banned_until'
    ) then
      execute 'update auth.users set banned_until = null where id = $1' using p_user_id;
    end if;
  end if;
end;
$$;

revoke all on function public.moderate_advertisement(uuid, text, text) from public;
revoke all on function public.moderate_advertisement(uuid, text, text)
  from anon, authenticated, service_role;
grant execute on function public.moderate_advertisement(uuid, text, text)
  to authenticated, service_role;

revoke all on function public.review_report(uuid, text) from public;
revoke all on function public.review_report(uuid, text)
  from anon, authenticated, service_role;
grant execute on function public.review_report(uuid, text)
  to authenticated, service_role;

revoke all on function public.moderate_reported_account(uuid, text, text) from public;
revoke all on function public.moderate_reported_account(uuid, text, text)
  from anon, authenticated, service_role;
grant execute on function public.moderate_reported_account(uuid, text, text)
  to authenticated, service_role;

-- Suspended users cannot create or edit marketplace data, including private
-- image objects, even if an already-issued access token is still valid. Deletes
-- are intentionally not guarded so users can clean up their data and the
-- self-service account-deletion cascade can still complete.
create or replace function public.guard_suspended_account()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is not null and exists (
    select 1 from public.account_moderations m
    where m.user_id = v_user_id and m.status = 'suspended'
  ) then
    raise exception 'Account is suspended' using errcode = '42501';
  end if;
  return new;
end;
$$;

do $account_moderation_guards$
declare
  target_table text;
begin
  foreach target_table in array array[
    'profiles', 'categories', 'provinces', 'cities', 'user_locations',
    'advertisements', 'advertisement_images', 'favorites', 'conversations',
    'messages', 'reports', 'notifications'
  ]
  loop
    execute format(
      'drop trigger if exists account_moderation_guard on public.%I', target_table
    );
    execute format(
      'create trigger account_moderation_guard before insert or update on public.%I '
      || 'for each row execute function public.guard_suspended_account()',
      target_table
    );
  end loop;
end;
$account_moderation_guards$;

drop trigger if exists account_moderation_guard on storage.objects;
create trigger account_moderation_guard
before insert or update on storage.objects
for each row execute function public.guard_suspended_account();
