-- Phase 2.7-2.9 POS foundation. Review and approve before remote application.
alter table public.menu_dishes add column if not exists item_code text;
create unique index if not exists menu_dishes_restaurant_item_code_uidx on public.menu_dishes (restaurant_id, item_code) where item_code is not null;

create table public.table_dining_sessions (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants(id) on delete restrict,
  table_id uuid not null references public.restaurant_tables(id) on delete restrict,
  status text not null default 'open' check (status in ('open','closed')),
  opened_at timestamptz not null default now(),
  closed_at timestamptz,
  opened_by uuid references auth.users(id) on delete set null,
  closed_by uuid references auth.users(id) on delete set null,
  check ((status = 'open' and closed_at is null) or (status = 'closed' and closed_at is not null))
);
create unique index table_dining_sessions_one_open_uidx on public.table_dining_sessions(table_id) where status = 'open';
create index table_dining_sessions_restaurant_idx on public.table_dining_sessions(restaurant_id, status, opened_at desc);

alter table public.orders add column if not exists session_id uuid references public.table_dining_sessions(id) on delete restrict;
alter table public.orders add column if not exists order_source text not null default 'customer' check (order_source in ('customer','waiter'));
alter table public.orders add column if not exists created_by uuid references auth.users(id) on delete set null;
create index orders_session_idx on public.orders(session_id, created_at desc);
create index orders_source_idx on public.orders(restaurant_id, order_source, created_at desc);

create table public.bills (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants(id) on delete restrict,
  session_id uuid not null references public.table_dining_sessions(id) on delete restrict,
  bill_reference text not null,
  subtotal_paise integer not null check (subtotal_paise >= 0),
  discount_paise integer not null default 0 check (discount_paise >= 0 and discount_paise <= subtotal_paise),
  tax_paise integer not null default 0 check (tax_paise >= 0),
  total_paise integer generated always as (subtotal_paise - discount_paise + tax_paise) stored,
  status text not null default 'open' check (status in ('open','settled','cancelled','refunded')),
  created_by uuid references auth.users(id) on delete set null,
  settled_at timestamptz,
  created_at timestamptz not null default now(),
  unique (restaurant_id, bill_reference),
  unique (session_id)
);
create table public.bill_items (
  id uuid primary key default gen_random_uuid(),
  bill_id uuid not null references public.bills(id) on delete cascade,
  order_item_id uuid references public.order_items(id) on delete set null,
  dish_name text not null,
  unit_price_paise integer not null check (unit_price_paise >= 0),
  quantity integer not null check (quantity > 0),
  subtotal_paise integer generated always as (unit_price_paise * quantity) stored
);
create table public.payments (
  id uuid primary key default gen_random_uuid(),
  bill_id uuid not null references public.bills(id) on delete restrict,
  method text not null check (method in ('cash','upi','card')),
  amount_paise integer not null check (amount_paise > 0),
  status text not null default 'settled' check (status in ('settled','refunded','voided')),
  recorded_by uuid references auth.users(id) on delete set null,
  recorded_at timestamptz not null default now()
);
create index bill_items_bill_idx on public.bill_items(bill_id);
create index payments_bill_idx on public.payments(bill_id, status);

alter table public.table_dining_sessions enable row level security;
alter table public.bills enable row level security;
alter table public.bill_items enable row level security;
alter table public.payments enable row level security;
grant select, insert, update on public.table_dining_sessions, public.bills, public.bill_items, public.payments to authenticated;
create policy dining_sessions_staff_only on public.table_dining_sessions for all to authenticated using (private.is_restaurant_staff(restaurant_id)) with check (private.is_restaurant_staff(restaurant_id));
create policy bills_staff_only on public.bills for all to authenticated using (private.is_restaurant_staff(restaurant_id)) with check (private.is_restaurant_staff(restaurant_id));
create policy bill_items_staff_only on public.bill_items for all to authenticated using (exists (select 1 from public.bills b where b.id = bill_id and private.is_restaurant_staff(b.restaurant_id))) with check (exists (select 1 from public.bills b where b.id = bill_id and private.is_restaurant_staff(b.restaurant_id)));
create policy payments_staff_only on public.payments for all to authenticated using (exists (select 1 from public.bills b where b.id = bill_id and private.is_restaurant_staff(b.restaurant_id))) with check (exists (select 1 from public.bills b where b.id = bill_id and private.is_restaurant_staff(b.restaurant_id)));
revoke all on public.table_dining_sessions, public.bills, public.bill_items, public.payments from anon;
