from fastapi import APIRouter, Depends
from backend.app.core.security import current_user
from backend.app.schemas.orders import TableCreate, TableResponse
from backend.app.services.repository import create_table

router = APIRouter(prefix='/staff/tables', tags=['tables'])

@router.post('', response_model=TableResponse)
def add_table(payload: TableCreate, user=Depends(current_user)):
    row, _token = create_table(user['id'], payload)
    # The token is intentionally not persisted in the response model; issue it through a controlled QR endpoint.
    return row
