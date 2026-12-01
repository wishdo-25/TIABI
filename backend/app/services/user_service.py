from app.supabase_client import supabase, supabase_admin


def register_user(user_data):
    response = supabase.auth.sign_up(
        {
            "email": user_data["email"],
            "password": user_data["password"],
            "options": {"data": {"username": user_data["username"]}},
        }
    )

    return response


def login_user(user_data):
    # Find the email associated with the username
    result = (
        supabase_admin.table("users")
        .select("email")
        .eq("username", user_data["username"])
        .execute()
    )

    if not result.data:
        raise ValueError("Invalid username or password")

    email = result.data[0]["email"]

    # Authenticate using Supabase Auth
    response = supabase.auth.sign_in_with_password(
        {"email": email, "password": user_data["password"]}
    )

    return response


"""
def login_user(user_data):

    # Step 1: Find the user's email
    try:
        result = (
            supabase_admin.table("users")
            .select("email")
            .eq("username", user_data["username"])
            .execute()
        )

        print("USERNAME LOOKUP RESULT:", result.data)

    except Exception as e:
        print("DATABASE LOOKUP ERROR:", repr(e))
        raise

    if not result.data:
        raise ValueError("Username not found")

    email = result.data[0]["email"]

    # Step 2: Authenticate with Supabase
    try:
        response = supabase.auth.sign_in_with_password(
            {"email": email, "password": user_data["password"]}
        )

        print("SUPABASE LOGIN SUCCESS")

        return response

    except Exception as e:
        print("SUPABASE AUTH ERROR:", repr(e))
        raise
"""
