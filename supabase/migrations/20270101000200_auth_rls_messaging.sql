-- Authentication, row-level security, and authorized messaging.
-- Run after 20270101000100_create_marketplace_schema.sql.

-- The allowlist lives in the database and is writable only by trusted roles.
-- No JWT/app_metadata value can create an administrator or modify this table.
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admin_users enable row level security;
revoke all on public.admin_users from public, anon, authenticated, service_role;
grant select, insert, update, delete on public.admin_users to service_role;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.admin_users a where a.user_id = auth.uid()
  );
$$;

revoke all on function public.is_admin() from public;
revoke all on function public.is_admin() from anon, authenticated, service_role;
grant execute on function public.is_admin() to authenticated, service_role;

-- The allowlist has RLS enabled but no client policy. In particular, there is
-- deliberately no SELECT/INSERT/UPDATE/DELETE policy for authenticated users.

-- Location reference data uses the same database-backed administrator check.
-- Migration 700 replaces these policies again after adding suspension state.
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
create policy "Admins manage user locations"
on public.user_locations for all to authenticated
using (public.is_admin())
with check (public.is_admin());

-- Supabase Auth remains the sole identity/password store. The trigger copies
-- only non-sensitive display metadata into the public profile.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, phone)
  values (
    new.id,
    nullif(trim(coalesce(
      new.raw_user_meta_data ->> 'full_name',
      new.raw_user_meta_data ->> 'name',
      ''
    )), ''),
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'phone', '')), '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Backfill existing Auth users without reading or copying credentials.
insert into public.profiles (id, full_name, phone)
select
  u.id,
  nullif(trim(coalesce(
    u.raw_user_meta_data ->> 'full_name',
    u.raw_user_meta_data ->> 'name',
    ''
  )), ''),
  nullif(trim(coalesce(u.raw_user_meta_data ->> 'phone', '')), '')
from auth.users u
on conflict (id) do nothing;

-- Owners cannot moderate their own ads or change ownership/moderation fields.
create or replace function public.protect_advertisement_moderation()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'INSERT' then
    if not public.is_admin() then
      if new.status in ('approved', 'rejected') then
        raise exception 'Only administrators can moderate advertisements';
      end if;
      new.approved_at := null;
      new.rejected_at := null;
      new.moderation_note := null;
      new.is_featured := false;
    end if;
    return new;
  end if;

  if new.id is distinct from old.id then
    raise exception 'Advertisement ID cannot be changed';
  end if;
  if new.owner_id is distinct from old.owner_id then
    raise exception 'Advertisement ownership cannot be changed';
  end if;

  if not public.is_admin() then
    if new.status is distinct from old.status
      and new.status in ('approved', 'rejected') then
      raise exception 'Only administrators can moderate advertisements';
    end if;
    if new.approved_at is distinct from old.approved_at
      or new.rejected_at is distinct from old.rejected_at
      or new.moderation_note is distinct from old.moderation_note
      or new.is_featured is distinct from old.is_featured then
      raise exception 'Only administrators can change moderation fields';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists advertisements_protect_moderation on public.advertisements;
create trigger advertisements_protect_moderation
before insert or update on public.advertisements
for each row execute function public.protect_advertisement_moderation();

-- Conversation identity and the seller/ad relationship are immutable after
-- creation. The seller must be the current owner of the advertisement.
create or replace function public.protect_conversation()
returns trigger
language plpgsql
as $$
declare
  ad_owner_id uuid;
begin
  if tg_op = 'INSERT' then
    if auth.uid() is not null and new.buyer_id <> auth.uid() then
      raise exception 'Only the buyer can start a conversation';
    end if;
    select owner_id into ad_owner_id
    from public.advertisements
    where id = new.advertisement_id;
    if ad_owner_id is null or new.seller_id <> ad_owner_id then
      raise exception 'Conversation seller does not own the advertisement';
    end if;
  end if;

  if tg_op = 'UPDATE' and new.id is distinct from old.id then
    raise exception 'Conversation ID cannot be changed';
  end if;
  if tg_op = 'UPDATE' and (
    new.advertisement_id is distinct from old.advertisement_id
    or new.buyer_id is distinct from old.buyer_id
    or new.seller_id is distinct from old.seller_id
  ) then
    raise exception 'Conversation participants cannot be changed';
  end if;
  return new;
