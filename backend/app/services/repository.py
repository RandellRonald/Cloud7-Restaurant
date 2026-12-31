import hashlib
import secrets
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

def assert_staff_order(user_id: str, order_id: UUID):
    row = row_or_404(service_client().table('orders').select('*').eq('id', str(order_id)).limit(1).execute(), 'Order not found')
    staff_restaurant(user_id, UUID(row['restaurant_id']))
    return row
