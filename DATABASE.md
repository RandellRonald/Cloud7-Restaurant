# Cloud7 Restaurant Database

Target project: `cloud7-restaurant-dev` (`qexxppmcgthnluddhzoj`)

Migration applied: `20261230201932_initial_restaurant_foundation`

Phase 2.1 migration prepared but not remotely applied:
`supabase/migrations/20261230_000004_phase2_ordering_foundation.sql`.

## Tables

- `restaurants`: restaurant identity and owner reference.
- `staff_members`: restaurant membership and staff role (`owner`, `manager`, `editor`, `viewer`).
- `menu_categories`: ordered, publishable menu categories.
- `menu_dishes`: ordered dishes with descriptions, integer `price_paise`, availability, publication state and optional Storage path.
- `restaurant_settings`: per-restaurant published theme (`midnight`, `forest`, `burgundy`, `terracotta`). Midnight is the default.

All five public tables have Row Level Security enabled. Anonymous access is limited to published categories, dishes and published settings. Restaurant ownership and staff-management rows are not publicly readable.

## Authorization

Staff access is based on `staff_members` and `auth.uid()`. The restricted `private.is_restaurant_staff(uuid)` function uses a fixed `search_path = public`, schema-qualified references, revoked `PUBLIC` execution and an explicit `authenticated` grant to avoid recursive policy evaluation.

## Storage

The `dish-images` public bucket is created by the migration. Anonymous/authenticated reads are allowed for this public dish-image bucket. Inserts, updates and deletes require authenticated staff membership for the restaurant UUID in the first storage path segment.

## Verification

- Migration history contains `initial_restaurant_foundation`.
- Security advisor: no lints.
- Health advisor: no lints.
- Performance advisor: informational missing covering indexes for `menu_dishes.category_id` and `restaurants.owner_user_id`; policy and unused-index notices require follow-up after representative data/query workloads exist.

## Pending integration

Client authentication, CRUD, image-management flows, theme synchronization, seed data and authorization tests require Supabase client configuration and a non-privileged staff test identity. No service-role key or credential is stored in this repository.
