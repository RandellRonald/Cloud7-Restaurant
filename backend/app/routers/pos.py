from datetime import datetime
from uuid import UUID
import json
import psycopg
from fastapi import APIRouter, Depends, HTTPException
from backend.app.config import settings
from backend.app.core.security import current_user
from backend.app.db import service_client

router = APIRouter(prefix='/staff', tags=['pos'])

def db_call(sql: str, params: tuple):
    if not settings.backend_database_url: raise HTTPException(503, 'Database connection is not configured')
    try:
        with psycopg.connect(settings.backend_database_url, row_factory=psycopg.rows.dict_row) as conn:
            with conn.cursor() as cur:
                cur.execute(sql, params); row = cur.fetchone()
            conn.commit(); return row
    except psycopg.Error as exc: raise HTTPException(422, 'POS operation failed') from exc

def staff_restaurant(user_id: str, roles: tuple[str, ...] = ('owner','manager','waiter','cashier','kitchen')):
    result = service_client().table('staff_members').select('restaurant_id,role').eq('user_id', user_id).execute()
    for row in result.data or []:
        if row['role'] in roles: return row['restaurant_id'], row['role']
    raise HTTPException(403, 'Insufficient restaurant permission')

@router.post('/sessions')
def open_session(payload: dict, user=Depends(current_user)):
    restaurant, _ = staff_restaurant(user['id'], ('owner','manager','waiter'))
    table = service_client().table('restaurant_tables').select('id,restaurant_id').eq('id', payload.get('table_id')).eq('restaurant_id', restaurant).eq('is_active', True).limit(1).execute().data
    if not table: raise HTTPException(404, 'Active table not found')
    return db_call('select * from private.get_or_create_dining_session(%s,%s,%s,%s)', (restaurant, payload['table_id'], user['id'], 'waiter'))

@router.post('/waiter/orders')
def waiter_order(payload: dict, user=Depends(current_user)):
    staff_restaurant(user['id'], ('owner','manager','waiter'))
    items = payload.get('items')
    if not isinstance(items, list) or not items: raise HTTPException(422, 'Items are required')
    return db_call('select * from private.create_waiter_order_atomic(%s,%s,%s,%s::jsonb)', (payload['session_id'], user['id'], payload['idempotency_key'], json.dumps(items)))

@router.post('/bills/{session_id}')
def create_bill(session_id: UUID, payload: dict | None = None, user=Depends(current_user)):
    staff_restaurant(user['id'], ('owner','manager','cashier'))
    body = payload or {}
    return db_call('select * from private.create_bill_atomic(%s,%s,%s,%s)', (str(session_id), user['id'], int(body.get('discount_paise', 0)), int(body.get('tax_paise', 0))))

@router.post('/bills/{bill_id}/settle')
def settle_bill(bill_id: UUID, payload: dict, user=Depends(current_user)):
    staff_restaurant(user['id'], ('owner','manager','cashier'))
    return db_call('select * from private.settle_payment_atomic(%s,%s,%s,%s)', (str(bill_id), user['id'], payload.get('method'), int(payload.get('amount_paise', 0))))

@router.post('/bills/{bill_id}/refund')
def refund_bill(bill_id: UUID, payload: dict, user=Depends(current_user)):
    staff_restaurant(user['id'], ('owner','manager'))
    return db_call('select * from private.refund_bill_atomic(%s,%s,%s)', (str(bill_id), user['id'], payload.get('reason', '')))

@router.get('/reports/summary')
def sales_summary(start: datetime, end: datetime, user=Depends(current_user)):
    restaurant, _ = staff_restaurant(user['id'], ('owner','manager','cashier'))
    if not settings.backend_database_url: raise HTTPException(503, 'Database connection is not configured')
    with psycopg.connect(settings.backend_database_url, row_factory=psycopg.rows.dict_row) as conn:
        with conn.cursor() as cur:
            cur.execute('select * from private.sales_summary(%s,%s,%s)', (restaurant, start, end)); return cur.fetchall()

@router.post('/orders/{order_id}/cancel')
def cancel_order(order_id: UUID, payload: dict, user=Depends(current_user)):
    restaurant, role = staff_restaurant(user['id'], ('owner','manager','waiter','kitchen'))
    reason = str(payload.get('reason', '')).strip()
    if not reason: raise HTTPException(422, 'Cancellation reason is required')
    if role == 'kitchen' and payload.get('status') == 'served': raise HTTPException(403, 'Kitchen cannot cancel served orders')
    return db_call("with current as (select * from public.orders where id=%s and restaurant_id=%s for update), updated as (update public.orders o set status='cancelled', cancellation_reason=%s, cancelled_at=now(), cancelled_by=%s from current c where o.id=c.id and c.status in ('received','preparing') returning o.*) insert into public.order_cancellation_events(order_id,restaurant_id,previous_status,reason,actor_type,actor_user_id) select id,restaurant_id,status,%s,'staff',%s from current returning (select row_to_json(updated) from updated)", (str(order_id), restaurant, reason, user['id'], reason, user['id']))
