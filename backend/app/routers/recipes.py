from fastapi import APIRouter, HTTPException, Query, UploadFile, File, Form
from app.schemas.recipe import RecipeCreate, RecipeSearchRequest
from app.services import recipe_service, image_service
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


# POST: Create a new recipe
"""
@router.post("/")
def add_recipe(recipe: RecipeCreate):
    try:
        recipe_data = recipe.model_dump(mode="json")

        return recipe_service.create_recipe(recipe_data)

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
"""


# POST: Create a recipe with an optional photo
@router.post("/")
async def add_recipe(
    recipename: str = Form(...),
    category: Literal["breakfast", "lunch", "dinner", "dessert"] = Form(...),
    duration: int = Form(...),
    budget: Decimal = Form(...),
    steps: str = Form(...),
    ingredients: str = Form(...),
    user_id: Optional[int] = Form(default=None),
    photo: Optional[UploadFile] = File(default=None),
):
    try:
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
            "user_id": user_id,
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


# GET: Retrieve one recipe by ID
@router.get("/{recipe_id}")
def get_recipe(recipe_id: int):
    try:
        recipes = recipe_service.get_recipe_by_id(recipe_id)

        if not recipes:
            raise HTTPException(status_code=404, detail="Recipe not found")

        return recipes[0]

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/search")
def search_recipes(search: RecipeSearchRequest):
    try:
        return recipe_service.search_recipes(search)

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error searching recipes: {str(e)}"
        )
