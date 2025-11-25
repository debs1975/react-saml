"""SAML utility functions."""
from typing import Dict
from fastapi import Request


def prepare_request_data(request: Request) -> Dict:
    """
    Prepare request data for python3-saml library.
    
    Args:
        request: FastAPI Request object
        
    Returns:
        dict: Request data formatted for python3-saml
    """
    url_data = request.url
    
    return {
        "https": "on" if url_data.scheme == "https" else "off",
        "http_host": request.headers.get("host", url_data.netloc),
        "server_port": url_data.port or (443 if url_data.scheme == "https" else 80),
        "script_name": request.url.path,
        "get_data": dict(request.query_params),
        "post_data": {},  # Will be filled for POST requests
    }


async def prepare_post_request_data(request: Request) -> Dict:
    """
    Prepare POST request data for python3-saml library.
    
    Args:
        request: FastAPI Request object
        
    Returns:
        dict: Request data with POST data included
    """
    form_data = await request.form()
    request_data = prepare_request_data(request)
    request_data["post_data"] = dict(form_data)
    
    return request_data
