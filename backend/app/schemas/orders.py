from enum import Enum
from uuid import UUID
from pydantic import BaseModel, Field

class OrderStatus(str, Enum):
    received='received'; preparing='preparing'; ready='ready'; served='served'; cancelled='cancelled'

class OrderLine(BaseModel):
    dish_id: UUID
    variant_id: UUID | None = None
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

class TableCreate(BaseModel):
    restaurant_id: UUID
    table_number: str = Field(min_length=1, max_length=32)
    display_name: str | None = Field(default=None, max_length=80)

class TableUpdate(BaseModel):
    table_number: str = Field(min_length=1, max_length=32)
    display_name: str | None = Field(default=None, max_length=80)
    is_active: bool

class TableResponse(BaseModel):
    id: UUID
    restaurant_id: UUID
    table_number: str
    display_name: str | None = None
    is_active: bool
    qr_url: str | None = None
    qr_token: str | None = None

class StatusResponse(BaseModel):
    id: UUID
    status: OrderStatus
    total_paise: int
