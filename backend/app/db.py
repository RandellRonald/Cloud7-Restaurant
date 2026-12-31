from functools import lru_cache
from fastapi import HTTPException
from supabase import Client, create_client
import psycopg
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

def atomic_order(table_token: str, idempotency_key: str, items: list[dict]) -> dict:
    if not settings.backend_database_url:
        raise HTTPException(503, 'Transactional database connection is not configured')
    try:
        with psycopg.connect(settings.backend_database_url, row_factory=psycopg.rows.dict_row) as connection:
            with connection.cursor() as cursor:
                cursor.execute('select * from private.create_order_atomic(%s, %s, %s::jsonb)', (table_token, idempotency_key, __import__('json').dumps(items)))
                row = cursor.fetchone()
            connection.commit()
            return row
    except psycopg.Error as exc:
        raise HTTPException(422, 'Order could not be created') from exc
