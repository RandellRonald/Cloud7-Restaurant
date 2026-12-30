create extension if not exists pgcrypto;

create table public.restaurants (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  owner_user_id uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.staff_members (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner', 'manager', 'editor', 'viewer')),
  created_at timestamptz not null default now(),
  unique (restaurant_id, user_id)
);

create table public.menu_categories (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  name text not null,
  slug text not null,
  sort_order integer not null default 0 check (sort_order >= 0),
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (restaurant_id, slug)
);

create table public.menu_dishes (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  category_id uuid not null references public.menu_categories(id) on delete restrict,
  name text not null,
  slug text not null,
  description text not null default '',
  price_paise integer not null check (price_paise >= 0),
  image_path text,
  sort_order integer not null default 0 check (sort_order >= 0),
  is_available boolean not null default true,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (restaurant_id, slug)
);

create table public.restaurant_settings (
  restaurant_id uuid primary key references public.restaurants(id) on delete cascade,
  theme_key text not null default 'midnight' check (theme_key in ('midnight', 'forest', 'burgundy', 'terracotta')),
  published boolean not null default true,
  updated_at timestamptz not null default now()
);

create index menu_categories_restaurant_sort_idx on public.menu_categories (restaurant_id, sort_order);
create index menu_dishes_restaurant_category_sort_idx on public.menu_dishes (restaurant_id, category_id, sort_order);
create index staff_members_user_restaurant_idx on public.staff_members (user_id, restaurant_id);

create schema if not exists private;
create or replace function private.is_restaurant_staff(target_restaurant uuid)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.staff_members where restaurant_id = target_restaurant and user_id = (select auth.uid())); $$;
revoke all on function private.is_restaurant_staff(uuid) from public;
grant execute on function private.is_restaurant_staff(uuid) to authenticated;

grant select on public.menu_categories, public.menu_dishes, public.restaurant_settings to anon, authenticated;
grant insert, update, delete on public.restaurants, public.menu_categories, public.menu_dishes, public.restaurant_settings to authenticated;
grant select on public.staff_members to authenticated;
grant insert, update, delete on public.staff_members to authenticated;

alter table public.restaurants enable row level security;
alter table public.staff_members enable row level security;
alter table public.menu_categories enable row level security;
alter table public.menu_dishes enable row level security;
alter table public.restaurant_settings enable row level security;

create policy restaurants_staff_write on public.restaurants for all to authenticated using (owner_user_id = (select auth.uid())) with check (owner_user_id = (select auth.uid()));

create policy staff_self_or_manager_select on public.staff_members for select to authenticated using (user_id = (select auth.uid()) or private.is_restaurant_staff(restaurant_id));
create policy staff_manager_write on public.staff_members for all to authenticated using (private.is_restaurant_staff(restaurant_id)) with check (private.is_restaurant_staff(restaurant_id));

create policy categories_public_select on public.menu_categories for select to anon, authenticated using (is_published);
create policy categories_staff_write on public.menu_categories for all to authenticated using (private.is_restaurant_staff(restaurant_id)) with check (private.is_restaurant_staff(restaurant_id));

create policy dishes_public_select on public.menu_dishes for select to anon, authenticated using (is_published and exists (select 1 from public.menu_categories c where c.id = category_id and c.is_published));
create policy dishes_staff_write on public.menu_dishes for all to authenticated using (private.is_restaurant_staff(restaurant_id)) with check (private.is_restaurant_staff(restaurant_id));

create policy settings_public_select on public.restaurant_settings for select to anon, authenticated using (published);
create policy settings_staff_write on public.restaurant_settings for all to authenticated using (private.is_restaurant_staff(restaurant_id)) with check (private.is_restaurant_staff(restaurant_id));

insert into storage.buckets (id, name, public) values ('dish-images', 'dish-images', true) on conflict (id) do nothing;
create policy dish_images_public_read on storage.objects for select to anon, authenticated using (bucket_id = 'dish-images');
create policy dish_images_staff_insert on storage.objects for insert to authenticated with check (bucket_id = 'dish-images' and private.is_restaurant_staff((storage.foldername(name))[1]::uuid));
create policy dish_images_staff_update on storage.objects for update to authenticated using (bucket_id = 'dish-images' and private.is_restaurant_staff((storage.foldername(name))[1]::uuid)) with check (bucket_id = 'dish-images' and private.is_restaurant_staff((storage.foldername(name))[1]::uuid));
create policy dish_images_staff_delete on storage.objects for delete to authenticated using (bucket_id = 'dish-images' and private.is_restaurant_staff((storage.foldername(name))[1]::uuid));
