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

The POS foundation migration `20261231070254_pos_sessions_billing_reporting` is
applied to the development project. It extends
`menu_dishes` with an optional restaurant-scoped `item_code`, add
`table_dining_sessions`, and add immutable bill/payment records. All interfaces
continue to use `menu_categories` and `menu_dishes` as the single menu source;
historical order and bill snapshots are authoritative for totals and reports.

All five public tables have Row Level Security enabled. Anonymous access is limited to published categories, dishes and published settings. Restaurant ownership and staff-management rows are not publicly readable.

## Authorization

Staff access is based on `staff_members` and `auth.uid()`. The restricted `private.is_restaurant_staff(uuid)` function uses a fixed `search_path = public`, schema-qualified references, revoked `PUBLIC` execution and an explicit `authenticated` grant to avoid recursive policy evaluation.

## Storage

The `dish-images` public bucket is created by the migration. Anonymous/authenticated reads are allowed for this public dish-image bucket. Inserts, updates and deletes require authenticated staff membership for the restaurant UUID in the first storage path segment.

## Verification

- Migration history contains `initial_restaurant_foundation`.
- Ordering migrations `20261231051749`, `20261231052914` and grant migration
  `20261231060734` are applied to the development project.
- `private.create_order_atomic` is executable only by `service_role`.
- Backend service grants are least-privilege and exclude anonymous access and
  unnecessary DELETE privileges.
- Isolated live order creation, snapshots, status history, idempotency and
  invalid-token rejection were verified.
- Security advisor: leaked-password protection remains disabled.
- Health advisor: no lints.
- Performance advisor: informational missing covering indexes for `menu_dishes.category_id` and `restaurants.owner_user_id`; policy and unused-index notices require follow-up after representative data/query workloads exist.

## Pending integration

No service-role key or credential is stored in this repository. Full
cross-restaurant and authenticated staff browser verification remains tracked.
