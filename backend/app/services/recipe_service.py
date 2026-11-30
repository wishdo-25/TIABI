from app.supabase_client import supabase


def get_all_recipes():
    response = supabase.table("recipes").select("*").execute()
    return response.data


def create_recipe(recipe_data):
    response = supabase.table("recipes").insert(recipe_data).execute()

    return response.data


def get_recipe_by_id(recipe_id: int):
    response = (
        supabase.table("recipes").select("*").eq("recipe_id", recipe_id).execute()
    )

    return response.data
