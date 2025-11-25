# Azure Entra ID SAML Setup

This directory contains all resources needed to configure Azure Entra ID as a SAML Identity Provider for this application.

## Contents

- **config/** - **Centralized configuration** (start here!)
  - `config.env` - Main configuration file with all parameters
  - `config.env.example` - Configuration template
  - `azure-infra.json` - Auto-generated infrastructure tracking
  - `.bak/` - Automatic backups of infrastructure changes
- **configuration/** - SAML settings and claim mapping configurations
- **scripts/** - Automated setup scripts for Azure Entra ID
  - `json-utils.sh` - Infrastructure tracking utilities
- **certificates/** - IdP signing certificates
- **docs/** - Detailed setup and troubleshooting guides
- **screenshots/** - Visual guides for Azure Portal configuration

## Quick Start

### Step 1: Configure

```bash
cd config
cp config.env.example config.env
# Edit config.env with your Azure tenant details
```

Required parameters:
- `AZURE_TENANT_ID` - Your Azure tenant ID
- `AZURE_TENANT_DOMAIN` - Your tenant domain
- `APP_NAME` - Application name (optional)

### Step 2: Create Azure Application

```bash
cd scripts
./01-create-enterprise-app.sh
# This will create the app and save IDs to config.env
```

### Step 3: Configure SAML

```bash
./02-configure-saml.sh
# Follow the prompts and manual steps in Azure Portal
```

### Step 4: Setup Claims (Guidance)

```bash
./03-setup-claims.sh
# Displays instructions for configuring claims in Portal
```

### Step 5: Sync Configuration to Backend

```bash
./04-update-backend-env.sh
# This syncs config.env to backend/.env
```

### Step 6: Download Certificate

1. Go to Azure Portal
2. Download the SAML certificate
3. Save to `certificates/`
4. Add to backend `.env` as `IDP_X509_CERT`

### Infrastructure Tracking

All Azure resources and configurations are automatically tracked in `config/azure-infra.json`:
- ✅ Enterprise Application IDs
- ✅ SAML endpoints
- ✅ Claims configuration
- ✅ Certificate metadata
- ✅ Complete deployment history

**Automatic backups** are created in `config/.bak/` on every change.

See [INFRASTRUCTURE-TRACKING.md](INFRASTRUCTURE-TRACKING.md) for details.

### Step 7: Test

Follow the [Testing Guide](docs/testing-guide.md) to verify integration.

## Configuration Management

All configuration is centralized in `config/config.env`:

- **Single Source of Truth**: All Azure and SAML settings in one place
- **Environment Switching**: Easy dev/prod switching via `ENVIRONMENT` variable
- **Auto-Sync**: Scripts automatically sync to backend `.env`
- **Script Integration**: All scripts read from `config.env`

See [config/README.md](config/README.md) for detailed documentation.

## Manual Setup (Alternative)

If you prefer manual setup without scripts:

1. Follow the [Setup Guide](docs/setup-guide.md) for step-by-step instructions
2. Use configuration templates in `configuration/` directory
3. Refer to [Testing Guide](docs/testing-guide.md) to verify integration
4. Check [Troubleshooting Guide](docs/troubleshooting.md) if you encounter issues

## Prerequisites

- Azure subscription with admin access
- Azure Entra ID (formerly Azure AD) tenant
- Ability to create Enterprise Applications

## Support

For issues or questions, refer to the troubleshooting documentation or check the main project README.
