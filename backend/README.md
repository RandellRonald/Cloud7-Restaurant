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

Copy `.env.example` to `.env` inside `backend/` and enter values locally. The
`BACKEND_DATABASE_URL` must be the development project's TLS pooler/direct
connection string from Supabase Dashboard → Project Settings → Database →
Connect. Do not paste credentials into chat or commit `.env`. The service-role
key and database URL are backend-only secrets.
