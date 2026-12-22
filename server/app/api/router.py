from fastapi import APIRouter

from app.api.routes import auth, cooked, pantry, planner, recipes, users

api_router = APIRouter()
api_router.include_router(auth.router)
api_router.include_router(recipes.router)
api_router.include_router(pantry.router)
api_router.include_router(planner.router)
api_router.include_router(cooked.router)
api_router.include_router(users.router)
