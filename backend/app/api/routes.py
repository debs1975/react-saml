"""API routes for protected resources."""
from fastapi import APIRouter, Depends
from app.auth.middleware import get_current_user

router = APIRouter()


@router.get("/user")
async def get_user(current_user: dict = Depends(get_current_user)):
    """
    Get current authenticated user information.
    
    Args:
        current_user: User data from JWT token (injected by dependency)
        
    Returns:
        dict: User information
    """
    return {
        "email": current_user.get("email"),
        "name": current_user.get("name"),
        "nameid": current_user.get("nameid"),
        "attributes": current_user.get("attributes", {}),
    }


@router.get("/protected")
async def protected_resource(current_user: dict = Depends(get_current_user)):
    """
    Example protected endpoint.
    
    Args:
        current_user: User data from JWT token (injected by dependency)
        
    Returns:
        dict: Protected data
    """
    return {
        "message": "This is a protected resource",
        "user": current_user.get("email"),
        "data": "Sensitive information here"
    }
