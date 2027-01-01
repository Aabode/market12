-- Add location and condition fields requested for Afghanistan listings.
-- City data is intentionally not seeded: only verified, administrator-
-- maintained cities may be selected or used by an advertisement.

alter table public.categories
  add column if not exists icon text;

alter table public.advertisements
  add column if not exists province_id text
    references public.provinces(id) on delete restrict,
  add column if not exists city_id bigint
    references public.cities(id) on delete restrict,
  add column if not exists condition text;

do $constraints$
begin
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.advertisements'::regclass
      and conname = 'advertisements_condition_check'
  ) then
    alter table public.advertisements
      add constraint advertisements_condition_check
      check (
        condition is null
        or condition in ('new', 'used', 'refurbished', 'not_applicable')
      );
  end if;
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.advertisements'::regclass
      and conname = 'advertisements_city_requires_province_check'
  ) then
    alter table public.advertisements
      add constraint advertisements_city_requires_province_check
      check (city_id is null or province_id is not null);
  end if;
end;
$constraints$;

create index if not exists advertisements_location_status_created_idx
  on public.advertisements (province_id, city_id, status, created_at desc);
create index if not exists advertisements_condition_status_created_idx
  on public.advertisements (condition, status, created_at desc);
create index if not exists advertisements_price_status_created_idx
  on public.advertisements (price, status, created_at desc);

create or replace function public.validate_advertisement_location()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.province_id is not null and not exists (
    select 1 from public.provinces p
    where p.id = new.province_id and p.is_active
  ) then
    raise exception 'Choose an active Afghanistan province'
      using errcode = '23503';
  end if;
  if new.city_id is not null and not exists (
    select 1 from public.cities c
    where c.id = new.city_id
      and c.province_id = new.province_id
      and c.is_active
      and c.is_verified
  ) then
    raise exception 'Choose a verified city in the selected province'
      using errcode = '23503';
  end if;
  return new;
end;
$$;

drop trigger if exists advertisements_validate_location
  on public.advertisements;
create trigger advertisements_validate_location
before insert or update of province_id, city_id on public.advertisements
for each row execute function public.validate_advertisement_location();

-- Baseline categories are created once and remain editable by administrators.
insert into public.categories
  (slug, name, name_dari, name_pashto, name_english, icon, sort_order)
values
  ('vehicles', 'Vehicles', 'وسایط نقلیه', 'موټرونه او وسایط', 'Vehicles', 'directions_car', 10),
  ('mobile-phones', 'Mobile Phones', 'موبایل‌ها', 'ګرځنده ټیلیفونونه', 'Mobile Phones', 'smartphone', 20),
  ('electronics', 'Electronics', 'الکترونیک', 'الکترونیک', 'Electronics', 'devices', 30),
  ('computers', 'Computers', 'کمپیوترها', 'کمپیوټرونه', 'Computers', 'computer', 40),
  ('home-furniture', 'Home and Furniture', 'خانه و مبلمان', 'کور او فرنیچر', 'Home and Furniture', 'chair', 50),
  ('clothing-fashion', 'Clothing and Fashion', 'لباس و مد', 'جامې او فېشن', 'Clothing and Fashion', 'checkroom', 60),
  ('property-real-estate', 'Property and Real Estate', 'املاک و مستغلات', 'جایداد او املاک', 'Property and Real Estate', 'home', 70),
  ('jobs', 'Jobs', 'کاریابی', 'دندې', 'Jobs', 'work', 80),
  ('services', 'Services', 'خدمات', 'خدمتونه', 'Services', 'handyman', 90),
  ('agriculture', 'Agriculture', 'زراعت', 'کرنه', 'Agriculture', 'agriculture', 100),
  ('animals', 'Animals', 'حیوانات', 'څاروي', 'Animals', 'pets', 110),
  ('sports-recreation', 'Sports and Recreation', 'ورزش و تفریح', 'لوبې او ساتېري', 'Sports and Recreation', 'sports_soccer', 120),
  ('other', 'Other', 'سایر', 'نور', 'Other', 'category', 130)
on conflict (slug) do nothing;

