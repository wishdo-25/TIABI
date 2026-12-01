from fastapi import APIRouter, HTTPException
from pydantic import ValidationError
from app.schemas.user import UserRegister, UserLogin
from app.services import user_service

router = APIRouter(prefix="/users", tags=["Users"])


@router.post("/register")
def register(user: UserRegister):
    try:
        response = user_service.register_user(user.model_dump())

        auth_user = response.user

        if auth_user is None:
            raise HTTPException(status_code=400, detail="Registration failed")

        return {
            "message": "Registration successful",
            "user": {
                "auth_uid": str(auth_user.id),
                "email": auth_user.email,
                "username": user.username,
            },
            "confirmation_required": response.session is None,
        }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Registration failed: {str(e)}")


@router.post("/login")
def login(user: UserLogin):
    try:
        response = user_service.login_user(user.model_dump())

        if response.session is None:
            raise HTTPException(
                status_code=401, detail="Login failed. No active session."
            )

        return {
            "message": "Login successful",
            "user": {
                "auth_uid": str(response.user.id),
                "email": response.user.email,
                "username": user.username,
            },
            "session": {
                "access_token": response.session.access_token,
                "refresh_token": response.session.refresh_token,
                "expires_in": response.session.expires_in,
                "token_type": response.session.token_type,
            },
        }

    except HTTPException:
        raise

    except Exception:
        raise HTTPException(status_code=401, detail="Invalid username or password.")