end;
$$;

drop trigger if exists conversations_protect_participants on public.conversations;
create trigger conversations_protect_participants
before insert or update on public.conversations
for each row execute function public.protect_conversation();

-- Participants may mark messages read, but only the sender may edit the body.
-- IDs and timestamps are immutable after insertion.
create or replace function public.protect_message()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'INSERT' and auth.uid() is not null then
    if new.sender_id <> auth.uid() or not exists (
      select 1
      from public.conversations c
      where c.id = new.conversation_id
        and new.sender_id in (c.buyer_id, c.seller_id)
    ) then
      raise exception 'Message sender is not a conversation participant';
    end if;
  end if;

  if tg_op = 'UPDATE' and new.id is distinct from old.id then
    raise exception 'Message ID cannot be changed';
  end if;

  if tg_op = 'UPDATE' then
    if new.conversation_id is distinct from old.conversation_id
      or new.sender_id is distinct from old.sender_id
      or new.created_at is distinct from old.created_at then
      raise exception 'Message identity cannot be changed';
    end if;
    if auth.uid() is distinct from old.sender_id
      and new.body is distinct from old.body then
      raise exception 'Only the sender can edit a message';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists messages_protect_message on public.messages;
create trigger messages_protect_message
before insert or update on public.messages
for each row execute function public.protect_message();

-- A user can mark a notification read, not rewrite its recipient or content.
create or replace function public.protect_notification()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'UPDATE' and new.id is distinct from old.id then
    raise exception 'Notification ID cannot be changed';
  end if;
  if tg_op = 'UPDATE' and (
    new.user_id is distinct from old.user_id
    or new.type is distinct from old.type
    or new.title is distinct from old.title
    or new.body is distinct from old.body
    or new.data is distinct from old.data
    or new.created_at is distinct from old.created_at
  ) then
    raise exception 'Notification content cannot be changed';
  end if;
  return new;
end;
$$;

drop trigger if exists notifications_protect_content on public.notifications;
create trigger notifications_protect_content
before update on public.notifications
for each row execute function public.protect_notification();

-- Profiles: own row only; no public email/profile dump.
drop policy if exists "Users read own profile" on public.profiles;
create policy "Users read own profile"
on public.profiles for select to authenticated
using ((select auth.uid()) = id);
drop policy if exists "Users create own profile" on public.profiles;
create policy "Users create own profile"
on public.profiles for insert to authenticated
with check ((select auth.uid()) = id);
drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile"
on public.profiles for update to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

-- Categories are public reference data only when active; admins maintain them.
drop policy if exists "Public active categories are readable" on public.categories;
create policy "Public active categories are readable"
on public.categories for select to anon, authenticated
using (is_active = true);
drop policy if exists "Admins manage categories" on public.categories;
create policy "Admins manage categories"
on public.categories for all to authenticated
using (public.is_admin())
with check (public.is_admin());

-- Approved ads are public. Owners can read/write only their own rows; admins
-- can moderate through the separate admin policy and moderation trigger.
drop policy if exists "Public approved advertisements are readable" on public.advertisements;
create policy "Public approved advertisements are readable"
on public.advertisements for select to anon, authenticated
using (status = 'approved');
drop policy if exists "Owners read own advertisements" on public.advertisements;
create policy "Owners read own advertisements"
on public.advertisements for select to authenticated
using (owner_id = (select auth.uid()));
drop policy if exists "Owners create own advertisements" on public.advertisements;
create policy "Owners create own advertisements"
on public.advertisements for insert to authenticated
with check (owner_id = (select auth.uid()));
drop policy if exists "Owners update own advertisements" on public.advertisements;
create policy "Owners update own advertisements"
on public.advertisements for update to authenticated
using (owner_id = (select auth.uid()))
with check (owner_id = (select auth.uid()));
drop policy if exists "Owners delete own advertisements" on public.advertisements;
create policy "Owners delete own advertisements"
on public.advertisements for delete to authenticated
using (owner_id = (select auth.uid()));
drop policy if exists "Admins manage advertisements" on public.advertisements;
create policy "Admins manage advertisements"
on public.advertisements for all to authenticated
using (public.is_admin())
with check (public.is_admin());