create or replace function public.search_advertisements_v2(
  p_query text default null,
  p_category_id uuid default null,
  p_min_price numeric default null,
  p_max_price numeric default null,
  p_province_id text default null,
  p_city_id bigint default null,
  p_condition text default null,
  p_posted_after timestamptz default null,
  p_status text default 'approved',
  p_owner_id uuid default null,
  p_page integer default 1,
  p_page_size integer default 20,
  p_sort text default 'newest'
)
returns jsonb
language sql
stable
set search_path = ''
as $$
  with params as (
    select
      greatest(coalesce(p_page, 1), 1)::integer as page,
      least(greatest(coalesce(p_page_size, 20), 1), 50)::integer as page_size
  ),
  filtered as (
    select a.*, count(*) over () as total_count
    from public.advertisements a
    cross join params
    where (p_status is null or a.status = p_status)
      and (p_owner_id is null or a.owner_id = p_owner_id)
      and (p_category_id is null or a.category_id = p_category_id)
      and (p_province_id is null or a.province_id = p_province_id)
      and (p_city_id is null or a.city_id = p_city_id)
      and (p_condition is null or a.condition = p_condition)
      and (p_min_price is null or a.price >= p_min_price)
      and (p_max_price is null or a.price <= p_max_price)
      and (p_posted_after is null or a.created_at >= p_posted_after)
      and (
        p_query is null
        or btrim(p_query) = ''
        or a.search_vector @@ websearch_to_tsquery('simple', p_query)
      )
  ),
  page_rows as (
    select
      f.*,
      row_number() over (
        order by
          case when p_sort = 'price_asc' then f.price end asc nulls last,
          case when p_sort = 'price_desc' then f.price end desc nulls last,
          case when p_sort = 'oldest' then f.created_at end asc nulls last,
          case when p_sort = 'newest' or p_sort is null
            then f.created_at end desc nulls last,
          f.id
      ) as row_num
    from filtered f
    order by
      case when p_sort = 'price_asc' then f.price end asc nulls last,
      case when p_sort = 'price_desc' then f.price end desc nulls last,
      case when p_sort = 'oldest' then f.created_at end asc nulls last,
      case when p_sort = 'newest' or p_sort is null
        then f.created_at end desc nulls last,
      f.id
    limit (select page_size from params)
    offset (select (page - 1) * page_size from params)
  )
  select jsonb_build_object(
    'items', coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'id', id,
            'owner_id', owner_id,
            'category_id', category_id,
            'title', title,
            'description', description,
            'price', price,
            'currency', currency,
            'image_path', (
              select ai.storage_path
              from public.advertisement_images ai
              where ai.advertisement_id = page_rows.id
              order by ai.position
              limit 1
            ),
            'condition', condition,
            'province_id', province_id,
            'city_id', city_id,
            'province_name_fa', (
              select p.name_fa
              from public.provinces p
              where p.id = page_rows.province_id
            ),
            'province_name_ps', (
              select p.name_ps
              from public.provinces p
              where p.id = page_rows.province_id
            ),
            'province_name_en', (
              select p.name_en
              from public.provinces p
              where p.id = page_rows.province_id
            ),
            'city_name_fa', (
              select c.name_fa
              from public.cities c
              where c.id = page_rows.city_id
            ),
            'city_name_ps', (
              select c.name_ps
              from public.cities c
              where c.id = page_rows.city_id
            ),
            'city_name_en', (
              select c.name_en
              from public.cities c
              where c.id = page_rows.city_id
            ),
            'status', status,
            'is_featured', is_featured,
            'created_at', created_at,
            'updated_at', updated_at,
            'published_at', published_at
          ) order by row_num
        )
        from page_rows
      ),
      '[]'::jsonb
    ),
    'total', (select coalesce(max(total_count), 0) from filtered),
    'page', (select page from params),
    'page_size', (select page_size from params)
  );
$$;

revoke all on function public.search_advertisements_v2(
  text, uuid, numeric, numeric, text, bigint, text, timestamptz,
  text, uuid, integer, integer, text
) from public, anon, authenticated, service_role;
grant execute on function public.search_advertisements_v2(
  text, uuid, numeric, numeric, text, bigint, text, timestamptz,
  text, uuid, integer, integer, text
) to anon, authenticated, service_role;
