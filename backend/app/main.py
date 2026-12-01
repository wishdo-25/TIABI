from fastapi import FastAPI

# from app.supabase_client import supabase
from app.routers import recipes, users, dishes, orders, chefs

app = FastAPI(title="TIABI API")

app.include_router(recipes.router)
app.include_router(users.router)
app.include_router(dishes.router)
app.include_router(orders.router)
app.include_router(chefs.router)


@app.get("/")
def home():
    return {"message": "Welcome to TIABI API"}
