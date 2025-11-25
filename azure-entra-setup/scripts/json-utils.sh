#!/bin/bash

################################################################################
# Helper Script: json-utils.sh
# Description: Utility functions for JSON operations in Azure setup scripts
# Usage: Source this file in other scripts: source json-utils.sh
################################################################################

# Get the directory where the script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/../config"
INFRA_JSON="$CONFIG_DIR/azure-infra.json"
BACKUP_DIR="$CONFIG_DIR/.bak"

# Ensure jq is installed
check_jq() {
    if ! command -v jq &> /dev/null; then
        echo "Warning: jq is not installed. JSON operations will be limited."
        echo "Install jq: brew install jq (macOS) or apt-get install jq (Linux)"
        return 1
    fi
    return 0
}

# Create backup of azure-infra.json
backup_infra_json() {
    if [ -f "$INFRA_JSON" ]; then
        # Create backup directory if it doesn't exist
        mkdir -p "$BACKUP_DIR"
        
        # Create timestamped backup
        local timestamp=$(date +"%Y%m%d_%H%M%S")
        local backup_file="$BACKUP_DIR/azure-infra.json.${timestamp}"
        
        cp "$INFRA_JSON" "$backup_file"
        echo "✓ Backup created: ${backup_file}"
        
        # Keep only last 10 backups
        ls -t "$BACKUP_DIR"/azure-infra.json.* 2>/dev/null | tail -n +11 | xargs rm -f 2>/dev/null || true
    fi
}

# Initialize azure-infra.json if it doesn't exist
init_infra_json() {
    if [ ! -f "$INFRA_JSON" ]; then
        cat > "$INFRA_JSON" <<EOF
{
  "metadata": {
    "version": "1.0.0",
    "lastUpdated": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
    "environment": "${ENVIRONMENT:-development}",
    "tenantId": "${AZURE_TENANT_ID:-}"
  },
  "enterpriseApplication": {
    "displayName": "",
    "applicationId": "",
    "objectId": "",
    "servicePrincipalId": "",
    "createdAt": "",
    "lastModified": ""
  },
  "samlConfiguration": {
    "entityId": "",
    "acsUrl": "",
    "logoutUrl": "",
    "signOnUrl": "",
    "configuredAt": ""
  },
  "claims": {
    "nameId": {
      "format": "",
      "sourceAttribute": ""
    },
    "additionalClaims": []
  },
  "certificates": {
    "signing": {
      "thumbprint": "",
      "expiryDate": "",
      "path": ""
    },
    "idp": {
      "thumbprint": "",
      "downloadedAt": "",
      "path": ""
    }
  },
  "deploymentHistory": []
}
EOF
        echo "✓ Initialized azure-infra.json"
    fi
}

# Update metadata in azure-infra.json
update_metadata() {
    if check_jq; then
        backup_infra_json
        
        local temp_file=$(mktemp)
        jq ".metadata.lastUpdated = \"$(date -u +"%Y-%m-%dT%H:%M:%SZ")\" | \
            .metadata.environment = \"${ENVIRONMENT:-development}\" | \
            .metadata.tenantId = \"${AZURE_TENANT_ID:-}\"" \
            "$INFRA_JSON" > "$temp_file"
        mv "$temp_file" "$INFRA_JSON"
    fi
}

# Update enterprise application info
update_enterprise_app() {
    local display_name="$1"
    local app_id="$2"
    local object_id="$3"
    local sp_id="$4"
    
    if check_jq; then
        backup_infra_json
        
        local temp_file=$(mktemp)
        local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        
        jq ".enterpriseApplication.displayName = \"$display_name\" | \
            .enterpriseApplication.applicationId = \"$app_id\" | \
            .enterpriseApplication.objectId = \"$object_id\" | \
            .enterpriseApplication.servicePrincipalId = \"$sp_id\" | \
            .enterpriseApplication.createdAt = \"$timestamp\" | \
            .enterpriseApplication.lastModified = \"$timestamp\" | \
            .metadata.lastUpdated = \"$timestamp\" | \
            .deploymentHistory += [{
                \"timestamp\": \"$timestamp\",
                \"action\": \"create_enterprise_app\",
                \"appId\": \"$app_id\",
                \"status\": \"success\"
            }]" \
            "$INFRA_JSON" > "$temp_file"
        mv "$temp_file" "$INFRA_JSON"
        
        echo "✓ Enterprise Application info saved to azure-infra.json"
    fi
}

