-- PROPOSED ONLY: do not apply without separate approval.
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

-- Policies and grants require review against the final order/RPC contract.
-- They are intentionally omitted from this proposal until authorization scope
-- and variant selection semantics are approved.
