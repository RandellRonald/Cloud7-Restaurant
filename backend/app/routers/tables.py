from fastapi import APIRouter, Depends
from uuid import UUID
from backend.app.config import settings
from backend.app.core.security import current_user
from backend.app.schemas.orders import TableCreate, TableUpdate, TableResponse
from backend.app.services.repository import create_table, rotate_table, update_table

router = APIRouter(prefix='/staff/tables', tags=['tables'])

@router.get('')
def list_tables(user=Depends(current_user)):
    from backend.app.db import service_client
    from backend.app.services.repository import staff_restaurant
    restaurant = staff_restaurant(user['id'])
    return service_client().table('restaurant_tables').select('id,restaurant_id,table_number,display_name,is_active,token_version').eq('restaurant_id', str(restaurant)).order('table_number').execute().data or []

@router.post('', response_model=TableResponse)
def add_table(payload: TableCreate, user=Depends(current_user)):
    row, token = create_table(user['id'], payload)
    return {**row, 'qr_token': token, 'qr_url': f'{settings.customer_menu_url}?table={token}'}

@router.post('/{table_id}/rotate', response_model=TableResponse)
def rotate_qr(table_id: str, user=Depends(current_user)):
    row, token = rotate_table(user['id'], table_id)
    return {**row, 'qr_token': token, 'qr_url': f'{settings.customer_menu_url}?table={token}'}

@router.patch('/{table_id}', response_model=TableResponse)
def edit_table(table_id: str, payload: TableUpdate, user=Depends(current_user)):
    row = update_table(user['id'], UUID(table_id), payload)
    return row
