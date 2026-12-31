from uuid import uuid4
import pytest
from fastapi import HTTPException
from backend.app.schemas.orders import OrderCreate, OrderStatus
from backend.app.services.orders import DishRecord, TableRecord, calculate_total, next_status

def fixture():
    restaurant=uuid4(); table=TableRecord(uuid4(),restaurant,'hash',True); dish=DishRecord(uuid4(),restaurant,'Pasta',68000,True,True)
    return table,dish

def test_integer_paise_total():
    table,dish=fixture(); payload=OrderCreate(table_token='x'*16,idempotency_key=uuid4(),items=[{'dish_id':str(dish.id),'quantity':2}])
    assert calculate_total(payload,table,{dish.id:dish})[0] == 136000

def test_sold_out_rejected():
    table,dish=fixture(); dish=DishRecord(dish.id,dish.restaurant_id,dish.name,dish.price_paise,False,True); payload=OrderCreate(table_token='x'*16,idempotency_key=uuid4(),items=[{'dish_id':str(dish.id),'quantity':1}])
    with pytest.raises(HTTPException) as error: calculate_total(payload,table,{dish.id:dish})
    assert error.value.status_code == 409

def test_tenant_isolation():
    table,dish=fixture(); other=DishRecord(dish.id,uuid4(),dish.name,dish.price_paise,True,True); payload=OrderCreate(table_token='x'*16,idempotency_key=uuid4(),items=[{'dish_id':str(dish.id),'quantity':1}])
    with pytest.raises(HTTPException): calculate_total(payload,table,{dish.id:other})

def test_status_transition():
    assert next_status(OrderStatus.received,OrderStatus.preparing)==OrderStatus.preparing
    with pytest.raises(HTTPException): next_status(OrderStatus.served,OrderStatus.preparing)
