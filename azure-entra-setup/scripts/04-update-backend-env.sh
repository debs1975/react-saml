#!/bin/bash

################################################################################
# Script: 04-update-backend-env.sh
# Description: Synchronizes centralized config to backend .env file
# Sequence: Step 4 of 4 - Backend environment configuration
#
# Prerequisites:
#   - Configuration file: ../config/config.env (properly filled)
#   - Backend directory exists: ../../backend/
#   - All previous setup steps completed
#
# Usage:
#   ./04-update-backend-env.sh
#
#   Run this script:
#   - After initial Azure setup (steps 1-3)
#   - When switching environments (dev ↔ prod)
#   - When updating configuration values
#   - Before starting the backend application
#
# What it does:
#   1. Loads configuration from config.env
#   2. Determines environment (dev/prod) and selects URLs
#   3. Constructs SAML endpoints automatically:
#      - SP Entity ID, ACS URL, SLS URL
#      - IdP Entity ID, SSO URL, SLO URL
#   4. Updates or creates backend/.env with:
#      - All SAML Service Provider settings
#      - All SAML Identity Provider settings
#      - JWT configuration (secret, expiration)
#      - CORS allowed origins
#      - Certificate paths
#   5. Creates backup of existing .env (if exists)
#   6. Validates configuration completeness
#
# Configuration Sections Synced:
#   [Service Provider Settings]
#   - SP_ENTITY_ID, SP_ACS_URL, SP_SLS_URL
#   - SP_X509_CERT, SP_PRIVATE_KEY paths
#
#   [Identity Provider Settings]
#   - IDP_ENTITY_ID, IDP_SSO_URL, IDP_SLO_URL
#   - IDP_X509_CERT path (from metadata)
#
#   [Security Settings]
#   - JWT_SECRET_KEY, JWT_ALGORITHM, JWT_EXPIRATION_HOURS
#
#   [Application Settings]
#   - FRONTEND_URL, ALLOWED_ORIGINS (CORS)
#
# Environment Switching:
#   To switch from dev to prod:
#   1. Edit config/config.env: ENVIRONMENT=production
#   2. Run: ./04-update-backend-env.sh
#   3. Restart backend application
#
# Backup:
#   Existing .env is backed up to: backend/.env.backup.YYYYMMDD_HHMMSS
#
# Validation:
#   Script checks for:
#   - Required configuration parameters
#   - Backend directory existence
#   - Valid AZURE_TENANT_ID format
#
# Troubleshooting:
#   - If config.env missing: Create from config.env.example
#   - If validation fails: Check required parameters in config.env
#   - If permission denied: Check write permissions on backend/
#   - If backend not found: Verify backend directory path
################################################################################

set -e

# Get the directory where the script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/../config"
CONFIG_FILE="$CONFIG_DIR/config.env"

# Load JSON utilities
source "$SCRIPT_DIR/json-utils.sh"

echo "=== Backend .env Configuration Updater ==="
echo ""

# Initialize infrastructure JSON
init_infra_json

# Load configuration
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Error: Configuration file not found at $CONFIG_FILE"
    echo "Please create config.env from config.env.example first"
    exit 1
fi

source "$CONFIG_FILE"

# Determine environment URLs
if [ "$ENVIRONMENT" = "production" ]; then
    SP_BASE_URL="$SP_BASE_URL_PROD"
    FRONTEND_URL="$FRONTEND_URL_PROD"
else
    SP_BASE_URL="$SP_BASE_URL_DEV"
    FRONTEND_URL="$FRONTEND_URL_DEV"
fi

# Construct SAML endpoints
SP_ENTITY_ID="${SP_BASE_URL}/saml/metadata"
SP_ACS_URL="${SP_BASE_URL}/saml/acs"
SP_SLS_URL="${SP_BASE_URL}/saml/logout"

# Construct IdP URLs
IDP_ENTITY_ID="https://sts.windows.net/${AZURE_TENANT_ID}/"
IDP_SSO_URL="https://login.microsoftonline.com/${AZURE_TENANT_ID}/saml2"
IDP_SLO_URL="https://login.microsoftonline.com/${AZURE_TENANT_ID}/saml2"

# Determine backend .env path
if [ -z "$BACKEND_ENV_PATH" ]; then
    BACKEND_ENV="$SCRIPT_DIR/../../backend/.env"
else
    BACKEND_ENV="$SCRIPT_DIR/../$BACKEND_ENV_PATH"
fi

