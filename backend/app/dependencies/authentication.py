from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

# from app.dependencies.authentication import get_current_user
from app.supabase_client import supabase, supabase_admin

security = HTTPBearer()


def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security)):
    token = credentials.credentials

    try:
        response = supabase.auth.get_user(token)

        if response.user is None:
            raise HTTPException(status_code=401, detail="Invalid authentication token")

        return response.user

    except HTTPException:
        raise
    except Exception:
        raise HTTPException(
            status_code=401, detail="Invalid or expired authentication token"
        )


def require_role(*allowed_roles):
    def role_checker(current_user=Depends(get_current_user)):

        result = (
            supabase_admin.table("users")
            .select("user_id, username, role, account_status")
            .eq("auth_uid", str(current_user.id))
            .limit(1)
            .execute()
        )

        if not result.data:
            raise HTTPException(status_code=404, detail="User profile not found")

        profile = result.data[0]

        if profile["account_status"] != "active":
            raise HTTPException(status_code=403, detail="Your account is inactive")

        if profile["role"] not in allowed_roles:
            raise HTTPException(
                status_code=403,
                detail="You do not have permission to access this resource",
            )

        return profile

    return role_checker
