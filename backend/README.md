# Cloud7 Restaurant FastAPI backend

Phase 2.2 modular-monolith backend. Privileged Supabase credentials remain
server-side. Staff routes validate Supabase access tokens and membership in
`staff_members`; all restaurant queries are tenant-scoped. Customer order
submission revalidates table tokens, dish publication, availability and current
prices. It remains fail-closed until the reviewed transactional order RPC is
available. It calls the private `create_order_atomic` RPC over the server-side
PostgreSQL connection; missing database configuration fails closed.

Implemented routes include health/readiness, QR-token validation, protected
table creation, staff order listing, status transitions and cancellation.

Run locally:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload
pytest
```
