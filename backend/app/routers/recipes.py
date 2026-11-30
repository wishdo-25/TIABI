from fastapi import APIRouter, HTTPException
from app.schemas.recipe import RecipeCreate
from app.services import recipe_service

router = APIRouter(prefix="/recipes", tags=["Recipes"])


# GET: Retrieve all recipes
@router.get("/")
def get_recipes():
    try:
        return recipe_service.get_all_recipes()

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# POST: Create a new recipe
@router.post("/")
def add_recipe(recipe: RecipeCreate):
    try:
        recipe_data = recipe.model_dump(mode="json")

        return recipe_service.create_recipe(recipe_data)

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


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