-- Image metadata follows the same visibility as the private Storage object.
drop policy if exists "Approved or owned advertisement images are readable" on public.advertisement_images;
create policy "Approved or owned advertisement images are readable"
on public.advertisement_images for select to anon, authenticated
using (
  exists (
    select 1 from public.advertisements a
    where a.id = advertisement_id
      and (a.status = 'approved' or a.owner_id = (select auth.uid()))
  )
);
drop policy if exists "Owners add advertisement images" on public.advertisement_images;
create policy "Owners add advertisement images"
on public.advertisement_images for insert to authenticated
with check (
  exists (
    select 1 from public.advertisements a
    where a.id = advertisement_id and a.owner_id = (select auth.uid())
  )
);
drop policy if exists "Owners update advertisement images" on public.advertisement_images;
create policy "Owners update advertisement images"
on public.advertisement_images for update to authenticated
using (
  exists (
    select 1 from public.advertisements a
    where a.id = advertisement_id and a.owner_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1 from public.advertisements a
    where a.id = advertisement_id and a.owner_id = (select auth.uid())
  )
);
drop policy if exists "Owners delete advertisement images" on public.advertisement_images;
create policy "Owners delete advertisement images"
on public.advertisement_images for delete to authenticated
using (
  exists (
    select 1 from public.advertisements a
    where a.id = advertisement_id and a.owner_id = (select auth.uid())
  )
);

-- Favorites are private to their owner and only reference approved ads.
drop policy if exists "Users read own favorites" on public.favorites;
create policy "Users read own favorites"
on public.favorites for select to authenticated
using (user_id = (select auth.uid()));
drop policy if exists "Users add own favorites" on public.favorites;
create policy "Users add own favorites"
on public.favorites for insert to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.advertisements a
    where a.id = advertisement_id and a.status = 'approved'
  )
);
drop policy if exists "Users remove own favorites" on public.favorites;
create policy "Users remove own favorites"
on public.favorites for delete to authenticated
using (user_id = (select auth.uid()));

-- Only buyer and seller can read/change a conversation. A buyer starts a
-- conversation for an approved ad; the seller is enforced by the trigger.
drop policy if exists "Participants read conversations" on public.conversations;
create policy "Participants read conversations"
on public.conversations for select to authenticated
using (
  buyer_id = (select auth.uid()) or seller_id = (select auth.uid())
);
drop policy if exists "Buyers start authorized conversations" on public.conversations;
create policy "Buyers start authorized conversations"
on public.conversations for insert to authenticated
with check (
  buyer_id = (select auth.uid())
  and buyer_id <> seller_id
  and exists (
    select 1 from public.advertisements a
    where a.id = advertisement_id
      and a.owner_id = seller_id
      and a.status = 'approved'
  )
);
drop policy if exists "Participants update conversations" on public.conversations;
create policy "Participants update conversations"
on public.conversations for update to authenticated
using (
  buyer_id = (select auth.uid()) or seller_id = (select auth.uid())
)
with check (
  buyer_id = (select auth.uid()) or seller_id = (select auth.uid())
);
drop policy if exists "Participants delete conversations" on public.conversations;
create policy "Participants delete conversations"
on public.conversations for delete to authenticated
using (
  buyer_id = (select auth.uid()) or seller_id = (select auth.uid())
);

