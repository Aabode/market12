-- Full-text search, bounded pagination, and Realtime publication.
-- Run after the schema, RLS, and Storage migrations.

create or replace function public.search_advertisements(
  p_query text default null,
  p_category_id uuid default null,
  p_min_price numeric default null,
  p_max_price numeric default null,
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
      and (p_min_price is null or a.price >= p_min_price)
      and (p_max_price is null or a.price <= p_max_price)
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
            'status', status,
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

-- This function is security invoker: PostgreSQL RLS still limits every query.
-- In particular, a caller cannot use a status/owner parameter to read another
-- user's draft or unapproved advertisement.
revoke all on function public.search_advertisements(
  text, uuid, numeric, numeric, text, uuid, integer, integer, text
) from public;
revoke all on function public.search_advertisements(
  text, uuid, numeric, numeric, text, uuid, integer, integer, text
) from anon, authenticated, service_role;
grant execute on function public.search_advertisements(
  text, uuid, numeric, numeric, text, uuid, integer, integer, text
) to anon, authenticated, service_role;

-- INSERT/UPDATE carry the new row needed by authorized clients. Keep the
-- default replica identity so a DELETE old_record contains only the primary
-- key, never the complete private row. Postgres Changes does not apply RLS to
-- DELETE; the Flutter service deliberately subscribes only to INSERT/UPDATE,
-- and screens must refetch after a delete instead of trusting a delete payload.
alter table public.messages replica identity default;
alter table public.conversations replica identity default;
alter table public.notifications replica identity default;

do $realtime_publication$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public' and tablename = 'messages'
    ) then
      execute 'alter publication supabase_realtime add table public.messages';
    end if;
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public' and tablename = 'conversations'
    ) then
      execute 'alter publication supabase_realtime add table public.conversations';
    end if;
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public' and tablename = 'notifications'
    ) then
      execute 'alter publication supabase_realtime add table public.notifications';
    end if;
  end if;
end;
$realtime_publication$;
