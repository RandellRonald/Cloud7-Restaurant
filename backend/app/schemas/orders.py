from enum import Enum
from uuid import UUID
from pydantic import BaseModel, Field

class OrderStatus(str, Enum):
    received='received'; preparing='preparing'; ready='ready'; served='served'; cancelled='cancelled'

class OrderLine(BaseModel):
    dish_id: UUID
    quantity: int = Field(gt=0, le=50)

class OrderCreate(BaseModel):
    table_token: str = Field(min_length=16, max_length=512)
    idempotency_key: UUID
    items: list[OrderLine] = Field(min_length=1, max_length=50)

class OrderStatusUpdate(BaseModel):
    status: OrderStatus

class OrderResponse(BaseModel):
    id: UUID
    status: OrderStatus
    total_paise: int = Field(ge=0)
