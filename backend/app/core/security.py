from fastapi import Depends, HTTPException, Header, status
from supabase import Client, create_client
from backend.app.config import settings

def _client() -> Client:
    if not settings.supabase_url or not settings.supabase_publishable_key:
        raise HTTPException(503, 'Authentication service is not configured')
    return create_client(settings.supabase_url, settings.supabase_publishable_key)

def current_user(authorization: str | None = Header(default=None)) -> dict:
    token = require_staff(authorization)
    try:
        user = _client().auth.get_user(token).user
    except Exception as exc:
        raise HTTPException(401, 'Invalid or expired access token') from exc
    if not user or not user.id:
        raise HTTPException(401, 'Invalid access token')
    return {'id': user.id, 'token': token}

def require_staff(authorization: str | None) -> str:
    if not authorization or not authorization.startswith('Bearer '):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Authentication required')
    token=authorization.removeprefix('Bearer ').strip()
    if not token: raise HTTPException(status_code=401, detail='Authentication required')
    return token
