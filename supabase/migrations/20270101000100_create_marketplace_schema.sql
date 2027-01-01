-- Afghan Bazar marketplace schema.
--
-- Compatibility with the schema-first location migration:
--   * Existing provinces.id (text) and cities.id (bigint) are retained for the
--     existing location screen and user_locations.
--   * name_fa is Dari (the app's fa locale), name_ps is Pashto, and name_en is
--     English. They are deliberately not renamed or duplicated.
--   * No city rows are inserted or inferred here.
--   * Advertisement location persistence/filtering is deliberately not added
--     without a separate schema decision and an explicit product request.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text check (full_name is null or char_length(full_name) <= 120),
  phone text check (phone is null or char_length(phone) <= 40),
  avatar_path text,
  bio text check (bio is null or char_length(bio) <= 2000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
  -- Intentionally no email or password column: Supabase Auth owns identity.
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  parent_id uuid references public.categories(id) on delete set null,
  slug text not null unique check (char_length(slug) between 2 and 100),
  name text not null check (char_length(btrim(name)) between 1 and 120),
  name_dari text check (name_dari is null or char_length(name_dari) <= 120),
  name_pashto text check (name_pashto is null or char_length(name_pashto) <= 120),
  name_english text check (name_english is null or char_length(name_english) <= 120),
  description text,
  is_active boolean not null default true,
  sort_order integer not null default 0 check (sort_order >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (parent_id is null or parent_id <> id)
);

create table if not exists public.advertisements (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  category_id uuid references public.categories(id) on delete set null,
  title text not null check (char_length(btrim(title)) between 3 and 120),
  description text check (description is null or char_length(description) <= 10000),
  price numeric(14, 2) check (price is null or price >= 0),
  currency text not null default 'AFN' check (currency ~ '^[A-Z]{3}$'),
  status text not null default 'draft'
    check (status in ('draft', 'pending', 'approved', 'rejected', 'archived', 'sold')),
  moderation_note text,
  published_at timestamptz,
  approved_at timestamptz,
  rejected_at timestamptz,
  is_featured boolean not null default false,
  search_vector tsvector,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.advertisement_images (
  id uuid primary key default gen_random_uuid(),
  advertisement_id uuid not null
    references public.advertisements(id) on delete cascade,
  bucket text not null default 'advertisement-images'
    check (bucket = 'advertisement-images'),
  storage_path text not null unique check (char_length(storage_path) <= 512),
  content_type text not null
    check (content_type in ('image/jpeg', 'image/png', 'image/webp')),
  byte_size integer not null check (byte_size > 0 and byte_size <= 5242880),
  width integer check (width is null or width > 0),
  height integer check (height is null or height > 0),
  position integer not null check (position >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (advertisement_id, position)
);

create table if not exists public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  advertisement_id uuid not null
    references public.advertisements(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, advertisement_id)
);

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  advertisement_id uuid not null
    references public.advertisements(id) on delete cascade,
  buyer_id uuid not null references public.profiles(id) on delete cascade,
  seller_id uuid not null references public.profiles(id) on delete cascade,
  last_message_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (advertisement_id, buyer_id),
  check (buyer_id <> seller_id)
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null
    references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(btrim(body)) between 1 and 5000),
  read_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  advertisement_id uuid not null
    references public.advertisements(id) on delete cascade,
  reason text not null check (char_length(btrim(reason)) between 2 and 100),
  details text check (details is null or char_length(details) <= 2000),
  status text not null default 'open'
    check (status in ('open', 'reviewed', 'resolved', 'dismissed')),
  reviewed_by uuid references public.profiles(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (reporter_id, advertisement_id, reason)
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null check (char_length(type) between 2 and 60),
  title text not null check (char_length(title) between 1 and 160),
  body text check (body is null or char_length(body) <= 1000),
  data jsonb not null default '{}'::jsonb
    check (jsonb_typeof(data) = 'object'),
  read_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Marketplace query indexes. Location selection remains in user_locations;
-- advertisements do not persist or filter by location in this schema-first step.
create index if not exists advertisements_status_created_idx
  on public.advertisements (status, created_at desc);
create index if not exists advertisements_category_status_idx
  on public.advertisements (category_id, status, created_at desc);
create index if not exists advertisements_price_status_idx
  on public.advertisements (status, price);
create index if not exists advertisements_owner_status_idx
  on public.advertisements (owner_id, status, created_at desc);
create index if not exists advertisements_search_vector_idx
  on public.advertisements using gin (search_vector);
create index if not exists categories_parent_active_idx
  on public.categories (parent_id, is_active, sort_order);
create index if not exists advertisement_images_ad_position_idx
  on public.advertisement_images (advertisement_id, position);
create index if not exists favorites_user_created_idx
  on public.favorites (user_id, created_at desc);
create index if not exists favorites_advertisement_idx
  on public.favorites (advertisement_id);
create index if not exists conversations_buyer_updated_idx
  on public.conversations (buyer_id, updated_at desc);
create index if not exists conversations_seller_updated_idx
  on public.conversations (seller_id, updated_at desc);
create index if not exists messages_conversation_created_idx
  on public.messages (conversation_id, created_at);
create index if not exists messages_sender_created_idx
  on public.messages (sender_id, created_at desc);
create index if not exists messages_conversation_unread_idx
  on public.messages (conversation_id, created_at)
  where read_at is null;
create index if not exists reports_advertisement_status_idx
  on public.reports (advertisement_id, status, created_at desc);
create index if not exists reports_reporter_created_idx
  on public.reports (reporter_id, created_at desc);
create index if not exists notifications_user_created_idx
  on public.notifications (user_id, created_at desc);
create index if not exists notifications_user_read_idx
  on public.notifications (user_id, read_at, created_at desc);

create or replace function public.set_marketplace_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Keep timestamp maintenance in one place for all marketplace tables.
do $timestamp_triggers$
declare
  target_table text;
begin
  foreach target_table in array array[
    'profiles', 'categories', 'advertisements', 'advertisement_images',
    'favorites', 'conversations', 'messages', 'reports', 'notifications'
  ]
  loop
    execute format(
      'drop trigger if exists marketplace_set_updated_at on public.%I',
      target_table
    );
    execute format(
      'create trigger marketplace_set_updated_at before update on public.%I '
      'for each row execute function public.set_marketplace_updated_at()',
      target_table
    );
  end loop;
end;
$timestamp_triggers$;

create or replace function public.refresh_advertisement_search_vector()
returns trigger
language plpgsql
as $$
begin
  new.search_vector =
    setweight(to_tsvector('simple', coalesce(new.title, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(new.description, '')), 'B');
  return new;
end;
$$;

drop trigger if exists advertisements_refresh_search_vector on public.advertisements;
create trigger advertisements_refresh_search_vector
before insert or update on public.advertisements
for each row execute function public.refresh_advertisement_search_vector();

-- Storage paths are server-generated by the client service and checked again in
-- PostgreSQL. The pattern permits only a UUID owner, a UUID advertisement, and
-- one safe image filename; it does not permit traversal or arbitrary folders.
create or replace function public.validate_advertisement_image_path()
returns trigger
language plpgsql
as $$
declare
  path_parts text[];
  path_advertisement_id uuid;
  ad_owner_id uuid;
begin
  if tg_op = 'UPDATE' and (
    new.id is distinct from old.id
    or new.advertisement_id is distinct from old.advertisement_id
    or new.storage_path is distinct from old.storage_path
    or new.bucket is distinct from old.bucket
  ) then
    raise exception 'Advertisement image identity cannot be changed';
  end if;
  if new.storage_path !~ (
    '^advertisements/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/'
    '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/'
    '[A-Za-z0-9_-]+[.](jpg|jpeg|png|webp)$'
  ) then
    raise exception 'Unsafe advertisement image path';
  end if;

  if (new.content_type = 'image/jpeg' and new.storage_path !~ '[.](jpg|jpeg)$')
    or (new.content_type = 'image/png' and new.storage_path !~ '[.]png$')
    or (new.content_type = 'image/webp' and new.storage_path !~ '[.]webp$') then
    raise exception 'Image content type does not match its path';
  end if;

  path_parts := string_to_array(new.storage_path, '/');
  begin
    path_advertisement_id := path_parts[3]::uuid;
  exception when others then
    raise exception 'Unsafe advertisement image path';
  end;
  if path_advertisement_id <> new.advertisement_id then
    raise exception 'Image path does not match the advertisement';
  end if;

  select owner_id into ad_owner_id
  from public.advertisements
  where id = new.advertisement_id;
  if ad_owner_id is null or lower(path_parts[2]) <> ad_owner_id::text then
    raise exception 'Image path does not match the advertisement owner';
  end if;
  return new;
end;
$$;

drop trigger if exists advertisement_images_validate_path on public.advertisement_images;
create trigger advertisement_images_validate_path
before insert or update on public.advertisement_images
for each row execute function public.validate_advertisement_image_path();

-- Assign positions atomically when a client omits one. The unique index remains
-- as a final guard against duplicate positions.
create or replace function public.assign_advertisement_image_position()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.position is null then
    perform pg_advisory_xact_lock(hashtext(new.advertisement_id::text)::bigint);
    select coalesce(max(position) + 1, 0) into new.position
    from public.advertisement_images
    where advertisement_id = new.advertisement_id;
  end if;
  return new;
end;
$$;

drop trigger if exists advertisement_images_assign_position on public.advertisement_images;
create trigger advertisement_images_assign_position
before insert on public.advertisement_images
for each row execute function public.assign_advertisement_image_position();

create or replace function public.validate_profile_avatar_path()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'UPDATE' and new.id is distinct from old.id then
    raise exception 'Profile ID cannot be changed';
  end if;
  if new.avatar_path is not null and new.avatar_path !~ (
    '^profiles/' || new.id::text ||
    '/[A-Za-z0-9_-]+[.](jpg|jpeg|png|webp)$'
  ) then
    raise exception 'Unsafe profile image path';
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_validate_avatar_path on public.profiles;
create trigger profiles_validate_avatar_path
before insert or update on public.profiles
for each row execute function public.validate_profile_avatar_path();

-- RLS is enabled here and policies are added in the following migration. The
-- existing location tables already have their own policies.
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.advertisements enable row level security;
alter table public.advertisement_images enable row level security;
alter table public.favorites enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.reports enable row level security;
alter table public.notifications enable row level security;
