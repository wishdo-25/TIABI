from fastapi import APIRouter, HTTPException, Depends
from app.schemas.dish import DishCreate, DishSearchRequest
from app.services import dish_service
from app.dependencies.authentication import require_role

router = APIRouter(prefix="/dishes", tags=["Dishes"])


# POST: Create a new dish (Chef only)
@router.post("/")
def create_dish(dish_data: DishCreate, chef=Depends(require_role("chef"))):
    try:
        # Get the authenticated chef's integer user_id
        chef_id = chef["user_id"]

        # Create the dish
        result = dish_service.create_dish(dish_data.model_dump(mode="json"), chef_id)

        return {"message": "Dish created successfully", "dish": result}

    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error creating dish: {str(e)}")


# GET: Retrieve the authenticated chef's dishes
@router.get("/my-dishes")
def get_my_dishes(chef=Depends(require_role("chef"))):
    try:
        chef_id = chef["user_id"]

        dishes = dish_service.get_dishes_by_chef(chef_id)

        return {
            "chef_id": chef_id,
            "chef_username": chef["username"],
            "total_dishes": len(dishes),
            "dishes": dishes,
        }

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error retrieving your dishes: {str(e)}"
        )


# POST: Search for available dishes (Client)
@router.post("/search")
def search_dishes(search_data: DishSearchRequest):
    try:
        results = dish_service.search_dishes(search_data.model_dump(mode="json"))

        return {"total_results": len(results), "dishes": results}

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error searching for dishes: {str(e)}"
        )
