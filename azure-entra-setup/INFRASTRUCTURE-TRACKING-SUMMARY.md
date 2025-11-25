# Infrastructure Tracking Implementation - Summary

## Overview

All Azure Entra ID resources and configurations are now automatically tracked in `config/azure-infra.json` with automatic backup functionality in `config/.bak/`.

## What Was Added

### 1. Infrastructure Tracking File

**File:** `config/azure-infra.json`

Automatically tracks:
- ✅ Enterprise Application metadata (App ID, Object ID, Service Principal ID)
- ✅ SAML configuration (Entity ID, ACS URL, Logout URL, Sign-on URL)
- ✅ Claims configuration (Name ID format, additional claims)
- ✅ Certificate information (thumbprints, paths, expiry dates)
- ✅ Complete deployment history with timestamps

### 2. JSON Utility Script

**File:** `scripts/json-utils.sh`

Provides helper functions:
- `init_infra_json` - Initialize tracking file
- `backup_infra_json` - Create timestamped backup
- `update_enterprise_app` - Save app details
- `update_saml_config` - Save SAML endpoints
- `update_claims_config` - Save claims configuration
- `add_claim` - Add individual claim
- `update_certificate` - Save certificate metadata
- `add_deployment_history` - Track deployments
- `read_infra_value` - Read JSON values
- `display_infra_state` - Display full state

### 3. Automatic Backup System

**Directory:** `config/.bak/`

Features:
- ✅ Automatic backup before every JSON modification
- ✅ Timestamped backup files (format: `azure-infra.json.YYYYMMDD_HHMMSS`)
- ✅ Retention policy: keeps last 10 backups
- ✅ Automatic cleanup of older backups
- ✅ Gitignored for security

### 4. Script Updates

All four scripts updated to integrate with infrastructure tracking:

#### 01-create-enterprise-app.sh
**Tracks:**
- Application display name
- Application ID (Client ID)
- Object ID
- Service Principal ID
- Creation timestamp

**Deployment History Entry:**
```json
{
  "timestamp": "2025-11-25T10:00:00Z",
  "action": "create_enterprise_app",
  "appId": "app-id-guid",
  "status": "success"
}
```

#### 02-configure-saml.sh
**Tracks:**
- Entity ID
- ACS URL
- Logout URL
- Sign-on URL
- Configuration timestamp

**Deployment History Entry:**
```json
{
  "timestamp": "2025-11-25T10:15:00Z",
  "action": "configure_saml",
  "entityId": "http://localhost:8000/saml/metadata",
  "status": "success"
}
```

#### 03-setup-claims.sh
**Tracks:**
- Claims configuration (when automated)
- Currently loads JSON utilities for future use

#### 04-update-backend-env.sh
**Tracks:**
- Backend sync operations
- Target environment
- Sync timestamp

**Deployment History Entry:**
```json
{
  "timestamp": "2025-11-25T10:30:00Z",
  "action": "update_backend_env",
  "status": "success",
  "details": "Synced config to backend/.env for development environment"
}
```

### 5. Documentation Created

**New Documents:**
- `INFRASTRUCTURE-TRACKING.md` - Complete infrastructure tracking guide (9KB)
- `config/.bak/.gitignore` - Backup directory gitignore

**Updated Documents:**
- `azure-entra-setup/README.md` - Added infrastructure tracking section
- `azure-entra-setup/config/README.md` - Added tracking notes
- `azure-entra-setup/scripts/README.md` - Added prerequisites and tracking info
- `azure-entra-setup/.gitignore` - Added backup directory exclusion

## File Structure

```
azure-entra-setup/
├── config/
│   ├── config.env                  # Main configuration (gitignored)
│   ├── config.env.example          # Configuration template
│   ├── azure-infra.json            # Infrastructure tracking (NEW)
│   ├── .bak/                       # Automatic backups (NEW)
│   │   ├── .gitignore
│   │   ├── azure-infra.json.20251125_100000
│   │   ├── azure-infra.json.20251125_101500
│   │   └── azure-infra.json.20251125_103000
│   └── README.md
├── scripts/
│   ├── json-utils.sh               # JSON helper functions (NEW)
│   ├── 01-create-enterprise-app.sh # Updated with tracking
│   ├── 02-configure-saml.sh        # Updated with tracking
│   ├── 03-setup-claims.sh          # Updated with tracking
│   ├── 04-update-backend-env.sh    # Updated with tracking
│   └── README.md
├── INFRASTRUCTURE-TRACKING.md      # Complete guide (NEW)
└── README.md
```

