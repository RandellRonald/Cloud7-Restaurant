# Supabase integration

The backend uses the publishable key only for validating Supabase Auth access
tokens and a server-side service-role key for protected database operations.
Neither key is committed. Runtime configuration is supplied through environment
variables (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, and
`SUPABASE_SERVICE_ROLE_KEY`). The service-role key must never be sent to either
frontend.

The ordering foundation migration was reconciled against the remote ledger and
applied as `20261231051749_phase2_ordering_foundation`. The three earlier local
migrations were renamed to their verified remote versions. Exact historical SQL
comparison was not possible because the CLI schema dump requires Docker, which
is not installed; structural catalog verification was completed instead.

The pricing correction remains in `supabase/proposed_migrations/` and is not an
executable migration. It requires separate approval and fixture provenance.

All ordering tables have RLS enabled. Staff access is tenant-scoped through the
existing `private.is_restaurant_staff` function. Customer order creation is
intentionally fail-closed until a reviewed transactional RPC is available.
