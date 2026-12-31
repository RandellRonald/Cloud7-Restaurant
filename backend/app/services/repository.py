import hashlib
import secrets
import psycopg
from backend.app.config import settings
from uuid import UUID
from fastapi import HTTPException
from backend.app.db import service_client, row_or_404

def token_hash(token: str) -> str:
    return hashlib.sha256(token.encode('utf-8')).hexdigest()

def staff_restaurant(user_id: str, restaurant_id: UUID | None = None) -> UUID:
    q = service_client().table('staff_members').select('restaurant_id').eq('user_id', user_id).eq('is_active', True)
    if restaurant_id:
        q = q.eq('restaurant_id', str(restaurant_id))
    row = row_or_404(q.limit(1).execute(), 'Restaurant staff membership required')
    return UUID(row['restaurant_id'])

def validate_table(token: str):
    row = row_or_404(service_client().table('restaurant_tables').select('*').eq('token_hash', token_hash(token)).eq('is_active', True).limit(1).execute(), 'Invalid or inactive table token')
    return row

def create_table(user_id: str, payload):
    staff_restaurant(user_id, payload.restaurant_id)
    raw = secrets.token_urlsafe(32)
    data = {'restaurant_id': str(payload.restaurant_id), 'table_number': payload.table_number, 'display_name': payload.display_name, 'token_hash': token_hash(raw)}
    row = row_or_404(service_client().table('restaurant_tables').insert(data).execute(), 'Unable to create table')
    return row, raw

def rotate_table(user_id: str, table_id: UUID):
    row = row_or_404(service_client().table('restaurant_tables').select('*').eq('id', str(table_id)).limit(1).execute(), 'Table not found')
    staff_restaurant(user_id, UUID(row['restaurant_id']))
    raw = secrets.token_urlsafe(32)
    if not settings.backend_database_url:
        raise HTTPException(503, 'Transactional database connection is not configured')
    with psycopg.connect(settings.backend_database_url, row_factory=psycopg.rows.dict_row) as connection:
        with connection.cursor() as cursor:
            cursor.execute('update public.restaurant_tables set token_hash=%s, token_version=token_version+1, is_active=true, updated_at=now() where id=%s returning *', (token_hash(raw), str(table_id)))
            updated = cursor.fetchone()
        connection.commit()
    if not updated: raise HTTPException(404, 'Table not found')
    return updated, raw

def update_table(user_id: str, table_id: UUID, payload):
    row = row_or_404(service_client().table('restaurant_tables').select('*').eq('id', str(table_id)).limit(1).execute(), 'Table not found')
    staff_restaurant(user_id, UUID(row['restaurant_id']))
    result = service_client().table('restaurant_tables').update({'table_number': payload.table_number, 'display_name': payload.display_name, 'is_active': payload.is_active}).eq('id', str(table_id)).execute()
    return row_or_404(result, 'Unable to update table')

def assert_staff_order(user_id: str, order_id: UUID):
    row = row_or_404(service_client().table('orders').select('*').eq('id', str(order_id)).limit(1).execute(), 'Order not found')
    staff_restaurant(user_id, UUID(row['restaurant_id']))
    return row
