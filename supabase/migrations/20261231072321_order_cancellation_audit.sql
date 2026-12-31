-- Cancellation audit foundation. Review and approve before remote application.
alter table public.orders add column if not exists cancellation_reason text;
alter table public.orders add column if not exists cancelled_at timestamptz;
alter table public.orders add column if not exists cancelled_by uuid references auth.users(id) on delete set null;
create table public.order_cancellation_events (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete restrict,
  restaurant_id uuid not null references public.restaurants(id) on delete restrict,
  previous_status text not null,
  reason text not null,
  actor_type text not null check (actor_type in ('customer','staff')),
  actor_user_id uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);
create index order_cancellation_events_order_idx on public.order_cancellation_events(order_id, created_at desc);
alter table public.order_cancellation_events enable row level security;
grant select, insert on public.order_cancellation_events to authenticated;
create policy order_cancellation_events_staff_only on public.order_cancellation_events for all to authenticated using (private.is_restaurant_staff(restaurant_id)) with check (private.is_restaurant_staff(restaurant_id));
revoke all on public.order_cancellation_events from anon;
