-- Postgres Changes authorization is defined by the SELECT grants and RLS
-- policies on public.messages, public.conversations, and public.notifications.
-- Run after 20270101000400_search_realtime.sql.
--
-- Realtime Authorization policies on realtime.messages govern Broadcast and
-- Presence, not Postgres Changes. A private-channel join requires at least one
-- Broadcast/Presence read permission, so those policies cannot provide a
-- "Postgres Changes only" channel configuration. This app instead uses public
-- channel envelopes with no Broadcast/Presence listeners and relies on the
-- table RLS policies for row authorization.
--
-- Remove the two policies from the earlier, unapplied design if this migration
-- is being applied over that design. Do not enable RLS on realtime.messages:
-- Supabase already enables it and its owner restrictions can make that statement
-- fail. Do not alter Supabase-owned Realtime schema objects otherwise.
drop policy if exists "Participants join conversation realtime" on realtime.messages;
drop policy if exists "Users join own notification realtime" on realtime.messages;

-- Postgres Changes still applies the RLS policies on
-- public.messages/conversations/notifications to every inserted or updated row.
-- The Flutter service subscribes only to INSERT/UPDATE and does not register
-- Broadcast, Presence, or track handlers.
