# Azure Infrastructure Tracking

## Overview

All Azure resource creation and configuration changes are automatically tracked in `config/azure-infra.json`. This provides a complete audit trail of your Azure Entra ID SAML setup.

## File Structure

### azure-infra.json

```json
{
  "metadata": {
    "version": "1.0.0",
    "lastUpdated": "2025-11-25T10:30:00Z",
    "environment": "development",
    "tenantId": "your-tenant-id"
  },
  "enterpriseApplication": {
    "displayName": "SAML Authentication App",
    "applicationId": "app-id-guid",
    "objectId": "object-id-guid",
    "servicePrincipalId": "sp-id-guid",
    "createdAt": "2025-11-25T10:00:00Z",
    "lastModified": "2025-11-25T10:30:00Z"
  },
  "samlConfiguration": {
    "entityId": "http://localhost:8000/saml/metadata",
    "acsUrl": "http://localhost:8000/saml/acs",
    "logoutUrl": "http://localhost:8000/saml/logout",
    "signOnUrl": "http://localhost:8000/saml/login",
    "configuredAt": "2025-11-25T10:15:00Z"
  },
  "claims": {
    "nameId": {
      "format": "emailAddress",
      "sourceAttribute": "user.mail"
    },
    "additionalClaims": [
      {
        "name": "emailaddress",
        "sourceAttribute": "user.mail",
        "namespace": "http://schemas.xmlsoap.org/ws/2005/05/identity/claims"
      }
    ]
  },
  "certificates": {
    "signing": {
      "thumbprint": "cert-thumbprint",
      "expiryDate": "2026-11-25",
      "path": "backend/certs/sp.crt"
    },
    "idp": {
      "thumbprint": "idp-cert-thumbprint",
      "downloadedAt": "2025-11-25T10:20:00Z",
      "path": "azure-entra-setup/certificates/azure-cert.cer"
    }
  },
  "deploymentHistory": [
    {
      "timestamp": "2025-11-25T10:00:00Z",
      "action": "create_enterprise_app",
      "appId": "app-id-guid",
      "status": "success"
    },
    {
      "timestamp": "2025-11-25T10:15:00Z",
      "action": "configure_saml",
      "entityId": "http://localhost:8000/saml/metadata",
      "status": "success"
    },
    {
      "timestamp": "2025-11-25T10:30:00Z",
      "action": "update_backend_env",
      "status": "success",
      "details": "Synced config to backend/.env for development environment"
    }
  ]
}
```

## Automatic Backup System

### Backup Directory: `config/.bak/`

Every time `azure-infra.json` is modified, an automatic backup is created with a timestamp:

```
config/.bak/
├── azure-infra.json.20251125_100000
├── azure-infra.json.20251125_101500
├── azure-infra.json.20251125_103000
└── ...
```

**Backup Retention:**
- Last 10 backups are kept automatically
- Older backups are automatically deleted
- Timestamp format: `YYYYMMDD_HHMMSS`

**Manual Backup Restoration:**
```bash
# List available backups
ls -lt config/.bak/

# Restore from backup
cp config/.bak/azure-infra.json.20251125_100000 config/azure-infra.json
```

## Script Integration

### 01-create-enterprise-app.sh

**Records:**
- Enterprise Application display name
- Application ID (Client ID)
- Object ID
- Service Principal ID
- Creation timestamp

**JSON Section Updated:** `enterpriseApplication`

**Deployment History Entry:**
```json
{
  "action": "create_enterprise_app",
  "appId": "app-id-guid",
  "status": "success"
}
```

### 02-configure-saml.sh

**Records:**
- Entity ID (SP)
- ACS URL
- Logout URL
- Sign-on URL
- Configuration timestamp

**JSON Section Updated:** `samlConfiguration`

**Deployment History Entry:**
```json
{
  "action": "configure_saml",
  "entityId": "http://localhost:8000/saml/metadata",
  "status": "success"
}
```

### 03-setup-claims.sh

**Records:**
- Name ID format and source
- Additional claims (if automated in future)

**JSON Section Updated:** `claims`

**Note:** Currently provides guidance; manual Portal configuration required

### 04-update-backend-env.sh

**Records:**
- Environment sync timestamp
- Target environment (dev/prod)
- Sync status

**Deployment History Entry:**
```json
{
  "action": "update_backend_env",
  "status": "success",
  "details": "Synced config to backend/.env for development environment"
}
```

## JSON Utilities (json-utils.sh)

### Helper Functions

#### Initialization
```bash
init_infra_json              # Create azure-infra.json if doesn't exist
check_jq                     # Verify jq is installed
```

#### Backup Operations
```bash
backup_infra_json            # Create timestamped backup
```

#### Update Operations
```bash
update_metadata                                    # Update metadata section
update_enterprise_app <name> <appId> <objId> <spId>  # Save app info
update_saml_config <entityId> <acs> <logout> <signon> # Save SAML config
update_claims_config <format> <source>             # Save claims config
add_claim <name> <source> <namespace>              # Add individual claim
update_certificate <type> <thumbprint> <path> <expiry> # Save cert info
```

#### Read Operations
```bash
read_infra_value ".path.to.value"  # Read any JSON value
display_infra_state                # Display entire JSON
```

#### History Tracking
```bash
add_deployment_history <action> <status> <details>  # Add history entry
```

## Prerequisites

### jq Installation

