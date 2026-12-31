-- Least-privilege grants for the implemented FastAPI service client.
grant select on table public.restaurants to service_role;
grant select on table public.staff_members to service_role;
grant select, insert on table public.restaurant_tables to service_role;
grant select on table public.menu_dishes to service_role;
grant select, update on table public.orders to service_role;
grant insert on table public.order_status_history to service_role;
