from app.supabase_client import supabase, supabase_admin
from app.utils.ingredient_parser import parse_ingredient_text
from app.services import image_service


def get_all_recipes():
    response = supabase_admin.table("recipes").select("*").execute()
    return response.data


def create_recipe(recipe_data):

    # 1. Get the ingredient text entered by the user.
    # ingredient_text = recipe_data["ingredients"]

    # 2. Parse the text into structured ingredients.
    # parsed_ingredients = parse_ingredient_text(ingredient_text)

    # 3. Prepare the data to send to the database.
    # recipe_data["ingredients"] = parsed_ingredients

    # 4. Call the PostgreSQL function.
    # response = supabase.rpc(
    print("Calling Supabase RPC...")
    print("Ingredients sent to RPC:", recipe_data["ingredients"])
    response = supabase_admin.rpc(
        "create_recipe_with_ingredients",
        {
            "p_recipename": recipe_data["recipename"],
            "p_category": recipe_data["category"],
            "p_duration": recipe_data["duration"],
            "p_budget": str(recipe_data["budget"]),
            "p_photo": recipe_data["photo"],
            "p_steps": recipe_data["steps"],
            "p_user_id": recipe_data["user_id"],
            "p_ingredients": recipe_data["ingredients"],
        },
    ).execute()

    return response.data


def create_recipe_with_photo(recipe_data, image_data=None, content_type=None):

    uploaded_path = None

    try:
        # 1. Upload the photo if provided
        if image_data is not None:
            print("STEP 1: Uploading recipe image...")
            image_result = image_service.upload_image(
                file_data=image_data, content_type=content_type, folder="recipes"
            )

            recipe_data["photo"] = image_result["url"]
            uploaded_path = image_result["path"]
            print("STEP 1 SUCCESS: Image uploaded")

        else:
            print("STEP 1: No image provided, skipping upload")

        # 2. Create the recipe
        print("STEP 2: Calling create_recipe_with_ingredients RPC...")
        print("Recipe data:", recipe_data)
        # 2. Create the recipe in the database

        result = create_recipe(recipe_data)

        print("STEP 2 SUCCESS: Recipe created")

        return result

    except Exception as e:
        print("ERROR in create_recipe_with_photo:", repr(e))

        if uploaded_path:
            try:
                image_service.delete_image(uploaded_path)
                print("Uploaded image deleted after failure")
            except Exception as delete_error:
                print("Image cleanup failed:", repr(delete_error))

        raise


"""
def get_recipe_by_id(recipe_id: int):
    response = (
        supabase.table("recipes").select("*").eq("recipe_id", recipe_id).execute()
    )

    return response.data
"""


def get_recipe_by_id(recipe_id: int):
    response = (
        supabase_admin.table("recipes")
        .select("*, recipe_ingredients(quantity, ingredients(ingredient_id, name))")
        .eq("recipe_id", recipe_id)
        .execute()
    )

    if not response.data:
        return None

    recipe = response.data[0]

    # Extract the related ingredients
    recipe_ingredients = recipe.get("recipe_ingredients") or []

    ingredients = []

    for item in recipe_ingredients:
        ingredient = item.get("ingredients")

        # Handle the related ingredient if returned as a list
        if isinstance(ingredient, list):
            ingredient = ingredient[0] if ingredient else None

        if ingredient:
            ingredients.append(
                {
                    "ingredient_id": ingredient["ingredient_id"],
                    "name": ingredient["name"],
                    "quantity": item["quantity"],
                }
            )

    # Remove the raw Supabase relationship data
    recipe.pop("recipe_ingredients", None)

    # Add the ingredients in a clean format
    recipe["ingredients"] = ingredients

    return recipe


def get_recipes_by_user_id(user_id: int):
    response = (
        supabase_admin.table("recipes")
        .select("*, recipe_ingredients(quantity, ingredients(ingredient_id, name))")
        .eq("user_id", user_id)
        .execute()
    )

    results = []

    for recipe in response.data:

        recipe_ingredients = recipe.get("recipe_ingredients") or []

        ingredients = []

        for item in recipe_ingredients:
            ingredient = item.get("ingredients")

            if isinstance(ingredient, list):
                ingredient = ingredient[0] if ingredient else None

            if ingredient:
                ingredients.append(
                    {
                        "ingredient_id": ingredient["ingredient_id"],
                        "name": ingredient["name"],
                        "quantity": item["quantity"],
                    }
                )

        # Remove raw relationship data
        recipe.pop("recipe_ingredients", None)

        # Add formatted ingredients
        recipe["ingredients"] = ingredients

        results.append(recipe)

    return results