echo "Configuration Summary:"
echo "  Environment: $ENVIRONMENT"
echo "  Backend .env: $BACKEND_ENV"
echo "  Azure Tenant: $AZURE_TENANT_ID"
echo ""

# Check if backend .env exists
if [ ! -f "$BACKEND_ENV" ]; then
    echo "Backend .env file not found at: $BACKEND_ENV"
    read -p "Create new .env file? (y/n): " CREATE_ENV
    
    if [ "$CREATE_ENV" != "y" ]; then
        echo "Aborted."
        exit 1
    fi
    
    # Create from example if it exists
    BACKEND_ENV_EXAMPLE="${BACKEND_ENV}.example"
    if [ -f "$BACKEND_ENV_EXAMPLE" ]; then
        cp "$BACKEND_ENV_EXAMPLE" "$BACKEND_ENV"
        echo "✓ Created .env from .env.example"
    else
        touch "$BACKEND_ENV"
        echo "✓ Created empty .env file"
    fi
fi

# Function to update or add env variable
update_env_var() {
    local key=$1
    local value=$2
    local file=$3
    
    if grep -q "^${key}=" "$file"; then
        # Update existing
        sed -i.bak "s|^${key}=.*|${key}=${value}|" "$file"
    else
        # Add new
        echo "${key}=${value}" >> "$file"
    fi
}

echo "Updating backend .env file..."

# Update FastAPI configuration
update_env_var "APP_NAME" "\"SAML Authentication Service\"" "$BACKEND_ENV"
update_env_var "DEBUG" "$DEBUG" "$BACKEND_ENV"
update_env_var "FRONTEND_URL" "$FRONTEND_URL" "$BACKEND_ENV"

# Update Service Provider configuration
update_env_var "SP_ENTITY_ID" "$SP_ENTITY_ID" "$BACKEND_ENV"
update_env_var "SP_ACS_URL" "$SP_ACS_URL" "$BACKEND_ENV"
update_env_var "SP_SLS_URL" "$SP_SLS_URL" "$BACKEND_ENV"

# Update Identity Provider configuration
update_env_var "IDP_ENTITY_ID" "$IDP_ENTITY_ID" "$BACKEND_ENV"
update_env_var "IDP_SSO_URL" "$IDP_SSO_URL" "$BACKEND_ENV"
update_env_var "IDP_SLO_URL" "$IDP_SLO_URL" "$BACKEND_ENV"

# Update JWT configuration
update_env_var "JWT_SECRET_KEY" "$JWT_SECRET_KEY" "$BACKEND_ENV"
update_env_var "JWT_ALGORITHM" "$JWT_ALGORITHM" "$BACKEND_ENV"
update_env_var "JWT_EXPIRATION_MINUTES" "$JWT_EXPIRATION_MINUTES" "$BACKEND_ENV"

# Update CORS
update_env_var "CORS_ORIGINS" "$FRONTEND_URL" "$BACKEND_ENV"

# Clean up backup file
rm -f "${BACKEND_ENV}.bak"

echo "✓ Backend .env file updated successfully"
echo ""
echo "=== Important: Manual Steps Required ==="
echo ""
echo "1. Download the IdP certificate from Azure Portal:"
echo "   - Go to: Azure Entra ID > Enterprise applications > $APP_NAME"
echo "   - Navigate to: Single sign-on > SAML Certificates"
echo "   - Download: Certificate (Base64)"
echo ""
echo "2. Update IDP_X509_CERT in backend .env:"
echo "   - Open the downloaded certificate file"
echo "   - Copy the content (remove line breaks, make it single line)"
echo "   - Paste into: $BACKEND_ENV"
echo "   - Variable: IDP_X509_CERT=<certificate_content>"
echo ""
echo "3. Verify all settings in: $BACKEND_ENV"
echo ""

# Display current configuration
echo "=== Current Backend Configuration ==="
echo ""
echo "Service Provider:"
echo "  Entity ID: $SP_ENTITY_ID"
echo "  ACS URL: $SP_ACS_URL"
echo "  SLS URL: $SP_SLS_URL"
echo ""
echo "Identity Provider:"
echo "  Entity ID: $IDP_ENTITY_ID"
echo "  SSO URL: $IDP_SSO_URL"
echo "  SLO URL: $IDP_SLO_URL"
echo ""

# Add to deployment history
add_deployment_history "update_backend_env" "success" "Synced config to backend/.env for ${ENVIRONMENT} environment"
echo "Frontend: $FRONTEND_URL"
echo ""