## JSON Schema

```json
{
  "metadata": {
    "version": "1.0.0",
    "lastUpdated": "ISO 8601 timestamp",
    "environment": "development|production",
    "tenantId": "Azure Tenant ID"
  },
  "enterpriseApplication": {
    "displayName": "App name",
    "applicationId": "Client ID",
    "objectId": "Object ID",
    "servicePrincipalId": "Service Principal ID",
    "createdAt": "ISO 8601 timestamp",
    "lastModified": "ISO 8601 timestamp"
  },
  "samlConfiguration": {
    "entityId": "SP Entity ID URL",
    "acsUrl": "Assertion Consumer Service URL",
    "logoutUrl": "Single Logout URL",
    "signOnUrl": "Sign-on URL",
    "configuredAt": "ISO 8601 timestamp"
  },
  "claims": {
    "nameId": {
      "format": "emailAddress|persistent|etc",
      "sourceAttribute": "user.mail|etc"
    },
    "additionalClaims": [
      {
        "name": "claim name",
        "sourceAttribute": "source attribute",
        "namespace": "claim namespace"
      }
    ]
  },
  "certificates": {
    "signing": {
      "thumbprint": "Certificate thumbprint",
      "expiryDate": "YYYY-MM-DD",
      "path": "Relative path"
    },
    "idp": {
      "thumbprint": "IdP cert thumbprint",
      "downloadedAt": "ISO 8601 timestamp",
      "path": "Relative path"
    }
  },
  "deploymentHistory": [
    {
      "timestamp": "ISO 8601 timestamp",
      "action": "Action name",
      "status": "success|failure",
      "details": "Optional details"
    }
  ]
}
```

## Prerequisites

### jq Installation Required

The infrastructure tracking uses `jq` for JSON manipulation:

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

**Verify:**
```bash
jq --version
```

**Fallback:** Scripts will still run without jq but won't update infrastructure tracking.

## Usage Examples

### View Infrastructure State

```bash
cd azure-entra-setup/scripts
source json-utils.sh
display_infra_state
```

### Read Specific Values

```bash
cd azure-entra-setup
jq '.enterpriseApplication.applicationId' config/azure-infra.json
jq '.samlConfiguration.entityId' config/azure-infra.json
jq '.deploymentHistory' config/azure-infra.json
```

### View Deployment History

```bash
jq '.deploymentHistory[] | {timestamp, action, status}' config/azure-infra.json
```

### Restore from Backup

```bash
# List backups
ls -lt config/.bak/

# Restore specific backup
cp config/.bak/azure-infra.json.20251125_100000 config/azure-infra.json
```

### Manual Updates

```bash
cd scripts
source json-utils.sh

# Add deployment note
add_deployment_history "manual_portal_update" "success" "Updated claims configuration in Portal"

# Update certificate info
update_certificate "idp" "thumbprint-value" "certificates/azure-cert.cer"
```

## Workflow

```
┌─────────────────────────────────────────────────────────┐
│  User runs: ./01-create-enterprise-app.sh               │
└─────────────────────┬───────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  Script: source json-utils.sh                           │
│          init_infra_json                                 │
└─────────────────────┬───────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  Creates Enterprise App in Azure                        │
│  Gets: App ID, Object ID, Service Principal ID          │
└─────────────────────┬───────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  backup_infra_json                                       │
│  → Creates: config/.bak/azure-infra.json.YYYYMMDD_HHMMSS│
└─────────────────────┬───────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  update_enterprise_app                                   │
│  → Updates: azure-infra.json                            │
│  → Adds: deployment history entry                       │
└─────────────────────┬───────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  User continues with: ./02-configure-saml.sh             │
│  Same pattern: backup → update → track                  │
└─────────────────────────────────────────────────────────┘
```

