# Cloud7 Restaurant FastAPI backend

Phase 2.2 modular-monolith foundation. The API will keep privileged Supabase
credentials server-side, validate Supabase JWTs, resolve restaurant membership
from `staff_members`, and perform order creation through one transactional
database function. The current local milestone includes health endpoints and
pure order-validation services; remote order-table migration is pending MCP
availability.

Run locally:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload
pytest
```
