-- Security and privacy hardening.
-- Run after 20270101000500_realtime_authorization.sql (or after the core
-- migrations when the provisional Realtime migration is not used).
--
-- Client roles never decide identity or ownership in this migration. The
-- database uses auth.uid()/auth.jwt(), RLS, and checked security-definer RPCs.
-- Trigger guards require a JWT subject for client roles; only postgres,
-- service_role, and supabase_admin may perform backend work without one.
-- No service-role key or other secret is stored in the application.

-- Owners can submit draft/pending ads, but only a verified administrator (or a
-- trusted backend role) can approve/reject them or change moderation fields.
create or replace function public.protect_advertisement_moderation()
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

  if tg_op = 'UPDATE' and (
    new.id is distinct from old.id
    or new.owner_id is distinct from old.owner_id
    or new.created_at is distinct from old.created_at
  ) then
    raise exception 'Advertisement identity and ownership cannot be changed';
  end if;

  if not v_trusted then
    if tg_op = 'INSERT' then
      if new.status not in ('draft', 'pending') then
        raise exception 'Only administrators can moderate advertisements';
      end if;
      new.created_at := now();
      new.updated_at := now();
      new.approved_at := null;
      new.rejected_at := null;
      new.moderation_note := null;
      new.published_at := null;
      new.is_featured := false;
    else
      if new.status in ('approved', 'rejected')
        and new.status is distinct from old.status then
        raise exception 'Only administrators can moderate advertisements';
      end if;
      if new.approved_at is distinct from old.approved_at
        or new.rejected_at is distinct from old.rejected_at
        or new.moderation_note is distinct from old.moderation_note
        or new.published_at is distinct from old.published_at
        or new.is_featured is distinct from old.is_featured then
        raise exception 'Only administrators can change moderation fields';
      end if;
    end if;
  elsif tg_op = 'INSERT' and new.status = 'approved' then
    new.approved_at := coalesce(new.approved_at, now());
    new.published_at := coalesce(new.published_at, now());
  elsif tg_op = 'UPDATE' and new.status = 'approved'
    and old.status is distinct from new.status then
    new.approved_at := now();
    new.published_at := coalesce(new.published_at, now());
  elsif tg_op = 'UPDATE' and new.status = 'rejected'
    and old.status is distinct from new.status then
    new.rejected_at := now();
  end if;

  -- RLS is row-based, not column-based. Keep internal moderation notes off
  -- approved rows so a public SELECT * cannot disclose them; owners can still
  -- see notes on their own pending/rejected/draft rows.
  if new.status = 'approved' then
    new.moderation_note := null;
  end if;
  if char_length(coalesce(new.moderation_note, '')) > 2000 then
    raise exception 'Moderation note is too long';
  end if;
  return new;
end;
$$;

drop trigger if exists advertisements_protect_moderation on public.advertisements;
create trigger advertisements_protect_moderation
before insert or update on public.advertisements
for each row execute function public.protect_advertisement_moderation();

-- A conversation is shared by two people. Participants can read it and start
-- it, but cannot rewrite its participants or delete it for the other person.
-- send_message remains the only client-reachable operation that touches its
-- last_message_at field, through a checked security-definer RPC.
create or replace function public.protect_conversation()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_owner_id uuid;
  v_status text;
begin
  if auth.uid() is null and current_user not in ('postgres', 'service_role', 'supabase_admin') then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  if tg_op = 'INSERT' then
    if auth.uid() is not null and new.buyer_id <> auth.uid() then
      raise exception 'Only the buyer can start a conversation';
    end if;
    select a.owner_id, a.status into v_owner_id, v_status
    from public.advertisements a
    where a.id = new.advertisement_id;
    if v_owner_id is null or new.seller_id <> v_owner_id then
      raise exception 'Conversation seller does not own the advertisement';
    end if;
    if auth.uid() is not null and v_status <> 'approved' then
      raise exception 'Conversation requires an approved advertisement';
    end if;
  end if;

  if tg_op = 'UPDATE' and (
    new.id is distinct from old.id
    or new.advertisement_id is distinct from old.advertisement_id
    or new.buyer_id is distinct from old.buyer_id
    or new.seller_id is distinct from old.seller_id
    or new.created_at is distinct from old.created_at
  ) then
    raise exception 'Conversation identity and participants cannot be changed';
  end if;
  return new;
