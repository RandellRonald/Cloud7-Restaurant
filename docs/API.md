# Cloud7 Restaurant API — Phase 2.1 Contract

The backend is a FastAPI modular monolith. Frontends use only publishable
Supabase configuration; service-role credentials remain server-side.

## Customer

- `POST /api/v1/table-tokens/validate` validates a QR token and returns only an
  active table reference. Tokens are hashed server-side and revocable.
- `POST /api/v1/orders` accepts dish IDs, quantities, a table token and an
  idempotency key. The server rechecks table status, publication, availability,
  current prices and calculates totals transactionally.
- `GET /api/v1/orders/{order_id}/status` requires the validated table-session
  proof associated with the order.

## Staff

- `GET /api/v1/staff/orders?status=...` lists orders for the authenticated staff
  member's restaurant.
- `PATCH /api/v1/staff/orders/{order_id}/status` validates the transition and
  appends an audit row in one transaction.
- `POST /api/v1/staff/orders/{order_id}/cancel` performs authorized cancellation.
- `GET|POST|PATCH /api/v1/staff/tables` manages tables and rotates QR tokens.

All staff endpoints require Supabase Auth and restaurant membership. Customer
requests never submit trusted restaurant IDs or totals.

## Status lifecycle

`received → preparing → ready → served`. Cancellation is allowed only before
`served` and always creates an audit-history record.

## Realtime

Supabase Realtime may notify authorized staff clients. The database remains
authoritative; clients reload current orders after reconnecting.

Customer submission calls the private `create_order_atomic` RPC through the
backend. Prices, restaurant ownership and totals are resolved server-side.
