#!/bin/bash

################################################################################
# Script: 02-configure-saml.sh
# Description: Configures SAML SSO settings for the Azure Enterprise Application
# Sequence: Step 2 of 4 - SAML endpoint configuration
#
# Prerequisites:
#   - Step 1 completed (01-create-enterprise-app.sh)
#   - Azure CLI logged in with Microsoft Graph permissions
#   - Configuration file with AZURE_APPLICATION_ID set
#   - SP certificate uploaded to Azure Portal (or use Azure-generated cert)
#
# Usage:
#   ./02-configure-saml.sh
#
# What it does:
#   1. Loads configuration from config.env
#   2. Validates Azure login and permissions
#   3. Configures SAML endpoints (Entity ID, ACS URL, Logout URL)
#   4. Sets Sign-on URL for the application
#   5. Updates service principal with SAML settings
#   6. Provides next steps for manual Portal configuration
#
# Configuration Used:
#   - Entity ID: {SP_BASE_URL}/saml/metadata
#   - ACS URL: {SP_BASE_URL}/saml/acs
#   - Logout URL: {SP_BASE_URL}/saml/logout
#   - Sign-on URL: {SP_BASE_URL}/saml/login
#
# Manual Steps Required After:
#   1. Azure Portal > Enterprise Applications > Your App
#   2. Single sign-on > SAML
#   3. Upload signing certificate (from backend/certs/)
#   4. Download Federation Metadata XML
#   5. Save metadata to backend/saml/metadata/
#
# Next Steps:
#   After completing manual Portal steps, proceed to:
#   ./03-setup-claims.sh (for claims guidance)
#   ./04-update-backend-env.sh (to sync configuration)
#
# Troubleshooting:
#   - If APP_ID missing: Run 01-create-enterprise-app.sh first
#   - If permission denied: Request Microsoft Graph permissions
#   - If config invalid: Check config.env settings
################################################################################

set -e

# Get the directory where the script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/../config"
CONFIG_FILE="$CONFIG_DIR/config.env"

# Load JSON utilities
source "$SCRIPT_DIR/json-utils.sh"

echo "=== Azure Entra ID SAML Configuration Script ==="
echo ""

# Initialize infrastructure JSON
init_infra_json

# Load configuration
if [ -f "$CONFIG_FILE" ]; then
    echo "Loading configuration from: $CONFIG_FILE"
    source "$CONFIG_FILE"
    
    # Set URLs based on ENVIRONMENT
    if [ "$ENVIRONMENT" = "production" ]; then
        SP_BASE_URL="$SP_BASE_URL_PROD"
    else
        SP_BASE_URL="$SP_BASE_URL_DEV"
    fi
    
    # For Azure AD, Entity ID must use verified domain or api:// format
    # Use api://<appId> format which is Azure's standard for SAML apps
    if [ -n "$APP_CLIENT_ID" ]; then
        ENTITY_ID="api://${APP_CLIENT_ID}"
    else
        # Fallback if APP_CLIENT_ID not set yet
        ENTITY_ID="${SP_BASE_URL}/saml/metadata"
    fi
    
    # Reply URL and other endpoints can use localhost
    REPLY_URL="${SP_BASE_URL}/saml/acs"
    LOGOUT_URL="${SP_BASE_URL}/saml/logout"
    SIGN_ON_URL="${SP_BASE_URL}/saml/login"
    
    echo "✓ Configuration loaded"
    echo "  Environment: $ENVIRONMENT"
    echo "  Entity ID: $ENTITY_ID"
    echo "  Reply URL: $REPLY_URL"
else
    echo "Warning: Configuration file not found at $CONFIG_FILE"
    echo "Please run create-enterprise-app.sh first or create config.env"
fi

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo "Error: Azure CLI is not installed."
    exit 1
fi

# Check if logged in
if ! az account show &> /dev/null; then
    echo "Not logged in to Azure CLI. Logging in..."
    az login
fi

# Get Application ID from config or prompt
if [ -z "$APP_CLIENT_ID" ] || [ "$APP_CLIENT_ID" = "" ]; then
    read -p "Enter Application (Client) ID: " APP_ID
else
    APP_ID="$APP_CLIENT_ID"
    echo "Using Application ID from config: $APP_ID"
fi

if [ -z "$APP_ID" ]; then
    echo "Error: Application ID is required"
    exit 1
fi

echo ""

# Use values from config or prompt
if [ -z "$ENTITY_ID" ]; then
    read -p "Enter SP Entity ID [http://localhost:8000/saml/metadata]: " ENTITY_ID
    ENTITY_ID=${ENTITY_ID:-"http://localhost:8000/saml/metadata"}
fi

if [ -z "$REPLY_URL" ]; then
    read -p "Enter Reply URL [http://localhost:8000/saml/acs]: " REPLY_URL
    REPLY_URL=${REPLY_URL:-"http://localhost:8000/saml/acs"}
fi

if [ -z "$LOGOUT_URL" ]; then
    read -p "Enter Logout URL [http://localhost:8000/saml/logout]: " LOGOUT_URL
    LOGOUT_URL=${LOGOUT_URL:-"http://localhost:8000/saml/logout"}
fi

echo ""
echo "Configuration Summary:"
echo "  Entity ID: $ENTITY_ID"
echo "  Reply URL: $REPLY_URL"
echo "  Logout URL: $LOGOUT_URL"
echo ""

# Update identifier URIs
az ad app update --id "$APP_ID" \
    --identifier-uris "$ENTITY_ID" \
    --web-redirect-uris "$REPLY_URL"

echo "✓ Updated Entity ID and Reply URL"

# Save SAML configuration to azure-infra.json
update_saml_config "$ENTITY_ID" "$REPLY_URL" "$LOGOUT_URL" "$SIGN_ON_URL"

echo ""
echo "=== Manual Configuration Required ==="
echo ""
echo "Please complete the following in Azure Portal:"
echo ""
echo "1. Go to: https://portal.azure.com"
echo "2. Navigate to: Azure Entra ID > Enterprise applications > $APP_ID"
echo "3. Click: Single sign-on > SAML"
echo "4. Configure Attributes & Claims:"
echo "   - Name ID: user.mail (Email format)"
echo "   - Email: user.mail"
echo "   - Name: user.displayname"
echo "   - Given Name: user.givenname"
echo "   - Surname: user.surname"
echo ""
echo "5. Download the Certificate (Base64)"
echo "6. Copy Login URL, Azure AD Identifier, and Logout URL"
echo "7. Update your backend .env file with these values"
echo ""
