-- Approved migration: priced menu variants with tenant-scoped access.
-- Adds priced menu variants while preserving the existing scalar menu_dishes
-- contract for legacy records during a controlled backfill.

create table if not exists public.menu_dish_variants (
  id uuid primary key default gen_random_uuid(),
  dish_id uuid not null references public.menu_dishes(id) on delete cascade,
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  variant_code text,
  display_name text not null,
  price_paise integer not null check (price_paise >= 0),
  is_available boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (restaurant_id, variant_code)
);

create index if not exists menu_dish_variants_dish_idx
  on public.menu_dish_variants (dish_id, sort_order);

alter table public.menu_dish_variants enable row level security;

grant select on public.menu_dish_variants to anon, authenticated;
grant insert, update, delete on public.menu_dish_variants to authenticated;

create policy menu_dish_variants_public_select
  on public.menu_dish_variants for select to anon, authenticated
  using (
    is_available
    and exists (
      select 1 from public.menu_dishes d
      join public.menu_categories c on c.id = d.category_id
      where d.id = dish_id
        and d.restaurant_id = public.menu_dish_variants.restaurant_id
        and d.is_published
        and d.is_available
        and c.is_published
    )
  );

create policy menu_dish_variants_staff_write
  on public.menu_dish_variants for all to authenticated
  using (private.is_restaurant_staff(public.menu_dish_variants.restaurant_id))
  with check (
    private.is_restaurant_staff(public.menu_dish_variants.restaurant_id)
    and exists (
      select 1 from public.menu_dishes d
      where d.id = public.menu_dish_variants.dish_id
        and d.restaurant_id = public.menu_dish_variants.restaurant_id
    )
  );
