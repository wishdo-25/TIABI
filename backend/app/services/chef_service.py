from app.supabase_client import supabase_admin
from app.services import dish_service, recipe_service


def get_chef_profile(chef_id: int):
    # 1. Retrieve the chef's public information
    chef_response = (
        supabase_admin.table("users")
        .select("user_id, username, profile_image, location, certificate")
        .eq("user_id", chef_id)
        .eq("role", "chef")
        .eq("account_status", "active")
        .limit(1)
        .execute()
    )

    if not chef_response.data:
        return None

    chef = chef_response.data[0]

    # 2. Retrieve the chef's available dishes
    dishes = dish_service.get_dishes_by_chef(chef_id)

    # 3. Retrieve recipes created by this chef
    recipes = recipe_service.get_recipes_by_user_id(chef_id)

    # 4. Return the complete profile
    return {
        "user_id": chef["user_id"],
        "username": chef["username"],
        "profile_image": chef["profile_image"],
        "location": chef["location"],
        "certificate": chef["certificate"],
        "total_dishes": len(dishes),
        "dishes": dishes,
        "total_recipes": len(recipes),
        "recipes": recipes,
    }
