-- Private image buckets and Storage RLS.
-- Run after the marketplace schema and RLS migration.

-- These parsers return identifiers only after a strict path match. Invalid or
-- traversal-like paths return NULL instead of being cast or normalized.
create or replace function public.advertisement_id_from_storage_path(object_name text)
returns uuid
language sql
immutable
set search_path = pg_catalog
as $$
  select case
    when object_name ~ (
      '^advertisements/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/'
      '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/'
      '[A-Za-z0-9_-]+[.](jpg|jpeg|png|webp)$'
    ) then split_part(object_name, '/', 3)::uuid
    else null
  end;
$$;

create or replace function public.storage_path_owner_id(object_name text)
returns uuid
language sql
immutable
set search_path = pg_catalog
as $$
  select case
    when object_name ~ (
      '^advertisements/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/'
      '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/'
      '[A-Za-z0-9_-]+[.](jpg|jpeg|png|webp)$'
    ) then split_part(object_name, '/', 2)::uuid
    else null
  end;
$$;

-- Boolean helpers let Storage policies query advertisements without exposing
-- advertisement rows or bypassing the intended read/write decision.
create or replace function public.can_read_advertisement_image(object_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.advertisements a
    where a.id = public.advertisement_id_from_storage_path(object_name)
      and (a.status = 'approved' or a.owner_id = auth.uid())
  );
$$;

create or replace function public.can_manage_advertisement_image(object_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null
    and public.storage_path_owner_id(object_name) = auth.uid()
    and exists (
      select 1
      from public.advertisements a
      where a.id = public.advertisement_id_from_storage_path(object_name)
        and a.owner_id = auth.uid()
    );
$$;

create or replace function public.can_manage_profile_image(object_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null
    and object_name ~ (
      '^profiles/' || auth.uid()::text ||
      '/[A-Za-z0-9_-]+[.](jpg|jpeg|png|webp)$'
    );
$$;

revoke all on function public.advertisement_id_from_storage_path(text) from public;
revoke all on function public.storage_path_owner_id(text) from public;
revoke all on function public.advertisement_id_from_storage_path(text) from anon, authenticated, service_role;
revoke all on function public.storage_path_owner_id(text) from anon, authenticated, service_role;
revoke all on function public.can_read_advertisement_image(text) from public;
revoke all on function public.can_manage_advertisement_image(text) from public;
revoke all on function public.can_manage_profile_image(text) from public;
revoke all on function public.can_read_advertisement_image(text) from anon, authenticated, service_role;
revoke all on function public.can_manage_advertisement_image(text) from anon, authenticated, service_role;
revoke all on function public.can_manage_profile_image(text) from anon, authenticated, service_role;
grant execute on function public.can_read_advertisement_image(text) to anon, authenticated;
grant execute on function public.can_manage_advertisement_image(text) to authenticated;
grant execute on function public.can_manage_profile_image(text) to authenticated;

-- Both buckets are private. Uploads are limited by Storage as well as by the
-- Flutter compressor; clients always upload normalized JPEG bytes.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  (
    'advertisement-images',
    'advertisement-images',
    false,
    5242880::bigint,
    array['image/jpeg', 'image/png', 'image/webp']::text[]
  ),
  (
    'profile-images',
    'profile-images',
    false,
    5242880::bigint,
    array['image/jpeg', 'image/png', 'image/webp']::text[]
  )
on conflict (id) do update set
  public = false,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Profile objects: owner only, including signed-URL creation.
drop policy if exists "Private profile images are owner readable" on storage.objects;
create policy "Private profile images are owner readable"
on storage.objects for select to authenticated
using (
  bucket_id = 'profile-images'
  and public.can_manage_profile_image(name)
);
drop policy if exists "Owners upload profile images" on storage.objects;
create policy "Owners upload profile images"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'profile-images'
  and public.can_manage_profile_image(name)
);
drop policy if exists "Owners replace profile images" on storage.objects;
create policy "Owners replace profile images"
on storage.objects for update to authenticated
using (
  bucket_id = 'profile-images'
  and public.can_manage_profile_image(name)
)
with check (
  bucket_id = 'profile-images'
  and public.can_manage_profile_image(name)
);
drop policy if exists "Owners delete profile images" on storage.objects;
create policy "Owners delete profile images"
on storage.objects for delete to authenticated
using (
  bucket_id = 'profile-images'
  and public.can_manage_profile_image(name)
);

-- Advertisement objects: approved images can be read for public catalog use;
-- owners can read their unapproved images and manage only their own paths.
drop policy if exists "Approved advertisement images are readable" on storage.objects;
create policy "Approved advertisement images are readable"
on storage.objects for select to anon, authenticated
using (
  bucket_id = 'advertisement-images'
  and public.can_read_advertisement_image(name)
);
drop policy if exists "Owners upload advertisement images" on storage.objects;
create policy "Owners upload advertisement images"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'advertisement-images'
  and public.can_manage_advertisement_image(name)
);
drop policy if exists "Owners replace advertisement images" on storage.objects;
create policy "Owners replace advertisement images"
on storage.objects for update to authenticated
using (
  bucket_id = 'advertisement-images'
  and public.can_manage_advertisement_image(name)
)
with check (
  bucket_id = 'advertisement-images'
  and public.can_manage_advertisement_image(name)
);
drop policy if exists "Owners delete advertisement images" on storage.objects;
create policy "Owners delete advertisement images"
on storage.objects for delete to authenticated
using (
  bucket_id = 'advertisement-images'
  and public.can_manage_advertisement_image(name)
);
