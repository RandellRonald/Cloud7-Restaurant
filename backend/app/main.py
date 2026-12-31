from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from backend.app.routers.health import router as health_router
from backend.app.routers.orders import router as orders_router
from backend.app.routers.tables import router as tables_router
from backend.app.routers.pos import router as pos_router
from backend.app.config import settings
app=FastAPI(title='Cloud7 Restaurant API', version='0.1.0')
app.add_middleware(CORSMiddleware, allow_origins=settings.cors_origins, allow_credentials=True, allow_methods=['GET','POST','PATCH'], allow_headers=['Authorization','Content-Type','Idempotency-Key'])
app.include_router(health_router, prefix='/api/v1')
app.include_router(orders_router, prefix='/api/v1')
app.include_router(tables_router, prefix='/api/v1')
app.include_router(pos_router, prefix='/api/v1')
