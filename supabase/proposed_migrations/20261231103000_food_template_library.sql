-- PROPOSED ONLY: requires separate remote approval before application.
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

-- Template visibility and manager-write policies require review with the
-- existing restaurant staff authorization model before this is applied.
-- No grants or policies are added by this proposal.
