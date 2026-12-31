from uuid import UUID
from datetime import datetime, timezone
from fastapi import APIRouter, Depends, Header, HTTPException
from backend.app.core.security import current_user
from backend.app.db import service_client, row_or_404, atomic_order
from backend.app.schemas.orders import OrderCreate, OrderResponse, OrderStatusUpdate, StatusResponse
from backend.app.services.orders import OrderStatus, next_status
from backend.app.services.repository import assert_staff_order, staff_restaurant, token_hash, validate_table

router = APIRouter(tags=['orders'])

@router.post('/table-tokens/validate')
def validate_qr(payload: dict):
    token = payload.get('table_token', '')
    if not isinstance(token, str) or len(token) < 16:
        raise HTTPException(422, 'Invalid table token')
    row = validate_table(token)
    return {'table_id': row['id'], 'restaurant_id': row['restaurant_id'], 'table_number': row['table_number']}

@router.post('/orders', response_model=OrderResponse, status_code=201)
def submit_order(payload: OrderCreate, idempotency_key: str | None = Header(default=None), _user=Depends(lambda: None)):
    # Customer order creation requires a table token and idempotency key in the body; no trusted IDs/totals are accepted.
    table = validate_table(payload.table_token)
    key = str(payload.idempotency_key)
    existing = service_client().table('orders').select('id,status,total_paise').eq('restaurant_id', table['restaurant_id']).eq('idempotency_key', key).limit(1).execute()
    if existing.data:
        return existing.data[0]
    dish_ids = [str(item.dish_id) for item in payload.items]
    dishes = service_client().table('menu_dishes').select('id,restaurant_id,name,price_paise,is_available,is_published').in_('id', dish_ids).execute().data or []
    by_id = {row['id']: row for row in dishes}
    total = 0
    rows = []
    for item in payload.items:
        dish = by_id.get(str(item.dish_id))
        if not dish or dish['restaurant_id'] != table['restaurant_id'] or not dish['is_published']:
            raise HTTPException(422, 'Dish is not available')
        if not dish['is_available']:
            raise HTTPException(409, 'Dish is sold out')
        subtotal = int(dish['price_paise']) * item.quantity
        total += subtotal
        rows.append({'dish_id': dish['id'], 'dish_name': dish['name'], 'unit_price_paise': dish['price_paise'], 'quantity': item.quantity})
    try:
        order = atomic_order(payload.table_token, key, [{'dish_id': str(item.dish_id), 'variant_id': str(item.variant_id) if item.variant_id else None, 'quantity': item.quantity} for item in payload.items])
    except HTTPException:
        raise
    return order

@router.get('/orders/{order_id}/status')
def customer_order_status(order_id: UUID, table_token: str):
    table = validate_table(table_token)
    order = row_or_404(service_client().table('orders').select('id,status,total_paise,table_id').eq('id', str(order_id)).eq('table_id', table['id']).limit(1).execute(), 'Order not found')
    return {'id': order['id'], 'status': order['status'], 'total_paise': order['total_paise']}

@router.post('/orders/{order_id}/cancel')
def customer_cancel_order(order_id: UUID, payload: dict):
    table = validate_table(payload.get('table_token', ''))
    reason = str(payload.get('reason', 'Customer requested cancellation')).strip()
    order = row_or_404(service_client().table('orders').select('id,status,restaurant_id').eq('id', str(order_id)).eq('table_id', table['id']).limit(1).execute(), 'Order not found')
    if order['status'] != 'received': raise HTTPException(409, 'Cancellation is only available before preparation begins')
    updated = row_or_404(service_client().table('orders').update({'status': 'cancelled', 'cancellation_reason': reason, 'cancelled_at': datetime.now(timezone.utc).isoformat()}).eq('id', str(order_id)).eq('status', 'received').execute(), 'Order cancellation failed')
    service_client().table('order_cancellation_events').insert({'order_id': str(order_id), 'restaurant_id': order['restaurant_id'], 'previous_status': 'received', 'reason': reason, 'actor_type': 'customer'}).execute()
    return updated

@router.get('/staff/orders')
def list_orders(status: OrderStatus | None = None, user=Depends(current_user)):
    restaurant = staff_restaurant(user['id'])
    query = service_client().table('orders').select('*').eq('restaurant_id', str(restaurant)).order('created_at', desc=True)
    if status: query = query.eq('status', status.value)
    return query.execute().data or []

@router.patch('/staff/orders/{order_id}/status', response_model=StatusResponse)
def update_status(order_id: UUID, payload: OrderStatusUpdate, user=Depends(current_user)):
    row = assert_staff_order(user['id'], order_id)
    next_status(OrderStatus(row['status']), payload.status)
    updated = row_or_404(service_client().table('orders').update({'status': payload.status.value}).eq('id', str(order_id)).execute(), 'Order update failed')
    service_client().table('order_status_history').insert({'order_id': str(order_id), 'from_status': row['status'], 'to_status': payload.status.value, 'changed_by': user['id']}).execute()
    return updated

@router.post('/staff/orders/{order_id}/cancel', response_model=StatusResponse)
def cancel_order(order_id: UUID, user=Depends(current_user)):
    return update_status(order_id, OrderStatusUpdate(status=OrderStatus.cancelled), user)
