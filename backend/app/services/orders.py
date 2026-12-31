from dataclasses import dataclass
from uuid import UUID, uuid4
from fastapi import HTTPException
from backend.app.schemas.orders import OrderCreate, OrderStatus

@dataclass(frozen=True)
class DishRecord:
    id: UUID; restaurant_id: UUID; name: str; price_paise: int; is_available: bool; is_published: bool

@dataclass(frozen=True)
class TableRecord:
    id: UUID; restaurant_id: UUID; token_hash: str; is_active: bool

ALLOWED = {OrderStatus.received: {OrderStatus.preparing, OrderStatus.cancelled}, OrderStatus.preparing: {OrderStatus.ready, OrderStatus.cancelled}, OrderStatus.ready: {OrderStatus.served}, OrderStatus.served: set(), OrderStatus.cancelled: set()}

def calculate_total(payload: OrderCreate, table: TableRecord, dishes: dict[UUID, DishRecord]) -> tuple[int, list[tuple[DishRecord,int]]]:
    lines=[]; total=0
    for line in payload.items:
        dish=dishes.get(line.dish_id)
        if not dish or dish.restaurant_id != table.restaurant_id or not dish.is_published: raise HTTPException(422, 'Dish is not available')
        if not dish.is_available: raise HTTPException(409, 'Dish is sold out')
        lines.append((dish,line.quantity)); total += dish.price_paise * line.quantity
    return total, lines

def next_status(current: OrderStatus, requested: OrderStatus) -> OrderStatus:
    if requested not in ALLOWED[current]: raise HTTPException(409, 'Invalid order status transition')
    return requested
