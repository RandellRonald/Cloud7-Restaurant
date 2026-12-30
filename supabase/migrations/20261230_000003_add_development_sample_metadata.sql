-- Prepared for approval; do not apply remotely without explicit migration approval.
alter table public.menu_categories add column if not exists is_development_sample boolean not null default false;
alter table public.menu_dishes add column if not exists is_development_sample boolean not null default false;
create index if not exists menu_categories_sample_idx on public.menu_categories (restaurant_id, is_development_sample);
create index if not exists menu_dishes_sample_idx on public.menu_dishes (restaurant_id, is_development_sample);
