from app.supabase_client import supabase_admin


def create_dish(dish_data: dict, chef_id: int):
    """
    Create a dish for the authenticated chef.
    If a recipe is provided, verify that it belongs to this chef.
    """

    recipe_id = dish_data.get("recipe_id")

    # 1. If a recipe was selected, verify its ownership
    if recipe_id is not None:
        recipe_response = (
            supabase_admin.table("recipes")
            .select("recipe_id")
            .eq("recipe_id", recipe_id)
            .eq("user_id", chef_id)
            .limit(1)
            .execute()
        )

        if not recipe_response.data:
            raise ValueError(
                "The selected recipe does not exist or does not belong to you."
            )

    # 2. Prepare the dish data
    new_dish = {
        "dishname": dish_data["dishname"],
        "duration": dish_data["duration"],
        "budget": dish_data["budget"],
        "chef_id": chef_id,
        "recipe_id": recipe_id,
        "availability": True,
    }

    # 3. Insert the dish into Supabase
    response = supabase_admin.table("dishes").insert(new_dish).execute()

    if not response.data:
        raise Exception("Failed to create the dish.")

    return response.data[0]


def get_dishes_by_chef(chef_id: int):
    """
    Retrieve all dishes created by a specific chef.
    """

    response = (
        supabase_admin.table("dishes")
        .select("*")
        .eq("chef_id", chef_id)
        .order("dish_id", desc=True)
        .execute()
    )

    return response.data or []


def get_dish_by_id(dish_id: int):
    """
    Retrieve one dish by its ID.
    """

    response = (
        supabase_admin.table("dishes")
        .select("*")
        .eq("dish_id", dish_id)
        .limit(1)
        .execute()
    )

    if not response.data:
        return None

    return response.data[0]


def search_dishes(search_data: dict):
    """
    Search for available dishes using name, maximum duration,
    and maximum budget. Also retrieve the chef's public information.
    """

    # 1. Find matching available dishes
    response = (
        supabase_admin.table("dishes")
        .select("*")
        .ilike("dishname", f"%{search_data['dishname']}%")
        .lte("duration", search_data["max_duration"])
        .lte("budget", search_data["max_budget"])
        .eq("availability", True)
        .order("budget")
        .execute()
    )

    dishes = response.data or []

    # No matching dishes
    if not dishes:
        return []

    # 2. Collect the chef IDs without duplicates
    chef_ids = list(set(dish["chef_id"] for dish in dishes))

    # 3. Retrieve the public profiles of those chefs
    chefs_response = (
        supabase_admin.table("users")
        .select("user_id, username, profile_image, location")
        .in_("user_id", chef_ids)
        .eq("role", "chef")
        .eq("account_status", "active")
        .execute()
    )

    chefs = chefs_response.data or []

    # 4. Create a dictionary to find a chef by their ID
    chefs_by_id = {chef["user_id"]: chef for chef in chefs}

    # 5. Attach the chef's information to each dish
    results = []

    for dish in dishes:
        chef = chefs_by_id.get(dish["chef_id"])

        # Don't return dishes whose chef is inactive or not a chef
        if chef is None:
            continue

        results.append(
            {
                "dish_id": dish["dish_id"],
                "dishname": dish["dishname"],
                "duration": dish["duration"],
                "budget": dish["budget"],
                "availability": dish["availability"],
                "recipe_id": dish["recipe_id"],
                "chef": chef,
            }
        )

    return results