-- Messages inherit participant access from their conversation. Senders alone
-- can edit bodies; recipients can update read_at through the message policy.
drop policy if exists "Participants read messages" on public.messages;
create policy "Participants read messages"
on public.messages for select to authenticated
using (
  exists (
    select 1 from public.conversations c
    where c.id = conversation_id
      and (c.buyer_id = (select auth.uid()) or c.seller_id = (select auth.uid()))
  )
);
drop policy if exists "Participants send messages" on public.messages;
create policy "Participants send messages"
on public.messages for insert to authenticated
with check (
  sender_id = (select auth.uid())
  and exists (
    select 1 from public.conversations c
    where c.id = conversation_id
      and (c.buyer_id = (select auth.uid()) or c.seller_id = (select auth.uid()))
  )
);
drop policy if exists "Participants update messages" on public.messages;
create policy "Participants update messages"
on public.messages for update to authenticated
using (
  exists (
    select 1 from public.conversations c
    where c.id = conversation_id
      and (c.buyer_id = (select auth.uid()) or c.seller_id = (select auth.uid()))
  )
)
with check (
  exists (
    select 1 from public.conversations c
    where c.id = conversation_id
      and (c.buyer_id = (select auth.uid()) or c.seller_id = (select auth.uid()))
  )
);
drop policy if exists "Senders delete own messages" on public.messages;
create policy "Senders delete own messages"
on public.messages for delete to authenticated
using (
  sender_id = (select auth.uid())
  and exists (
    select 1 from public.conversations c
    where c.id = conversation_id
      and (c.buyer_id = (select auth.uid()) or c.seller_id = (select auth.uid()))
  )
);

-- Reports are write-only for reporters. There is deliberately no reporter
-- SELECT policy; only administrators can read or moderate reports.
drop policy if exists "Users submit own reports" on public.reports;
create policy "Users submit own reports"
on public.reports for insert to authenticated
with check (
  reporter_id = (select auth.uid())
  and exists (
    select 1 from public.advertisements a
    where a.id = advertisement_id and a.status = 'approved'
  )
);
drop policy if exists "Admins manage reports" on public.reports;
create policy "Admins manage reports"
on public.reports for all to authenticated
using (public.is_admin())
with check (public.is_admin());

-- Notifications are readable/updateable/deletable only by their recipient.
-- Inserts are performed by security-definer database triggers, not clients.
drop policy if exists "Users read own notifications" on public.notifications;
create policy "Users read own notifications"
on public.notifications for select to authenticated
using (user_id = (select auth.uid()));
drop policy if exists "Users update own notifications" on public.notifications;
create policy "Users update own notifications"
on public.notifications for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));
drop policy if exists "Users delete own notifications" on public.notifications;
create policy "Users delete own notifications"
on public.notifications for delete to authenticated
using (user_id = (select auth.uid()));

-- Table privileges are necessary but never sufficient: every operation above
-- is also constrained by RLS.
grant usage on schema public to anon, authenticated;
grant select on public.provinces, public.cities, public.categories to anon, authenticated;
grant insert, update, delete on public.categories to authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select on public.advertisements to anon;
grant select, insert, update, delete on public.advertisements to authenticated;
grant select on public.advertisement_images to anon;
grant select, insert, update, delete on public.advertisement_images to authenticated;
grant select, insert, delete on public.favorites to authenticated;
grant select, insert, update, delete on public.conversations, public.messages to authenticated;
grant select, insert, update, delete on public.reports to authenticated;
grant select, update, delete on public.notifications to authenticated;

