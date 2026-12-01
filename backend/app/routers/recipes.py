from fastapi import APIRouter, HTTPException, Query, UploadFile, File, Form, Depends
from app.schemas.recipe import RecipeCreate, RecipeSearchRequest
from app.dependencies.authentication import get_current_user
from app.services import recipe_service, image_service
from app.supabase_client import supabase_admin
from typing import Optional, Literal
import json
from decimal import Decimal
from pydantic import ValidationError

router = APIRouter(prefix="/recipes", tags=["Recipes"])


# GET: Retrieve all recipes
@router.get("/")
# def get_recipes():
#   try:
#      return recipe_service.get_all_recipes()
def get_recipes(
    search: Optional[str] = Query(default=None),
    category: Optional[Literal["breakfast", "lunch", "dinner", "dessert"]] = Query(
        default=None
    ),
):
    try:
        return recipe_service.get_explore_recipes(search=search, category=category)

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error retrieving recipes: {str(e)}"
        )


# POST: Create a recipe with an optional photo
@router.post("/")
async def add_recipe(
    recipename: str = Form(...),
    category: Literal["breakfast", "lunch", "dinner", "dessert"] = Form(...),
    duration: int = Form(...),
    budget: Decimal = Form(...),
    steps: str = Form(...),
    ingredients: str = Form(...),
    # user_id: Optional[int] = Form(default=None),
    photo: Optional[UploadFile] = File(default=None),
    current_user=Depends(get_current_user),
):
    try:
        # 1. Find the TIABI profile of the authenticated user
        profile_response = (
            supabase_admin.table("users")
            .select("user_id, username, role, account_status")
            .eq("auth_uid", str(current_user.id))
            .limit(1)
            .execute()
        )

        if not profile_response.data:
            raise HTTPException(status_code=404, detail="User profile not found")

        profile = profile_response.data[0]

        # 2. Check whether the account is active
        if profile["account_status"] != "active":
            raise HTTPException(status_code=403, detail="Your account is inactive")
        # 1. Prepare ingredients
        ingredients_data = ingredients.strip()

        # If the input is a JSON list, convert it into Python data
        if ingredients_data.startswith("["):
            try:
                ingredients_data = json.loads(ingredients_data)
            except json.JSONDecodeError:
                raise HTTPException(
                    status_code=400, detail="Invalid ingredients JSON format"
                )

        # 2. Prepare recipe data
        recipe_data = {
            "recipename": recipename,
            "category": category,
            "duration": duration,
            "budget": budget,
            "steps": steps,
            "user_id": profile["user_id"],
            "photo": None,
            "ingredients": ingredients_data,
        }

        # 3. Validate using Pydantic
        recipe = RecipeCreate.model_validate(recipe_data)

        # 4. Read the image
        image_data = None
        content_type = None

        if photo is not None:
            image_data = await photo.read()
            content_type = photo.content_type

        # 5. Call the service
        result = recipe_service.create_recipe_with_photo(
            recipe.model_dump(mode="json"), image_data, content_type
        )

        return {"message": "Recipe created successfully", "recipe": result}

    except HTTPException:
        raise

    except ValidationError as e:
        raise HTTPException(status_code=422, detail=e.errors())

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error creating recipe: {str(e)}")

    finally:
        if photo is not None:
            await photo.close()


# GET: Retrieve recipes created by the authenticated user
@router.get("/profile_rp")
def get_my_recipes(current_user=Depends(get_current_user)):
    try:
        # Find the authenticated user's TIABI profile
        profile_response = (
            supabase_admin.table("users")
            .select("user_id, username")
            .eq("auth_uid", str(current_user.id))
            .limit(1)
            .execute()
        )

        if not profile_response.data:
            raise HTTPException(status_code=404, detail="User profile not found")

        # user_id = profile_response.data[0]["user_id"]
        user_id: int = profile_response.data[0]["user_id"]
        # print(f"Authenticated user's TIABI profile found: user_id={user_id}")
        # Retrieve only this user's recipes
        recipes = recipe_service.get_recipes_by_user_id(user_id)

        return {
            "user_id": user_id,
            "username": profile_response.data[0]["username"],
            "total_recipes": len(recipes),
            "recipes": recipes,
        }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error retrieving your recipes: {str(e)}"
        )


# GET: Retrieve one recipe by ID
# @router.get("/{recipe_id}")
# def get_recipe(recipe_id: int):
# try:
#   recipes = recipe_service.get_recipe_by_id(recipe_id)
#  if not recipes:
# raise HTTPException(status_code=404, detail="Recipe not found")
# return recipes[0]
# except HTTPException:
#   raise
# except Exception as e:
#   raise HTTPException(status_code=500, detail=str(e))


# GET: Retrieve one recipe by ID with its ingredients
@router.get("/{recipe_id}")
def get_recipe(recipe_id: int):
    try:
        recipe = recipe_service.get_recipe_by_id(recipe_id)

        if recipe is None:
            raise HTTPException(status_code=404, detail="Recipe not found")

        return recipe

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error retrieving recipe: {str(e)}"
        )


# GET: Retrieve all recipes created by a user
@router.get("/by-user/{user_id}")
def get_recipes_by_user(user_id: int):
    try:
        recipes = recipe_service.get_recipes_by_user_id(user_id)

        return {"user_id": user_id, "total_recipes": len(recipes), "recipes": recipes}

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error retrieving user's recipes: {str(e)}"
        )


@router.post("/search")
def search_recipes(search: RecipeSearchRequest):
    try:
        return recipe_service.search_recipes(search)

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error searching recipes: {str(e)}"
        )
