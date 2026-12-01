from app.supabase_client import supabase_admin


def create_order(dish_id: int, customer_id: int):
    """
    Create an order for an available dish.
    The customer_id comes from the authenticated user.
    """

    # 1. Check whether the dish exists
    dish_response = (
        supabase_admin.table("dishes")
        .select("dish_id, chef_id, availability, dishname")
        .eq("dish_id", dish_id)
        .limit(1)
        .execute()
    )

    if not dish_response.data:
        raise ValueError("Dish not found.")

    dish = dish_response.data[0]

    # 2. Check whether the dish is available
    if not dish["availability"]:
        raise ValueError("This dish is currently unavailable.")

    # 3. Prevent a chef from ordering their own dish
    if dish["chef_id"] == customer_id:
        raise ValueError("You cannot order your own dish.")

    # 4. Prepare the order
    new_order = {"dish_id": dish_id, "customer_id": customer_id, "status": "pending"}

    # 5. Insert the order into Supabase
    response = supabase_admin.table("orders").insert(new_order).execute()

    if not response.data:
        raise Exception("Failed to create the order.")

    return response.data[0]


def get_orders_by_chef(chef_id: int):
    """
    Retrieve all orders placed for dishes belonging to this chef.
    Include customer and dish information.
    """

    # 1. Retrieve this chef's dishes
    dishes_response = (
        supabase_admin.table("dishes")
        .select("dish_id, dishname")
        .eq("chef_id", chef_id)
        .execute()
    )

    dishes = dishes_response.data or []

    if not dishes:
        return []

    # 2. Get the IDs of those dishes
    dish_ids = [dish["dish_id"] for dish in dishes]

    # 3. Retrieve orders for these dishes
    orders_response = (
        supabase_admin.table("orders")
        .select("*")
        .in_("dish_id", dish_ids)
        .order("order_date", desc=True)
        .execute()
    )

    orders = orders_response.data or []

    if not orders:
        return []

    # 4. Retrieve customer IDs
    customer_ids = list(set(order["customer_id"] for order in orders))

    # 5. Retrieve customer information
    customers_response = (
        supabase_admin.table("users")
        .select("user_id, username, phone_number")
        .in_("user_id", customer_ids)
        .execute()
    )

    customers = customers_response.data or []

    # 6. Create lookup dictionaries
    dishes_by_id = {dish["dish_id"]: dish for dish in dishes}

    customers_by_id = {customer["user_id"]: customer for customer in customers}

    # 7. Combine the information
    results = []

    for order in orders:
        dish = dishes_by_id.get(order["dish_id"])
        customer = customers_by_id.get(order["customer_id"])

        results.append(
            {
                "order_id": order["order_id"],
                "order_date": order["order_date"],
                "status": order["status"],
                "dish": dish,
                "customer": customer,
            }
        )

    return results


def update_order_status(order_id: int, chef_id: int, new_status: str):
    """
    Allow a chef to accept or reject an order
    belonging to one of their dishes.
    """

    # 1. Retrieve the order
    order_response = (
        supabase_admin.table("orders")
        .select("order_id, dish_id, status")
        .eq("order_id", order_id)
        .limit(1)
        .execute()
    )

    if not order_response.data:
        raise ValueError("Order not found.")

    order = order_response.data[0]

    # 2. Retrieve the dish and verify ownership
    dish_response = (
        supabase_admin.table("dishes")
        .select("chef_id")
        .eq("dish_id", order["dish_id"])
        .limit(1)
        .execute()
    )

    if not dish_response.data or dish_response.data[0]["chef_id"] != chef_id:
        raise ValueError("You are not authorized to manage this order.")

    # 3. Only pending orders can be accepted or rejected
    if order["status"] != "pending":
        raise ValueError("Only pending orders can be updated.")

    if new_status not in ["accepted", "rejected"]:
        raise ValueError("Invalid order status.")

    # 4. Update the order
    response = (
        supabase_admin.table("orders")
        .update({"status": new_status})
        .eq("order_id", order_id)
        .eq("status", "pending")
        .execute()
    )

    if not response.data:
        raise ValueError("The order status has already changed.")

    return response.data[0]


def get_orders_by_customer(customer_id: int):
    # 1. Get all orders placed by this customer
    orders_response = (
        supabase_admin.table("orders")
        .select("*")
        .eq("customer_id", customer_id)
        .order("order_date", desc=True)
        .execute()
    )

    orders = orders_response.data or []

    if not orders:
        return []

    # 2. Get all dishes associated with these orders
    dish_ids = list(set(order["dish_id"] for order in orders))

    dishes_response = (
        supabase_admin.table("dishes")
        .select("dish_id, dishname, duration, budget, chef_id")
        .in_("dish_id", dish_ids)
        .execute()
    )

    dishes = dishes_response.data or []

    # 3. Get the chefs who own these dishes
    chef_ids = list(set(dish["chef_id"] for dish in dishes))

    chefs_response = (
        supabase_admin.table("users")
        .select("user_id, username, profile_image, location")
        .in_("user_id", chef_ids)
        .execute()
    )

    chefs = chefs_response.data or []

    # 4. Create dictionaries for easier lookup
    dishes_by_id = {dish["dish_id"]: dish for dish in dishes}

    chefs_by_id = {chef["user_id"]: chef for chef in chefs}

    # 5. Combine order, dish, and chef information
    results = []

    for order in orders:
        dish = dishes_by_id.get(order["dish_id"])

        chef = None
        if dish:
            chef = chefs_by_id.get(dish["chef_id"])

        results.append(
            {
                "order_id": order["order_id"],
                "order_date": order["order_date"],
                "status": order["status"],
                "dish": dish,
                "chef": chef,
            }
        )

    return results
