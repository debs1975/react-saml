"""SAML configuration settings for python3-saml library."""
import os
from app.config import settings


def get_saml_settings() -> dict:
    """
    Generate SAML settings dictionary for python3-saml.
    
    Returns:
        dict: SAML configuration dictionary
    """
    # Read certificate files
    with open(settings.SP_CERT_FILE, "r") as f:
        sp_cert = f.read()
    
    with open(settings.SP_KEY_FILE, "r") as f:
        sp_key = f.read()
    
    saml_settings = {
        "strict": True,
        "debug": settings.DEBUG,
        "sp": {
            "entityId": settings.SP_ENTITY_ID,
            "assertionConsumerService": {
                "url": settings.SP_ACS_URL,
                "binding": "urn:oasis:names:tc:SAML:2.0:bindings:HTTP-POST"
            },
            "singleLogoutService": {
                "url": settings.SP_SLS_URL,
                "binding": "urn:oasis:names:tc:SAML:2.0:bindings:HTTP-Redirect"
            },
            "NameIDFormat": "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress",
            "x509cert": sp_cert,
            "privateKey": sp_key
        },
        "idp": {
            "entityId": settings.IDP_ENTITY_ID,
            "singleSignOnService": {
                "url": settings.IDP_SSO_URL,
                "binding": "urn:oasis:names:tc:SAML:2.0:bindings:HTTP-Redirect"
            },
            "singleLogoutService": {
                "url": settings.IDP_SLO_URL,
                "binding": "urn:oasis:names:tc:SAML:2.0:bindings:HTTP-Redirect"
            },
            "x509cert": settings.IDP_X509_CERT
        },
        "security": {
            "nameIdEncrypted": False,
            "authnRequestsSigned": False,
            "logoutRequestSigned": False,
            "logoutResponseSigned": False,
            "signMetadata": False,
            "wantMessagesSigned": False,
            "wantAssertionsSigned": True,
            "wantAssertionsEncrypted": False,
            "wantNameId": True,
            "wantNameIdEncrypted": False,
            "wantAttributeStatement": True,
            "requestedAuthnContext": True,
            "requestedAuthnContextComparison": "exact",
            "metadataValidUntil": None,
            "metadataCacheDuration": None,
        }
    }
    
    return saml_settings