## Benefits

### 1. **Complete Audit Trail**
- Every resource creation is timestamped
- Full deployment history
- Easy to track changes over time

### 2. **Disaster Recovery**
- Automatic backups before changes
- Easy restoration from backups
- 10-backup retention policy

### 3. **Multi-Environment Support**
- Track dev and prod separately
- Environment recorded in metadata
- Easy comparison between environments

### 4. **Automation Ready**
- JSON format easily parsed by CI/CD
- Read values programmatically
- Track automated deployments

### 5. **Documentation**
- Self-documenting infrastructure
- No need to remember IDs
- Complete configuration reference

## Security Considerations

### What's Tracked
✅ **Safe to track (public information):**
- Resource IDs (Application ID, Object ID, Service Principal ID)
- URLs and endpoints
- Claim configurations
- Timestamps and metadata

❌ **NOT tracked (sensitive information):**
- Secrets or private keys
- JWT secret keys
- Passwords or tokens
- Certificate contents (only paths and metadata)

### Git Safety
- ✅ `azure-infra.json` - Safe to commit (no secrets)
- ❌ `config/.bak/` - Gitignored (contains backup copies)
- ❌ `config.env` - Gitignored (contains secrets)

## Testing

### Verify Installation

```bash
# Check jq
jq --version

# Check JSON utilities
cd azure-entra-setup/scripts
source json-utils.sh
echo "JSON utilities loaded successfully"

# Check infrastructure file
ls -la ../config/azure-infra.json
```

### Test Workflow

```bash
# 1. Run scripts
./01-create-enterprise-app.sh
./02-configure-saml.sh

# 2. Verify tracking
jq '.' ../config/azure-infra.json

# 3. Check backups
ls -la ../config/.bak/

# 4. View history
jq '.deploymentHistory' ../config/azure-infra.json
```

## Troubleshooting

### jq Not Installed
**Symptom:** Warning messages about jq
**Solution:** Install jq using package manager

### Permission Denied
**Symptom:** Can't write to config directory
**Solution:**
```bash
chmod u+w config/
chmod u+w config/azure-infra.json
```

### Corrupted JSON
**Symptom:** JSON syntax errors
**Solution:**
```bash
# Restore from backup
cp config/.bak/azure-infra.json.20251125_100000 config/azure-infra.json
```

### Missing Backups
**Symptom:** .bak directory doesn't exist
**Solution:**
```bash
mkdir -p config/.bak
```

## Future Enhancements

Potential improvements:
- [ ] Schema validation on updates
- [ ] JSON diff between backups
- [ ] Export to different formats (CSV, YAML)
- [ ] Integration with Azure Resource Graph
- [ ] Automated certificate expiry alerts
- [ ] Multi-region tracking
- [ ] Compliance report generation

## Files Modified/Created

**Created:**
- `azure-entra-setup/config/azure-infra.json`
- `azure-entra-setup/config/.bak/.gitignore`
- `azure-entra-setup/scripts/json-utils.sh`
- `azure-entra-setup/INFRASTRUCTURE-TRACKING.md`

**Modified:**
- `azure-entra-setup/scripts/01-create-enterprise-app.sh`
- `azure-entra-setup/scripts/02-configure-saml.sh`
- `azure-entra-setup/scripts/03-setup-claims.sh`
- `azure-entra-setup/scripts/04-update-backend-env.sh`
- `azure-entra-setup/README.md`
- `azure-entra-setup/config/README.md`
- `azure-entra-setup/scripts/README.md`
- `azure-entra-setup/.gitignore`

## Support

For questions or issues:
1. See [INFRASTRUCTURE-TRACKING.md](INFRASTRUCTURE-TRACKING.md) for detailed documentation
2. Check jq installation: `jq --version`
3. Verify file permissions: `ls -la config/`
4. Review backup directory: `ls -lt config/.bak/`
5. Check script logs for errors
