from fastapi import FastAPI

# from app.supabase_client import supabase
from app.routers import recipes, users

app = FastAPI(title="TIABI API")

app.include_router(recipes.router)
app.include_router(users.router)


@app.get("/")
def home():
    return {"message": "Welcome to TIABI API"}
