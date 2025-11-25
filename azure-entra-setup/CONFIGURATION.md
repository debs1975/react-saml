# Configuration Quick Reference

This guide provides quick answers for common configuration tasks.

## Initial Setup

```bash
# 1. Create configuration from template
cd azure-entra-setup/config
cp config.env.example config.env

# 2. Edit with your details
nano config.env

# 3. Set required values
AZURE_TENANT_ID=<your-tenant-id>
AZURE_TENANT_DOMAIN=<your-tenant>.onmicrosoft.com
```

## Configuration Workflow

```
config.env (master config)
     ↓
     ├─→ Scripts read configuration
     ├─→ update-backend-env.sh syncs to backend/.env
     └─→ Auto-constructs SAML URLs
```

## Common Tasks

### Switch to Production

```bash
# Edit config.env
ENVIRONMENT=production
SP_BASE_URL_PROD=https://api.yourdomain.com
FRONTEND_URL_PROD=https://app.yourdomain.com

# Sync to backend
cd azure-entra-setup/scripts
./update-backend-env.sh
```

### Update Azure Configuration

```bash
# After changing config.env
cd azure-entra-setup/scripts
./configure-saml.sh
./update-backend-env.sh
```

### View Current Configuration

```bash
cd azure-entra-setup/config
cat config.env | grep -v "^#" | grep -v "^$"
```

## Configuration Parameters

### Must Configure
- `AZURE_TENANT_ID` - Get from Azure Portal > Entra ID
- `AZURE_TENANT_DOMAIN` - Your tenant domain
- `JWT_SECRET_KEY` - Generate random string for production

### Auto-Configured
- `SP_ENTITY_ID` - Constructed from SP_BASE_URL
- `SP_ACS_URL` - Constructed from SP_BASE_URL
- `IDP_ENTITY_ID` - Constructed from AZURE_TENANT_ID
- `IDP_SSO_URL` - Constructed from AZURE_TENANT_ID

### Optional
- `APP_NAME` - Application display name
- `ASSIGNED_USERS` - Users to assign (documentation only)
- `DEBUG` - Enable debug logging

## Troubleshooting

### Configuration not syncing to backend

```bash
# Manually sync
cd azure-entra-setup/scripts
./update-backend-env.sh

# Verify backend config
cat ../backend/.env | grep IDP_
```

### Wrong environment URLs being used

```bash
# Check ENVIRONMENT variable
grep ENVIRONMENT azure-entra-setup/config/config.env

# Should be either 'development' or 'production'
```

### Certificate issues

```bash
# Check certificate path in config
grep CERT_PATH azure-entra-setup/config/config.env

# Verify files exist
ls -la backend/certs/
ls -la azure-entra-setup/certificates/
```

## Security Checklist

- [ ] Change `JWT_SECRET_KEY` to strong random value
- [ ] Set `ENVIRONMENT=production` for production
- [ ] Update production URLs (`*_PROD` variables)
- [ ] Add `config/config.env` to `.gitignore` ✓ (already done)
- [ ] Use Azure Key Vault for production secrets
- [ ] Never commit certificates to version control

## File Locations

```
azure-entra-setup/
├── config/
│   ├── config.env              ← Your configuration (DO NOT COMMIT)
│   ├── config.env.example      ← Template (safe to commit)
│   └── README.md               ← Full documentation
├── scripts/
│   ├── 01-create-enterprise-app.sh   ← Creates Azure app
│   ├── 02-configure-saml.sh          ← Configures SAML
│   ├── 03-setup-claims.sh            ← Claims guidance
│   └── 04-update-backend-env.sh      ← Syncs to backend
└── ...

backend/
└── .env                        ← Auto-synced from config.env
```

## Quick Commands Reference

```bash
# Setup from scratch
cd azure-entra-setup/config && cp config.env.example config.env
# Edit config.env, then:
cd ../scripts
./create-enterprise-app.sh
./configure-saml.sh
./update-backend-env.sh

# Update configuration
nano azure-entra-setup/config/config.env
cd azure-entra-setup/scripts && ./update-backend-env.sh

# View configuration
cat azure-entra-setup/config/config.env

# Validate backend sync
diff <(cat azure-entra-setup/config/config.env | grep AZURE_TENANT_ID) \
     <(cat backend/.env | grep IDP_ENTITY_ID)
```

## Getting Help

- Configuration parameters: See `config/README.md`
- Azure setup: See `docs/setup-guide.md`
- Troubleshooting: See `docs/troubleshooting.md`
- Scripts usage: Run script with `--help` (if implemented)
