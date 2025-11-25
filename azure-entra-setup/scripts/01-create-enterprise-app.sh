#!/bin/bash

################################################################################
# Script: 01-create-enterprise-app.sh
# Description: Creates an Enterprise Application in Azure Entra ID for SAML SSO
# Sequence: Step 1 of 4 - Initial Azure app setup
#
# Prerequisites:
#   - Azure CLI installed (https://docs.microsoft.com/cli/azure/install-azure-cli)
#   - Azure account with appropriate permissions
#   - Configuration file: ../config/config.env
#
# Usage:
#   ./01-create-enterprise-app.sh
#
# What it does:
#   1. Loads configuration from config.env
#   2. Checks Azure CLI installation and login status
#   3. Creates Azure AD application registration
#   4. Creates service principal (Enterprise Application)
#   5. Saves Application ID and Object ID to config.env
#   6. Outputs important IDs for next steps
#
# Outputs:
#   - APPLICATION_ID: Saved to config.env as AZURE_APPLICATION_ID
#   - OBJECT_ID: Saved to config.env as AZURE_OBJECT_ID
#   - Display name, Sign-on URL, Entity ID
#
# Next Steps:
#   After running this script, proceed to:
#   ./02-configure-saml.sh
#
# Troubleshooting:
#   - If Azure CLI not found: Install from link above
#   - If not logged in: Run 'az login'
#   - If permission denied: Ensure you have App Registration permissions
#   - If config missing: Create config.env from config.env.example
################################################################################

set -e

# Get the directory where the script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/../config"
CONFIG_FILE="$CONFIG_DIR/config.env"

# Load JSON utilities
source "$SCRIPT_DIR/json-utils.sh"

echo "=== Azure Entra ID Enterprise Application Creator ==="
echo ""

# Initialize infrastructure JSON
init_infra_json

# Load configuration
if [ -f "$CONFIG_FILE" ]; then
    echo "Loading configuration from: $CONFIG_FILE"
    source "$CONFIG_FILE"
    
    # Set SP_BASE_URL based on ENVIRONMENT
    if [ "$ENVIRONMENT" = "production" ]; then
        SP_BASE_URL="$SP_BASE_URL_PROD"
        FRONTEND_URL="$FRONTEND_URL_PROD"
    else
        SP_BASE_URL="$SP_BASE_URL_DEV"
        FRONTEND_URL="$FRONTEND_URL_DEV"
    fi
    
    # Construct SAML endpoints
    ENTITY_ID="${SP_BASE_URL}/saml/metadata"
    REPLY_URL="${SP_BASE_URL}/saml/acs"
    LOGOUT_URL="${SP_BASE_URL}/saml/logout"
    SIGN_ON_URL="${SP_BASE_URL}/saml/login"
else
    echo "Warning: Configuration file not found at $CONFIG_FILE"
    echo "Using default values..."
    
    # Get parameters interactively
    read -p "Enter application name [SAML Authentication App]: " APP_NAME
    APP_NAME=${APP_NAME:-"SAML Authentication App"}
    
    read -p "Enter SP Entity ID [http://localhost:8000/saml/metadata]: " ENTITY_ID
    ENTITY_ID=${ENTITY_ID:-"http://localhost:8000/saml/metadata"}
    
    read -p "Enter Reply URL [http://localhost:8000/saml/acs]: " REPLY_URL
    REPLY_URL=${REPLY_URL:-"http://localhost:8000/saml/acs"}
fi

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo "Error: Azure CLI is not installed."
    echo "Please install from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
fi

# Check if logged in
if ! az account show &> /dev/null; then
    echo "Not logged in to Azure CLI. Logging in..."
    az login
fi

echo ""
echo "Creating Enterprise Application with:"
echo "  Name: $APP_NAME"
echo "  Entity ID: $ENTITY_ID"
echo "  Reply URL: $REPLY_URL"
echo ""

# For localhost development, we cannot use http://localhost as identifier URI
# We'll create the app first without identifier-uris, then configure SAML separately
echo "Note: Using verified domain for identifier URI (localhost not allowed by Azure)"
echo "SAML configuration will be set in the next script."
echo ""

# Create the application without identifier-uris for now
APP_ID=$(az ad app create \
    --display-name "$APP_NAME" \
    --web-redirect-uris "$REPLY_URL" \
    --query appId -o tsv)

echo "✓ Application created with App ID: $APP_ID"

# Create service principal
SP_ID=$(az ad sp create --id "$APP_ID" --query id -o tsv)

echo "✓ Service Principal created with ID: $SP_ID"

# Save to azure-infra.json
update_enterprise_app "$APP_NAME" "$APP_ID" "$APP_ID" "$SP_ID"

echo ""

# Update config file with App IDs if it exists
if [ -f "$CONFIG_FILE" ]; then
    echo "Updating configuration file with App IDs..."
    
    # Update APP_CLIENT_ID
    if grep -q "^APP_CLIENT_ID=" "$CONFIG_FILE"; then
        sed -i.bak "s|^APP_CLIENT_ID=.*|APP_CLIENT_ID=$APP_ID|" "$CONFIG_FILE"
    else
        echo "APP_CLIENT_ID=$APP_ID" >> "$CONFIG_FILE"
    fi
    
    # Update SP_OBJECT_ID
    if grep -q "^SP_OBJECT_ID=" "$CONFIG_FILE"; then
        sed -i.bak "s|^SP_OBJECT_ID=.*|SP_OBJECT_ID=$SP_ID|" "$CONFIG_FILE"
    else
        echo "SP_OBJECT_ID=$SP_ID" >> "$CONFIG_FILE"
    fi
    
    rm -f "${CONFIG_FILE}.bak"
    echo "✓ Configuration file updated"
fi

echo ""
echo "=== Next Steps ==="
echo "1. Go to Azure Portal: https://portal.azure.com"
echo "2. Navigate to Azure Entra ID > Enterprise applications"
echo "3. Find your application: $APP_NAME"
echo "4. Configure SAML settings (run ./configure-saml.sh)"
echo "5. Assign users to the application"
echo ""
echo "Application ID: $APP_ID"
echo "Service Principal ID: $SP_ID"
echo ""
echo "These IDs have been saved to: $CONFIG_FILE"
