from fastapi import HTTPException, status

def require_staff(authorization: str | None) -> str:
    if not authorization or not authorization.startswith('Bearer '):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Authentication required')
    token=authorization.removeprefix('Bearer ').strip()
    if not token: raise HTTPException(status_code=401, detail='Authentication required')
    return token
