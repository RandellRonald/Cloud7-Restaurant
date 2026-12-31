from fastapi import FastAPI
from backend.app.routers.health import router as health_router
app=FastAPI(title='Cloud7 Restaurant API', version='0.1.0')
app.include_router(health_router, prefix='/api/v1')