-- Security-definer RPCs validate authorization inside PostgreSQL. Clients do
-- not need to trust Flutter checks or supply another user's identity.
create or replace function public.create_conversation(p_advertisement_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_seller_id uuid;
  v_conversation_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  select a.owner_id into v_seller_id
  from public.advertisements a
  where a.id = p_advertisement_id and a.status = 'approved';
  if v_seller_id is null then
    raise exception 'Advertisement is not available';
  end if;
  if v_seller_id = v_user_id then
    raise exception 'Owners cannot message their own advertisement';
  end if;

  insert into public.conversations (advertisement_id, buyer_id, seller_id)
  values (p_advertisement_id, v_user_id, v_seller_id)
  on conflict (advertisement_id, buyer_id) do nothing
  returning id into v_conversation_id;
  if v_conversation_id is null then
    select c.id into v_conversation_id
    from public.conversations c
    where c.advertisement_id = p_advertisement_id
      and c.buyer_id = v_user_id
      and c.seller_id = v_seller_id;
  end if;
  if v_conversation_id is null then
    raise exception 'Conversation could not be created';
  end if;
  return v_conversation_id;
end;
$$;

create or replace function public.send_message(
  p_conversation_id uuid,
  p_body text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_conversation public.conversations%rowtype;
  v_message_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if p_body is null or char_length(btrim(p_body)) not between 1 and 5000 then
    raise exception 'Message body must contain between 1 and 5000 characters';
  end if;
  select * into v_conversation
  from public.conversations c
  where c.id = p_conversation_id
    and (c.buyer_id = v_user_id or c.seller_id = v_user_id);
  if not found then
    raise exception 'Conversation not found or access denied';
  end if;

  insert into public.messages (conversation_id, sender_id, body)
  values (p_conversation_id, v_user_id, p_body)
  returning id into v_message_id;
  update public.conversations c
  set last_message_at = now()
  where c.id = p_conversation_id;
  return v_message_id;
end;
$$;

create or replace function public.mark_conversation_read(p_conversation_id uuid)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_count integer;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.conversations c
    where c.id = p_conversation_id
      and (c.buyer_id = v_user_id or c.seller_id = v_user_id)
  ) then
    raise exception 'Conversation not found or access denied';
  end if;
  update public.messages m
  set read_at = now(), updated_at = now()
  where m.conversation_id = p_conversation_id
    and m.sender_id <> v_user_id
    and m.read_at is null;
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

revoke all on function public.create_conversation(uuid) from public;
revoke all on function public.send_message(uuid, text) from public;
revoke all on function public.mark_conversation_read(uuid) from public;
revoke all on function public.create_conversation(uuid)
  from anon, authenticated, service_role;
revoke all on function public.send_message(uuid, text)
  from anon, authenticated, service_role;
revoke all on function public.mark_conversation_read(uuid)
  from anon, authenticated, service_role;
grant execute on function public.create_conversation(uuid)
  to authenticated, service_role;
grant execute on function public.send_message(uuid, text)
  to authenticated, service_role;
grant execute on function public.mark_conversation_read(uuid)
  to authenticated, service_role;

-- System-generated notifications are visible only to their recipients through
-- RLS. Message bodies are not copied into notification text.
create or replace function public.notify_message_received()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_conversation public.conversations%rowtype;
  v_recipient uuid;
begin
  select * into v_conversation
  from public.conversations c
  where c.id = new.conversation_id;
  if not found then
    return new;
  end if;
  v_recipient := case
    when new.sender_id = v_conversation.buyer_id then v_conversation.seller_id
    else v_conversation.buyer_id
  end;
  insert into public.notifications (user_id, type, title, body, data)
  values (
    v_recipient,
    'message_received',
    'New message',
    'You have a new message.',
    jsonb_build_object(
      'conversation_id', new.conversation_id,
      'message_id', new.id
    )
  );
  return new;
end;
$$;

drop trigger if exists messages_notify_recipient on public.messages;
create trigger messages_notify_recipient
after insert on public.messages
for each row execute function public.notify_message_received();

create or replace function public.notify_conversation_created()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.notifications (user_id, type, title, body, data)
  values (
    new.seller_id,
    'conversation_created',
    'New conversation',
    'A buyer started a conversation.',
    jsonb_build_object(
      'conversation_id', new.id,
      'advertisement_id', new.advertisement_id
    )
  );
  return new;
end;
$$;

drop trigger if exists conversations_notify_seller on public.conversations;
create trigger conversations_notify_seller
after insert on public.conversations
for each row execute function public.notify_conversation_created();

create or replace function public.notify_advertisement_status()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status is distinct from old.status then
    insert into public.notifications (user_id, type, title, body, data)
    values (
      new.owner_id,
      'advertisement_status',
      'Advertisement update',
      'Your advertisement status changed.',
      jsonb_build_object('advertisement_id', new.id, 'status', new.status)
    );
  end if;
  return new;
end;
$$;

drop trigger if exists advertisements_notify_owner on public.advertisements;
create trigger advertisements_notify_owner
after update of status on public.advertisements
for each row execute function public.notify_advertisement_status();