end;
$$;

drop trigger if exists conversations_protect_participants on public.conversations;
create trigger conversations_protect_participants
before insert or update on public.conversations
for each row execute function public.protect_conversation();

drop policy if exists "Participants update conversations" on public.conversations;
drop policy if exists "Participants delete conversations" on public.conversations;
revoke update, delete on public.conversations from authenticated;

-- Message content is immutable to recipients. Senders may correct their own
-- body, while only the other participant may change read_at. Identity fields
-- remain immutable for every role.
create or replace function public.protect_message()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_buyer_id uuid;
  v_seller_id uuid;
  v_recipient_id uuid;
begin
  if auth.uid() is null and current_user not in ('postgres', 'service_role', 'supabase_admin') then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  if tg_op = 'INSERT' then
    if new.body is null or char_length(btrim(new.body)) not between 1 and 5000 then
      raise exception 'Message body must contain between 1 and 5000 characters';
    end if;
    if auth.uid() is not null then
      if new.sender_id <> auth.uid() or not exists (
        select 1 from public.conversations c
        where c.id = new.conversation_id
          and new.sender_id in (c.buyer_id, c.seller_id)
      ) then
        raise exception 'Message sender is not a conversation participant';
      end if;
    end if;
  end if;

  if tg_op = 'UPDATE' then
    if new.id is distinct from old.id
      or new.conversation_id is distinct from old.conversation_id
      or new.sender_id is distinct from old.sender_id
      or new.created_at is distinct from old.created_at then
      raise exception 'Message identity cannot be changed';
    end if;

    -- The guard above permits a missing JWT subject only for backend roles.
    -- Anonymous clients have no message UPDATE privilege or policy.
    if auth.uid() is not null then
      select c.buyer_id, c.seller_id into v_buyer_id, v_seller_id
      from public.conversations c
      where c.id = old.conversation_id;
      if not found then
        raise exception 'Conversation not found';
      end if;
      v_recipient_id := case
        when old.sender_id = v_buyer_id then v_seller_id
        else v_buyer_id
      end;
      if new.body is distinct from old.body
        and auth.uid() is distinct from old.sender_id then
        raise exception 'Only the sender can edit a message';
      end if;
      if new.read_at is distinct from old.read_at
        and auth.uid() is distinct from v_recipient_id then
        raise exception 'Only the recipient can change read state';
      end if;
      if old.read_at is not null and new.read_at is null then
        raise exception 'Read state cannot be reopened';
      end if;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists messages_protect_message on public.messages;
create trigger messages_protect_message
before insert or update on public.messages
for each row execute function public.protect_message();

-- Reports use a closed reason vocabulary and bounded details. Reporters cannot
-- edit report content; administrators can change only review state/metadata.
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
  if tg_op = 'INSERT' and auth.uid() is not null and exists (
    select 1 from public.advertisements a
    where a.id = new.advertisement_id and a.owner_id = auth.uid()
  ) then
    raise exception 'Owners cannot report their own advertisements';
  end if;

  if tg_op = 'UPDATE' then
    if new.id is distinct from old.id
      or new.reporter_id is distinct from old.reporter_id
      or new.advertisement_id is distinct from old.advertisement_id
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

drop policy if exists "Users submit own reports" on public.reports;
create policy "Users submit own reports"
on public.reports for insert to authenticated
with check (
  reporter_id = (select auth.uid())
  and exists (
    select 1 from public.advertisements a
    where a.id = advertisement_id
      and a.status = 'approved'
      and a.owner_id <> (select auth.uid())
  )
);

