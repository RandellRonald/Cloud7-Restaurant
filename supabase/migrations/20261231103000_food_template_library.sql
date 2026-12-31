-- Approved migration: reusable food-template library.
-- Food templates are reusable suggestions, not customer-orderable products.

create table if not exists public.food_templates (
  id uuid primary key default gen_random_uuid(),
  template_code text not null unique,
  name text not null,
  suggested_category text not null,
  description text,
  suggested_portions jsonb not null default '[]'::jsonb,
  representative_image_path text,
  source_reference text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists food_templates_category_idx
  on public.food_templates (suggested_category, name);

alter table public.food_templates enable row level security;

grant select on public.food_templates to authenticated;
grant insert, update, delete on public.food_templates to authenticated;

create policy food_templates_staff_select
  on public.food_templates for select to authenticated
  using (exists (
    select 1 from public.staff_members
    where user_id = (select auth.uid())
  ));

create policy food_templates_staff_write
  on public.food_templates for all to authenticated
  using (exists (
    select 1 from public.staff_members
    where user_id = (select auth.uid())
  ))
  with check (exists (
    select 1 from public.staff_members
    where user_id = (select auth.uid())
  ));
