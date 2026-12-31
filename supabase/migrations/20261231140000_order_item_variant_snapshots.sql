-- PROPOSED ONLY: requires separate approval before remote application.
-- Adds nullable variant identity/snapshot fields so historical scalar orders
-- remain valid while new orders can preserve the selected variant.

alter table public.order_items
  add column if not exists variant_id uuid references public.menu_dish_variants(id) on delete set null,
  add column if not exists variant_name text,
  add column if not exists variant_code text;

create index if not exists order_items_variant_idx
  on public.order_items (variant_id);

-- The existing atomic order RPC must be replaced in the same approved change
-- to accept variant_id per line, validate restaurant ownership/publication/
-- availability, calculate variant price server-side, and write these snapshot
-- fields atomically. No RPC replacement is included here until reviewed.
