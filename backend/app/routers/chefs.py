from fastapi import APIRouter, HTTPException
from app.services import chef_service

router = APIRouter(prefix="/chefs", tags=["Chefs"])


@router.get("/{chef_id}/profile")
def get_chef_profile(chef_id: int):

    try:
        profile = chef_service.get_chef_profile(chef_id)

        if profile is None:
            raise HTTPException(status_code=404, detail="Chef not found.")

        return {"message": "Chef profile retrieved successfully", "profile": profile}

    except HTTPException:
        raise

    except Exception:
        raise HTTPException(status_code=500, detail="Failed to retrieve chef profile.")
