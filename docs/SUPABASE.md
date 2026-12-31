# Supabase integration

The backend uses the publishable key only for validating Supabase Auth access
tokens and a server-side service-role key for protected database operations.
Neither key is committed. Runtime configuration is supplied through environment
variables (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, and the modern
`SUPABASE_SECRET_KEY` (or legacy `SUPABASE_SERVICE_ROLE_KEY`),
`BACKEND_DATABASE_URL`, and
`SUPABASE_JWT_ISSUER`). The service-role key and database URL must never be sent to either
frontend.

The backend loads `backend/.env` by absolute path, so it works whether Uvicorn
is started from the repository root or from `backend/`. A PostgreSQL password
failure after reaching the Supabase host indicates an invalid or stale local
password; replace only the password in `BACKEND_DATABASE_URL` using the current
Database → Connect credentials. TLS verification remains enabled.

The ordering foundation migration was reconciled against the remote ledger and
applied as `20261231051749_phase2_ordering_foundation`. The three earlier local
migrations were renamed to their verified remote versions. Exact historical SQL
comparison was not possible because the CLI schema dump requires Docker, which
is not installed; structural catalog verification was completed instead.

The pricing correction remains in `supabase/proposed_migrations/` and is not an
executable migration. It requires separate approval and fixture provenance.

All ordering tables have RLS enabled. Staff access is tenant-scoped through the
existing `private.is_restaurant_staff` function. Customer order creation is
implemented by the private `create_order_atomic(text, uuid, jsonb)` RPC. It
validates the hashed table token, serializes idempotency retries, revalidates
dishes and prices, and creates the order, immutable items and initial status
atomically. Only `service_role` may execute it; `anon` and `authenticated`
execution are revoked.

The backend role grant migration `20261231060734_grant_backend_role_privileges`
grants only the operations used by FastAPI; it does not grant anonymous access,
DELETE, or blanket privileges. Live verification reached PostgreSQL and the
Supabase API, and an isolated order fixture persisted, retried idempotently,
rejected conflicting reuse, and was removed.

Current advisor findings: leaked-password protection is disabled, and existing
menu/settings/staff tables have multiple permissive authenticated SELECT
policies. These remain documented warnings; no policy was weakened or changed.

The POS foundation migration `20261231070254_pos_sessions_billing_reporting` is
applied to the development project. It does not create a duplicate menu: it adds optional item codes to
`menu_dishes`, groups orders through table dining sessions, and stores immutable
bill items and payment settlement records.
