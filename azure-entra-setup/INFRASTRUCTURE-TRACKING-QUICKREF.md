# Infrastructure Tracking - Quick Reference

## Key Files

| File | Purpose | Safe to Commit? |
|------|---------|-----------------|
| `config/azure-infra.json` | Tracks all Azure resources | ✅ Yes (no secrets) |
| `config/.bak/azure-infra.json.*` | Automatic backups | ❌ No (gitignored) |
| `scripts/json-utils.sh` | Helper functions | ✅ Yes |

## Common Commands

### View Current State
```bash
cd azure-entra-setup
jq '.' config/azure-infra.json
```

### View Deployment History
```bash
jq '.deploymentHistory' config/azure-infra.json
```

### Read Specific Values
```bash
# Get Application ID
jq -r '.enterpriseApplication.applicationId' config/azure-infra.json

# Get Entity ID
jq -r '.samlConfiguration.entityId' config/azure-infra.json

# Get Environment
jq -r '.metadata.environment' config/azure-infra.json
```

### List Backups
```bash
ls -lt config/.bak/
```

### Restore from Backup
```bash
# Most recent backup
cp config/.bak/azure-infra.json.20251125_103000 config/azure-infra.json

# Or list and choose
ls -lt config/.bak/ | head -5
cp config/.bak/azure-infra.json.YYYYMMDD_HHMMSS config/azure-infra.json
```

### Manual Updates
```bash
cd scripts
source json-utils.sh

# Add deployment note
add_deployment_history "manual_update" "success" "Updated configuration"

# Update certificate
update_certificate "idp" "thumbprint" "path/to/cert" "2026-12-31"

# Display state
display_infra_state
```

## What Gets Tracked

### By Script 01
- ✅ Enterprise Application display name
- ✅ Application ID (Client ID)
- ✅ Object ID
- ✅ Service Principal ID
- ✅ Creation timestamp

### By Script 02
- ✅ Entity ID (SP)
- ✅ ACS URL
- ✅ Logout URL
- ✅ Sign-on URL
- ✅ Configuration timestamp

### By Script 03
- ✅ Claims configuration (future)

### By Script 04
- ✅ Backend sync operations
- ✅ Environment tracking

## Backup System

| Feature | Details |
|---------|---------|
| **Location** | `config/.bak/` |
| **Format** | `azure-infra.json.YYYYMMDD_HHMMSS` |
| **Retention** | Last 10 backups |
| **Trigger** | Before every JSON modification |
| **Cleanup** | Automatic |

## Quick Checks

### Verify jq Installed
```bash
jq --version
# Should output: jq-1.x
```

### Test JSON Utilities
```bash
cd scripts
source json-utils.sh
check_jq && echo "✓ Ready" || echo "✗ Install jq"
```

### Validate JSON
```bash
jq empty config/azure-infra.json && echo "✓ Valid JSON" || echo "✗ Invalid JSON"
```

### Count Backups
```bash
ls config/.bak/ | wc -l
```

### Show Latest 3 Backups
```bash
ls -lt config/.bak/ | head -4
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `jq: command not found` | `brew install jq` (macOS) or `apt-get install jq` (Linux) |
| Permission denied | `chmod u+w config/azure-infra.json` |
| Corrupted JSON | Restore from `.bak/` directory |
| Missing backups | Create directory: `mkdir -p config/.bak` |

## Integration Examples

### CI/CD (GitHub Actions)
```yaml
- name: Get App ID
  run: |
    APP_ID=$(jq -r '.enterpriseApplication.applicationId' \
      azure-entra-setup/config/azure-infra.json)
    echo "APP_ID=$APP_ID" >> $GITHUB_ENV
```

### Bash Script
```bash
source azure-entra-setup/scripts/json-utils.sh
APP_ID=$(read_infra_value ".enterpriseApplication.applicationId")
echo "Deploying app: $APP_ID"
```

### Python
```python
import json

with open('azure-entra-setup/config/azure-infra.json') as f:
    infra = json.load(f)
    
app_id = infra['enterpriseApplication']['applicationId']
entity_id = infra['samlConfiguration']['entityId']
```

## JSON Schema Quick Reference

```
.metadata
  .version                           → "1.0.0"
  .lastUpdated                       → ISO 8601 timestamp
  .environment                       → "development" | "production"
  .tenantId                          → Azure Tenant ID

.enterpriseApplication
  .displayName                       → App name
  .applicationId                     → Client ID
  .objectId                          → Object ID
  .servicePrincipalId               → Service Principal ID
  .createdAt                        → ISO 8601 timestamp
  .lastModified                     → ISO 8601 timestamp

.samlConfiguration
  .entityId                         → SP Entity ID URL
  .acsUrl                           → ACS URL
  .logoutUrl                        → Logout URL
  .signOnUrl                        → Sign-on URL
  .configuredAt                     → ISO 8601 timestamp

.claims
  .nameId.format                    → "emailAddress" etc
  .nameId.sourceAttribute           → "user.mail" etc
  .additionalClaims[]               → Array of claims

.certificates
  .signing.*                        → SP certificate info
  .idp.*                            → IdP certificate info

.deploymentHistory[]                → Array of deployment events
  .timestamp                        → ISO 8601 timestamp
  .action                           → Action name
  .status                           → "success" | "failure"
  .details                          → Optional details
```

## Workflow

```
Run Script → Initialize JSON → Backup Existing → Update JSON → Save Changes
     ↓            ↓                  ↓                ↓             ↓
./01-*.sh    init_infra_json   backup_infra_json   update_*   Write to file
                                      ↓
                                Create .bak/
                           azure-infra.json.YYYYMMDD_HHMMSS
```

## Documentation

- **Complete Guide:** `INFRASTRUCTURE-TRACKING.md`
- **Implementation Summary:** `INFRASTRUCTURE-TRACKING-SUMMARY.md`
- **This Card:** `INFRASTRUCTURE-TRACKING-QUICKREF.md`

## Support

1. Check [INFRASTRUCTURE-TRACKING.md](INFRASTRUCTURE-TRACKING.md)
2. Verify jq: `jq --version`
3. Check permissions: `ls -la config/`
4. List backups: `ls -la config/.bak/`