-- Profiles remain private to their owner. These checks supplement the existing
-- avatar-path trigger and table constraints without adding email/password data.
create or replace function public.protect_profile()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if auth.uid() is null and current_user not in ('postgres', 'service_role', 'supabase_admin') then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  if tg_op = 'UPDATE' and (
    new.id is distinct from old.id or new.created_at is distinct from old.created_at
  ) then
    raise exception 'Profile identity cannot be changed';
  end if;
  if new.full_name is not null and char_length(new.full_name) > 120 then
    raise exception 'Full name is too long';
  end if;
  if new.phone is not null and char_length(new.phone) > 40 then
    raise exception 'Phone number is too long';
  end if;
  if new.bio is not null and char_length(new.bio) > 2000 then
    raise exception 'Bio is too long';
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_security_privacy on public.profiles;
create trigger profiles_security_privacy
before insert or update on public.profiles
for each row execute function public.protect_profile();

drop policy if exists "Public profiles are readable" on public.profiles;
drop policy if exists "Users delete own profile" on public.profiles;
revoke all on public.profiles from anon;
revoke all on public.conversations, public.messages, public.reports,
  public.notifications from anon;
revoke insert, update, delete on public.advertisements,
  public.advertisement_images, public.favorites, public.categories from anon;
revoke delete on public.profiles from authenticated;

-- Notifications are recipient-only and are inserted by database triggers, not
-- by clients. Keep that invariant even if a legacy grant is present.
drop policy if exists "Users insert own notifications" on public.notifications;
revoke insert on public.notifications from authenticated;

-- Do not let a legacy FULL replica identity copy private old rows into
-- Postgres Changes DELETE payloads. INSERT/UPDATE still carry the new row;
-- DELETE is not subscribed by the app and must be handled by an authorized
-- refetch because Realtime cannot apply table RLS to deleted rows.
alter table public.messages replica identity default;
alter table public.conversations replica identity default;
alter table public.notifications replica identity default;

-- Clean up notes on rows that may already be publicly readable. New approved
-- rows are cleared by the trigger above as well.
update public.advertisements
set moderation_note = null
where status = 'approved' and moderation_note is not null;

-- Immediate, explicit self-service account deletion. The RPC checks the JWT
-- identity in PostgreSQL; the client cannot supply another user's ID. It removes
-- app-owned private Storage objects, public/profile rows (with cascades),
-- Auth sessions/refresh tokens when present, and finally the Auth user. Any
-- failure rolls back the whole transaction.
create or replace function public.delete_own_account(p_confirmation text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if p_confirmation is distinct from 'DELETE MY ACCOUNT' then
    raise exception 'Confirmation phrase does not match';
  end if;

  -- Revoke Auth sessions explicitly on Supabase versions that expose these
  -- tables. Delete refresh tokens first because they may reference a session.
  -- to_regclass keeps the migration usable with minimal/local Auth schemas.
  if to_regclass('auth.refresh_tokens') is not null then
    execute 'delete from auth.refresh_tokens where user_id = $1'
      using v_user_id;
  end if;
  if to_regclass('auth.sessions') is not null then
    execute 'delete from auth.sessions where user_id = $1'
      using v_user_id;
  end if;

  -- Client-created objects are restricted to these exact owner namespaces by
  -- Storage RLS. Prefix cleanup also removes legacy app-generated objects;
  -- another user's UUID namespace is never matched.
  delete from storage.objects o
  where (
    o.bucket_id = 'profile-images'
    and o.name like 'profiles/' || v_user_id::text || '/%'
  ) or (
    o.bucket_id = 'advertisement-images'
    and o.name like 'advertisements/' || v_user_id::text || '/%'
  );

  delete from public.profiles where id = v_user_id;
  delete from auth.users where id = v_user_id;
  if not found then
    raise exception 'Account not found';
  end if;
end;
$$;

revoke all on function public.delete_own_account(text) from public;
revoke all on function public.delete_own_account(text)
  from anon, authenticated, service_role;
grant execute on function public.delete_own_account(text) to authenticated;

-- Defense-in-depth documentation for operators: do not grant authenticated
-- roles direct INSERT on notifications or direct UPDATE/DELETE on conversations.
-- RLS and these privileges are both enforced by PostgreSQL.
