#!/bin/bash

# Get the directory where the script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load JSON utilities
source "$SCRIPT_DIR/json-utils.sh"

################################################################################
# Script: 03-setup-claims.sh
# Description: Provides guidance for configuring SAML claims in Azure Portal
# Sequence: Step 3 of 4 - Claims and attributes configuration
#
# Prerequisites:
#   - Step 1 & 2 completed
#   - Azure Portal access
#   - Enterprise Application created and SAML enabled
#
# Usage:
#   ./03-setup-claims.sh
#
# What it does:
#   - Displays step-by-step instructions for Portal configuration
#   - Lists required SAML claims and their mappings
#   - Shows optional claims for enhanced functionality
#   - Provides Azure Portal navigation path
#
# NOTE: This is a guidance script only. Claims must be configured manually
#       through the Azure Portal as the Azure CLI does not support
#       automated claims configuration.
#
# Required Claims Configuration:
#   1. Name ID (Unique Identifier):
#      - Format: Email address
#      - Source: user.mail
#
#   2. Standard Claims:
#      - emailaddress → user.mail
#      - name → user.displayname
#      - givenname → user.givenname
#      - surname → user.surname
#
# Optional Claims:
#   - objectidentifier → user.objectid (Microsoft Object ID)
#
# Portal Path:
#   Azure Portal > Azure Entra ID > Enterprise applications >
#   [Your App] > Single sign-on > Attributes & Claims > Edit
#
# Next Steps:
#   After configuring claims in Portal, proceed to:
#   ./04-update-backend-env.sh
#
# Reference:
#   See azure-entra-setup/docs/setup-guide.md for detailed screenshots
#   and step-by-step Portal configuration instructions
################################################################################

# Script to set up SAML claims and attributes
# This provides guidance as claims must be configured via Azure Portal

echo "=== SAML Claims Setup Guide ==="
echo ""
echo "Claims must be configured through the Azure Portal."
echo "Follow these steps:"
echo ""
echo "1. Sign in to Azure Portal: https://portal.azure.com"
echo "2. Navigate to: Azure Entra ID > Enterprise applications"
echo "3. Select your SAML application"
echo "4. Go to: Single sign-on"
echo "5. Click: Edit on 'Attributes & Claims'"
echo ""
echo "=== Required Claims ==="
echo ""
echo "Unique User Identifier (Name ID):"
echo "  Format: Email address"
echo "  Source attribute: user.mail"
echo ""
echo "Additional claims (namespace: http://schemas.xmlsoap.org/ws/2005/05/identity/claims):"
echo ""
echo "1. emailaddress"
echo "   Source: user.mail"
echo ""
echo "2. name"
echo "   Source: user.displayname"
echo ""
echo "3. givenname"
echo "   Source: user.givenname"
echo ""
echo "4. surname"
echo "   Source: user.surname"
echo ""
echo "=== Optional Claims ==="
echo ""
echo "Microsoft Object Identifier:"
echo "  Namespace: http://schemas.microsoft.com/identity/claims"
echo "  Name: objectidentifier"
echo "  Source: user.objectid"
echo ""
echo "For detailed instructions, see: azure-entra-setup/docs/setup-guide.md"
echo ""
