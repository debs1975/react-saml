"""Application configuration management."""
import os
from typing import List
from dotenv import load_dotenv

load_dotenv()


class Settings:
    """Application settings."""
    
    # FastAPI
    APP_NAME: str = os.getenv("APP_NAME", "SAML Authentication Service")
    DEBUG: bool = os.getenv("DEBUG", "True").lower() == "true"
    FRONTEND_URL: str = os.getenv("FRONTEND_URL", "http://localhost:5173")
    
    # SAML Service Provider
    SP_ENTITY_ID: str = os.getenv("SP_ENTITY_ID", "http://localhost:8000/saml/metadata")
    SP_ACS_URL: str = os.getenv("SP_ACS_URL", "http://localhost:8000/saml/acs")
    SP_SLS_URL: str = os.getenv("SP_SLS_URL", "http://localhost:8000/saml/logout")
    
    # SAML Identity Provider
    IDP_ENTITY_ID: str = os.getenv("IDP_ENTITY_ID", "")
    IDP_SSO_URL: str = os.getenv("IDP_SSO_URL", "")
    IDP_SLO_URL: str = os.getenv("IDP_SLO_URL", "")
    IDP_X509_CERT: str = os.getenv("IDP_X509_CERT", "")
    
    # Session Management
    JWT_SECRET_KEY: str = os.getenv("JWT_SECRET_KEY", "your-secret-key")
    JWT_ALGORITHM: str = os.getenv("JWT_ALGORITHM", "HS256")
    JWT_EXPIRATION_MINUTES: int = int(os.getenv("JWT_EXPIRATION_MINUTES", "60"))
    
    # CORS
    CORS_ORIGINS: List[str] = os.getenv("CORS_ORIGINS", "http://localhost:5173").split(",")
    
    # Certificates
    CERT_DIR: str = os.path.join(os.path.dirname(os.path.dirname(__file__)), "certs")
    SP_CERT_FILE: str = os.path.join(CERT_DIR, "sp.crt")
    SP_KEY_FILE: str = os.path.join(CERT_DIR, "sp.key")


settings = Settings()
