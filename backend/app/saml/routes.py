"""SAML authentication routes."""
from fastapi import APIRouter, Request, Response
from fastapi.responses import HTMLResponse, RedirectResponse
from onelogin.saml2.auth import OneLogin_Saml2_Auth
from onelogin.saml2.settings import OneLogin_Saml2_Settings

from app.saml.settings import get_saml_settings
from app.saml.utils import prepare_request_data, prepare_post_request_data
from app.auth.session import create_access_token
from app.config import settings

router = APIRouter()


@router.get("/metadata")
async def metadata():
    """
    Return SAML SP metadata XML.
    
    This endpoint provides the Service Provider metadata that should be
    configured in the Identity Provider.
    """
    saml_settings = get_saml_settings()
    saml_settings_obj = OneLogin_Saml2_Settings(settings=saml_settings)
    metadata = saml_settings_obj.get_sp_metadata()
    errors = saml_settings_obj.validate_metadata(metadata)
    
    if len(errors) > 0:
        return {"errors": errors}, 500
    
    return Response(content=metadata, media_type="application/xml")


@router.get("/login")
async def login(request: Request):
    """
    Initiate SAML authentication flow.
    
    Generates a SAML AuthNRequest and redirects the user to the IdP's
    Single Sign-On URL.
    """
    req = prepare_request_data(request)
    saml_settings = get_saml_settings()
    auth = OneLogin_Saml2_Auth(req, saml_settings)
    
    # Generate SAML request and get redirect URL
    sso_url = auth.login()
    
    return RedirectResponse(url=sso_url)


@router.post("/acs")
async def assertion_consumer_service(request: Request):
    """
    Assertion Consumer Service endpoint.
    
    Processes the SAML Response from the IdP, validates it, extracts user
    attributes, and creates a session.
    """
    req = await prepare_post_request_data(request)
    saml_settings = get_saml_settings()
    auth = OneLogin_Saml2_Auth(req, saml_settings)
    
    # Process SAML response
    auth.process_response()
    errors = auth.get_errors()
    
    if len(errors) > 0:
        error_reason = auth.get_last_error_reason()
        return {
            "error": "Authentication failed",
            "details": errors,
            "reason": error_reason
        }, 401
    
    # Check if user is authenticated
    if not auth.is_authenticated():
        return {"error": "Not authenticated"}, 401
    
    # Extract user attributes
    attributes = auth.get_attributes()
    nameid = auth.get_nameid()
    session_index = auth.get_session_index()
    
    # Prepare user data
    user_data = {
        "nameid": nameid,
        "session_index": session_index,
        "attributes": attributes,
        "email": attributes.get("http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress", [nameid])[0] if attributes else nameid,
        "name": attributes.get("http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name", [""])[0] if attributes else "",
    }
    
    # Create JWT token
    access_token = create_access_token(data=user_data)
    
    # Redirect to frontend with token
    redirect_url = f"{settings.FRONTEND_URL}/auth/callback?token={access_token}"
    
    return RedirectResponse(url=redirect_url)


@router.get("/logout")
async def logout(request: Request):
    """
    Initiate SAML Single Logout.
    
    Generates a SAML LogoutRequest and redirects to the IdP's Single Logout URL.
    """
    req = prepare_request_data(request)
    saml_settings = get_saml_settings()
    auth = OneLogin_Saml2_Auth(req, saml_settings)
    
    # TODO: Extract session data from JWT/cookie
    # For now, just redirect to IdP logout
    slo_url = auth.logout()
    
    return RedirectResponse(url=slo_url or settings.FRONTEND_URL)
