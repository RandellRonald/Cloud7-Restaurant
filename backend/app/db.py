from functools import lru_cache
from fastapi import HTTPException
from supabase import Client, create_client
from backend.app.config import settings

@lru_cache(maxsize=1)
def service_client() -> Client:
    if not settings.supabase_url or not settings.supabase_service_role_key:
        raise HTTPException(503, 'Database service is not configured')
    return create_client(settings.supabase_url, settings.supabase_service_role_key)

def row_or_404(result, message='Resource not found'):
    rows = result.data or []
    if not rows:
        raise HTTPException(404, message)
    return rows[0]