The scripts use `jq` for JSON manipulation.

**macOS:**
```bash
brew install jq
```

**Ubuntu/Debian:**
```bash
sudo apt-get install jq
```

**CentOS/RHEL:**
```bash
sudo yum install jq
```

**Windows (WSL):**
```bash
sudo apt-get install jq
```

**Verify Installation:**
```bash
jq --version
```

## Usage Examples

### View Current Infrastructure State

```bash
cd azure-entra-setup/scripts
source json-utils.sh
display_infra_state
```

### Read Specific Value

```bash
source json-utils.sh
read_infra_value ".enterpriseApplication.applicationId"
read_infra_value ".samlConfiguration.entityId"
read_infra_value ".metadata.environment"
```

### Manual Update

```bash
source json-utils.sh

# Update enterprise app info
update_enterprise_app "My SAML App" "app-id" "obj-id" "sp-id"

# Update SAML config
update_saml_config \
  "http://localhost:8000/saml/metadata" \
  "http://localhost:8000/saml/acs" \
  "http://localhost:8000/saml/logout" \
  "http://localhost:8000/saml/login"

# Add deployment history
add_deployment_history "manual_update" "success" "Updated configuration manually"
```

### View Deployment History

```bash
cd azure-entra-setup
jq '.deploymentHistory' config/azure-infra.json
```

### Export to Different Format

```bash
# Pretty print
jq '.' config/azure-infra.json

# Export specific section
jq '.samlConfiguration' config/azure-infra.json

# Export as CSV (deployment history)
jq -r '.deploymentHistory[] | [.timestamp, .action, .status] | @csv' config/azure-infra.json
```

## Troubleshooting

### jq Not Found

If scripts show warnings about jq not being installed:

1. Install jq using instructions above
2. Re-run the script
3. JSON operations will now work

**Fallback:** Without jq, scripts will still function but won't update `azure-infra.json`

### Backup Directory Not Created

The `.bak` directory is created automatically. If it doesn't exist:

```bash
mkdir -p config/.bak
```

### Corrupted JSON

If `azure-infra.json` becomes corrupted:

1. Restore from backup:
   ```bash
   cp config/.bak/azure-infra.json.20251125_100000 config/azure-infra.json
   ```

2. Or delete and re-initialize:
   ```bash
   rm config/azure-infra.json
   cd scripts
   ./01-create-enterprise-app.sh  # Will reinitialize
   ```

### Permission Issues

If you can't write to config directory:

```bash
chmod u+w config/
chmod u+w config/azure-infra.json
```

## Best Practices

### 1. Regular Backups
- Backups are automatic, but consider additional external backups
- Export `azure-infra.json` to secure storage before major changes

### 2. Version Control
- `azure-infra.json` can be committed (contains only IDs, not secrets)
- `.bak/` directory is gitignored
- Review changes before committing

### 3. Disaster Recovery
- Keep backups of successful configurations
- Document manual Portal changes in deployment history:
  ```bash
  source scripts/json-utils.sh
  add_deployment_history "manual_portal_change" "success" "Updated claims in Portal"
  ```

### 4. Multi-Environment
- Separate `azure-infra.json` per environment
- Use `ENVIRONMENT` variable to track which environment
- Consider naming: `azure-infra.dev.json`, `azure-infra.prod.json`

### 5. Audit Trail
- Review deployment history regularly
- Use for compliance and troubleshooting
- Track who made changes (add to details field)

## Integration with CI/CD

### Read in Pipeline

```yaml
# GitHub Actions example
- name: Read Azure App ID
  run: |
    APP_ID=$(jq -r '.enterpriseApplication.applicationId' azure-entra-setup/config/azure-infra.json)
    echo "APP_ID=$APP_ID" >> $GITHUB_ENV
```

### Update from Pipeline

```bash
# In CI/CD script
source azure-entra-setup/scripts/json-utils.sh
add_deployment_history "ci_cd_deployment" "success" "Deployed by GitHub Actions run #${{ github.run_number }}"
```

## Security Considerations

### What's Stored
- ✅ Resource IDs (public information)
- ✅ URLs and endpoints (public information)
- ✅ Timestamps and metadata
- ❌ Secrets or private keys (not stored)
- ❌ Passwords or tokens (not stored)

### Safe to Commit
- `azure-infra.json` - Yes (no secrets)
- `config/.bak/` - No (gitignored)
- `config.env` - No (contains secrets, gitignored)

## Schema Reference

| Path | Type | Description | Updated By |
|------|------|-------------|------------|
| `.metadata.version` | string | Schema version | init |
| `.metadata.lastUpdated` | ISO 8601 | Last modification time | all |
| `.metadata.environment` | string | dev/production | config |
| `.metadata.tenantId` | string | Azure Tenant ID | config |
| `.enterpriseApplication.*` | object | App registration details | script 01 |
| `.samlConfiguration.*` | object | SAML endpoints | script 02 |
| `.claims.*` | object | Claims configuration | script 03 |
| `.certificates.*` | object | Certificate metadata | manual |
| `.deploymentHistory[]` | array | Audit trail | all scripts |

## Support

For issues or questions about infrastructure tracking:

1. Check jq installation: `jq --version`
2. Verify file permissions: `ls -la config/`
3. Review latest backup: `ls -lt config/.bak/ | head -5`
4. Check script logs for errors
5. Review `json-utils.sh` for available functions
