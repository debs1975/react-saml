# Configuration Directory

This directory contains centralized configuration for Azure Entra ID SAML setup.

## Files

- **config.env.example** - Template configuration file with all available parameters
- **config.env** - Your actual configuration file (do not commit to version control)
- **README.md** - This file

## Setup

1. Copy the example file:
   ```bash
   cp config.env.example config.env
   ```

2. Edit `config.env` with your Azure and application details:
   ```bash
   nano config.env
   # or
   vi config.env
   ```

3. Update the following required parameters:
   - `AZURE_TENANT_ID` - Your Azure tenant ID
   - `AZURE_TENANT_DOMAIN` - Your Azure tenant domain
   - `APP_NAME` - Your application name (optional, defaults provided)

4. For production deployment, also update:
   - `ENVIRONMENT=production`
   - `SP_BASE_URL_PROD` - Your production backend URL
   - `FRONTEND_URL_PROD` - Your production frontend URL
   - `JWT_SECRET_KEY` - Strong random secret key

## Configuration Parameters

### Azure Tenant Information
- **AZURE_TENANT_ID**: Your Azure AD tenant identifier
- **AZURE_TENANT_DOMAIN**: Your tenant domain (e.g., contoso.onmicrosoft.com)

### Application Information
- **APP_NAME**: Display name for the Enterprise Application
- **APP_CLIENT_ID**: Auto-populated after app creation
- **SP_OBJECT_ID**: Auto-populated after service principal creation

### Service Provider Configuration
- **ENVIRONMENT**: `development` or `production`
- **SP_BASE_URL_DEV**: Backend URL for development
- **SP_BASE_URL_PROD**: Backend URL for production
- **SP_ENTITY_ID**: Auto-constructed SAML entity ID
- **SP_ACS_URL**: Auto-constructed Assertion Consumer Service URL
- **SP_SLS_URL**: Auto-constructed Single Logout Service URL

### SAML Claims
- **CLAIMS_NAMESPACE**: Standard SAML claims namespace
- **NAME_ID_FORMAT**: Format for Name ID (emailAddress, unspecified, etc.)
- **NAME_ID_SOURCE**: Azure attribute for Name ID

### Security
- **JWT_SECRET_KEY**: Secret key for JWT signing (change for production!)
- **JWT_ALGORITHM**: JWT algorithm (HS256, RS256, etc.)
- **JWT_EXPIRATION_MINUTES**: Token expiration time

## Usage in Scripts

All scripts in `../scripts/` directory will automatically load this configuration:

```bash
# Scripts automatically source config.env (in sequence)
./scripts/01-create-enterprise-app.sh
./scripts/02-configure-saml.sh
./scripts/03-setup-claims.sh
./scripts/04-update-backend-env.sh
```

## Security Notes

⚠️ **Important:**
- Never commit `config.env` to version control
- Use strong random values for `JWT_SECRET_KEY` in production
- Rotate secrets regularly
- Use Azure Key Vault for production secrets

## Infrastructure Tracking

All Azure resource creation is automatically tracked in `azure-infra.json`:
- Enterprise Application details (App ID, Object ID, Service Principal ID)
- SAML configuration (endpoints, URLs)
- Claims configuration
- Certificate metadata
- Complete deployment history with timestamps

**Automatic Backups:** Every change creates a timestamped backup in `.bak/` directory.

See `../INFRASTRUCTURE-TRACKING.md` for complete documentation.

## Environment Switching

To switch between development and production:

1. Edit `config.env`
2. Change `ENVIRONMENT=production`
3. Re-run configuration scripts

The scripts will automatically use the production URLs.