def get_explore_recipes(search=None, category=None):

    # Get recipes and their related ingredients.
    query = supabase_admin.table("recipes").select(
        "*, recipe_ingredients(quantity, ingredients(ingredient_id, name))"
    )

    # Apply the category filter if one was selected.
    if category:
        query = query.eq("category", category)

    response = query.execute()

    results = []

    # Search text, ignoring uppercase/lowercase and extra spaces.
    search_text = search.strip().casefold() if search else ""

    for recipe in response.data:

        # Get the ingredients of this recipe.
        recipe_ingredients = recipe.get("recipe_ingredients") or []

        ingredients = []

        for item in recipe_ingredients:

            ingredient = item.get("ingredients")

            if isinstance(ingredient, list):
                ingredient = ingredient[0] if ingredient else None

            if ingredient:
                ingredients.append(
                    {
                        "ingredient_id": ingredient["ingredient_id"],
                        "name": ingredient["name"],
                        "quantity": item["quantity"],
                    }
                )

        # Check whether the search text appears in the recipe name.
        recipe_name = recipe["recipename"].casefold()

        name_matches = search_text in recipe_name

        # Check whether the search text appears in any ingredient name.
        ingredient_matches = any(
            search_text in ingredient["name"].casefold() for ingredient in ingredients
        )

        # Include the recipe if its name OR an ingredient matches.
        if search_text and not (name_matches or ingredient_matches):
            continue

        # Remove the raw Supabase relationship field.
        recipe_result = {
            key: value for key, value in recipe.items() if key != "recipe_ingredients"
        }

        # Return ingredients in a simpler structure for Flutter.
        recipe_result["ingredients"] = ingredients

        results.append(recipe_result)

    return results


def search_recipes(search_data):
    # Normalize the ingredients entered by the user.
    # casefold() makes comparison case-insensitive.
    user_ingredients = {
        ingredient.strip().casefold()
        for ingredient in search_data.ingredients
        if ingredient.strip()
    }

    # Get recipes together with their ingredients and quantities.
    query = supabase_admin.table("recipes").select(
        "*, recipe_ingredients(quantity, ingredients(ingredient_id, name))"
    )

    # Apply optional filters in the database.
    if search_data.max_budget is not None:
        query = query.lte("budget", float(search_data.max_budget))

    if search_data.max_duration is not None:
        query = query.lte("duration", search_data.max_duration)

    if search_data.category is not None:
        query = query.eq("category", search_data.category)

    response = query.execute()

    results = []

    for recipe in response.data:
        recipe_ingredients = recipe.get("recipe_ingredients", [])

        # Extract the ingredients belonging to this recipe.
        all_ingredients = []

        for item in recipe_ingredients:
            ingredient = item.get("ingredients")

            # PostgREST normally returns a single related ingredient
            # as a dictionary. Handle a list too, just in case.
            if isinstance(ingredient, list):
                ingredient = ingredient[0] if ingredient else None

            if ingredient:
                all_ingredients.append(
                    {
                        "ingredient_id": ingredient["ingredient_id"],
                        "name": ingredient["name"],
                        "quantity": item["quantity"],
                    }
                )

        # Ignore recipes that have no ingredients.
        if not all_ingredients:
            continue

        matched_ingredients = []
        missing_ingredients = []

        for ingredient in all_ingredients:
            normalized_name = ingredient["name"].strip().casefold()

            if normalized_name in user_ingredients:
                matched_ingredients.append(ingredient)
            else:
                missing_ingredients.append(ingredient)

        # Do not return recipes with zero matching ingredients.
        if not matched_ingredients:
            continue

        # Calculate the percentage of recipe ingredients available.
        match_percentage = (len(matched_ingredients) / len(all_ingredients)) * 100

        # Remove the raw relationship data from the recipe object.
        recipe_result = {
            key: value for key, value in recipe.items() if key != "recipe_ingredients"
        }

        # Add the search information.
        recipe_result["matched_ingredients"] = matched_ingredients
        recipe_result["missing_ingredients"] = missing_ingredients
        recipe_result["match_percentage"] = round(match_percentage, 1)
        recipe_result["is_complete_match"] = len(missing_ingredients) == 0

        results.append(recipe_result)

    # Sort: highest match percentage first.
    # For equal percentages, prefer fewer missing ingredients.
    results.sort(
        key=lambda recipe: (
            -recipe["match_percentage"],
            len(recipe["missing_ingredients"]),
        )
    )

    return results