# Update SAML configuration
update_saml_config() {
    local entity_id="$1"
    local acs_url="$2"
    local logout_url="$3"
    local signon_url="$4"
    
    if check_jq; then
        backup_infra_json
        
        local temp_file=$(mktemp)
        local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        
        jq ".samlConfiguration.entityId = \"$entity_id\" | \
            .samlConfiguration.acsUrl = \"$acs_url\" | \
            .samlConfiguration.logoutUrl = \"$logout_url\" | \
            .samlConfiguration.signOnUrl = \"$signon_url\" | \
            .samlConfiguration.configuredAt = \"$timestamp\" | \
            .metadata.lastUpdated = \"$timestamp\" | \
            .deploymentHistory += [{
                \"timestamp\": \"$timestamp\",
                \"action\": \"configure_saml\",
                \"entityId\": \"$entity_id\",
                \"status\": \"success\"
            }]" \
            "$INFRA_JSON" > "$temp_file"
        mv "$temp_file" "$INFRA_JSON"
        
        echo "✓ SAML configuration saved to azure-infra.json"
    fi
}

# Update claims configuration
update_claims_config() {
    local name_id_format="$1"
    local name_id_source="$2"
    
    if check_jq; then
        backup_infra_json
        
        local temp_file=$(mktemp)
        local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        
        jq ".claims.nameId.format = \"$name_id_format\" | \
            .claims.nameId.sourceAttribute = \"$name_id_source\" | \
            .metadata.lastUpdated = \"$timestamp\"" \
            "$INFRA_JSON" > "$temp_file"
        mv "$temp_file" "$INFRA_JSON"
        
        echo "✓ Claims configuration saved to azure-infra.json"
    fi
}

# Add additional claim
add_claim() {
    local claim_name="$1"
    local claim_source="$2"
    local claim_namespace="${3:-}"
    
    if check_jq; then
        backup_infra_json
        
        local temp_file=$(mktemp)
        local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        
        jq ".claims.additionalClaims += [{
                \"name\": \"$claim_name\",
                \"sourceAttribute\": \"$claim_source\",
                \"namespace\": \"$claim_namespace\"
            }] | \
            .metadata.lastUpdated = \"$timestamp\"" \
            "$INFRA_JSON" > "$temp_file"
        mv "$temp_file" "$INFRA_JSON"
    fi
}

# Update certificate info
update_certificate() {
    local cert_type="$1"  # "signing" or "idp"
    local thumbprint="$2"
    local path="$3"
    local expiry="${4:-}"
    
    if check_jq; then
        backup_infra_json
        
        local temp_file=$(mktemp)
        local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        
        if [ "$cert_type" = "signing" ]; then
            jq ".certificates.signing.thumbprint = \"$thumbprint\" | \
                .certificates.signing.path = \"$path\" | \
                .certificates.signing.expiryDate = \"$expiry\" | \
                .metadata.lastUpdated = \"$timestamp\"" \
                "$INFRA_JSON" > "$temp_file"
        else
            jq ".certificates.idp.thumbprint = \"$thumbprint\" | \
                .certificates.idp.path = \"$path\" | \
                .certificates.idp.downloadedAt = \"$timestamp\" | \
                .metadata.lastUpdated = \"$timestamp\"" \
                "$INFRA_JSON" > "$temp_file"
        fi
        
        mv "$temp_file" "$INFRA_JSON"
        echo "✓ Certificate info saved to azure-infra.json"
    fi
}

# Add deployment history entry
add_deployment_history() {
    local action="$1"
    local status="$2"
    local details="${3:-}"
    
    if check_jq; then
        local temp_file=$(mktemp)
        local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        
        jq ".deploymentHistory += [{
                \"timestamp\": \"$timestamp\",
                \"action\": \"$action\",
                \"status\": \"$status\",
                \"details\": \"$details\"
            }] | \
            .metadata.lastUpdated = \"$timestamp\"" \
            "$INFRA_JSON" > "$temp_file"
        mv "$temp_file" "$INFRA_JSON"
    fi
}

# Read value from azure-infra.json
read_infra_value() {
    local json_path="$1"
    
    if check_jq && [ -f "$INFRA_JSON" ]; then
        jq -r "$json_path" "$INFRA_JSON"
    else
        echo ""
    fi
}

# Display current infrastructure state
display_infra_state() {
    if check_jq && [ -f "$INFRA_JSON" ]; then
        echo ""
        echo "=== Current Azure Infrastructure State ==="
        echo ""
        jq '.' "$INFRA_JSON"
        echo ""
    fi
}

# Export functions
export -f check_jq
export -f backup_infra_json
export -f init_infra_json
export -f update_metadata
export -f update_enterprise_app
export -f update_saml_config
export -f update_claims_config
export -f add_claim
export -f update_certificate
export -f add_deployment_history
export -f read_infra_value
export -f display_infra_state
