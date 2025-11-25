# Azure Entra ID Setup Scripts

This directory contains automated scripts for configuring Azure Entra ID as a SAML Identity Provider. Scripts are numbered in the order they should be executed.

## Prerequisites

- Azure CLI installed: https://docs.microsoft.com/cli/azure/install-azure-cli
- Azure account with permissions to create Enterprise Applications
- Configuration file created: `../config/config.env`
- **jq installed** (for JSON operations): `brew install jq` (macOS) or `apt-get install jq` (Linux)

## Infrastructure Tracking

All scripts automatically track Azure resource creation and configuration in `../config/azure-infra.json`:

- 📝 Enterprise Application details
- 🔧 SAML configuration
- 📜 Claims setup
- 🔐 Certificate metadata
- 📊 Complete deployment history

**Automatic backups** are created in `../config/.bak/` before each change.

See [../INFRASTRUCTURE-TRACKING.md](../INFRASTRUCTURE-TRACKING.md) for complete documentation.

## Script Execution Order

### 01-create-enterprise-app.sh
**Purpose:** Creates the Enterprise Application in Azure Entra ID

**What it does:**
- Loads configuration from `../config/config.env`
- Checks Azure CLI installation and login status
- Creates Azure AD application registration
- Creates service principal (Enterprise Application)
- Saves Application ID and Object ID back to `config.env`

**Usage:**
```bash
./01-create-enterprise-app.sh
```

**Outputs:**
- `AZURE_APPLICATION_ID` - Saved to config.env
- `AZURE_OBJECT_ID` - Saved to config.env

**Next Step:** Run `02-configure-saml.sh`

---

### 02-configure-saml.sh
**Purpose:** Configures SAML endpoints and settings

**What it does:**
- Loads configuration from `../config/config.env`
- Constructs SAML endpoints based on environment (dev/prod)
- Configures Entity ID, ACS URL, Logout URL, Sign-on URL
- Updates the Enterprise Application with SAML settings

**Usage:**
```bash
./02-configure-saml.sh
```

**Manual Steps Required After:**
1. Navigate to Azure Portal → Enterprise Applications → Your App
2. Go to Single sign-on → SAML
3. Upload signing certificate (from `../../backend/certs/`)
4. Download Federation Metadata XML
5. Save metadata to `../../backend/saml/metadata/`

**Next Step:** Run `03-setup-claims.sh` for claims guidance

---

### 03-setup-claims.sh
**Purpose:** Provides guidance for configuring SAML claims

**What it does:**
- Displays step-by-step instructions for Azure Portal
- Lists required SAML claims and their mappings
- Shows optional claims for enhanced functionality

**Usage:**
```bash
./03-setup-claims.sh
```

**Note:** This is a guidance script only. Claims must be configured manually through Azure Portal.

**Required Claims:**
- Name ID (Unique Identifier): `user.mail` (Email format)
- `emailaddress` → `user.mail`
- `name` → `user.displayname`
- `givenname` → `user.givenname`
- `surname` → `user.surname`

**Optional Claims:**
- `objectidentifier` → `user.objectid`

**Portal Path:**
```
Azure Portal → Azure Entra ID → Enterprise applications → 
[Your App] → Single sign-on → Attributes & Claims → Edit
```

**Next Step:** Run `04-update-backend-env.sh`

---

### 04-update-backend-env.sh
**Purpose:** Synchronizes centralized config to backend .env file

**What it does:**
- Loads configuration from `../config/config.env`
- Determines environment (dev/prod) and selects appropriate URLs
- Constructs all SAML endpoints automatically
- Updates or creates `../../backend/.env` with:
  - Service Provider settings
  - Identity Provider settings
  - JWT configuration
  - CORS settings
  - Certificate paths
- Creates backup of existing .env file

**Usage:**
```bash
./04-update-backend-env.sh
```

**Run this script:**
- After initial Azure setup (steps 1-3)
- When switching environments (dev ↔ prod)
- When updating configuration values
- Before starting the backend application

**Environment Switching:**
```bash
# Edit config to switch environment
nano ../config/config.env  # Change ENVIRONMENT=production

# Re-run sync
./04-update-backend-env.sh
```

**Backup:** Existing .env is backed up to `backend/.env.backup.YYYYMMDD_HHMMSS`

---

## Quick Start (All Scripts)

```bash
# 1. Configure
cd ../config
cp config.env.example config.env
nano config.env  # Edit AZURE_TENANT_ID and other settings

# 2. Run scripts in sequence
cd ../scripts
./01-create-enterprise-app.sh
./02-configure-saml.sh
./03-setup-claims.sh
./04-update-backend-env.sh

# 3. Complete manual steps in Azure Portal
# - Upload certificate
# - Download metadata
# - Configure claims

# 4. Start backend
cd ../../backend
uvicorn app.main:app --reload
```

## Configuration File

All scripts read from `../config/config.env`. This centralized configuration includes:

- **Azure Settings:** Tenant ID, domain, application name
- **Environment:** dev or production
- **URLs:** Service Provider and Frontend URLs for each environment
- **Security:** JWT secret, algorithm, expiration
- **Certificates:** Paths to SP certificates

## Script Dependencies

```
01-create-enterprise-app.sh
    ↓
    Creates: AZURE_APPLICATION_ID, AZURE_OBJECT_ID
    ↓
02-configure-saml.sh
    ↓
    Requires: AZURE_APPLICATION_ID from step 1
    ↓
03-setup-claims.sh (guidance only)
    ↓
    Manual Portal configuration
    ↓
04-update-backend-env.sh
    ↓
    Creates: backend/.env with all settings
```

## Troubleshooting

### Azure CLI Not Found
```bash
# Install Azure CLI
# macOS
brew install azure-cli

# Ubuntu/Debian
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Windows
# Download from: https://aka.ms/installazurecliwindows
```

### Not Logged In
```bash
az login
```

### Missing Configuration
```bash
cd ../config
cp config.env.example config.env
nano config.env  # Edit required values
```

### Permission Denied
Ensure your Azure account has:
- Application Administrator role, or
- Cloud Application Administrator role, or
- Global Administrator role

### Application Already Exists
If you need to recreate the application:
1. Delete existing app in Azure Portal
2. Remove `AZURE_APPLICATION_ID` and `AZURE_OBJECT_ID` from config.env
3. Re-run `01-create-enterprise-app.sh`

## Making Scripts Executable

If you get "permission denied" errors:

```bash
chmod +x 01-create-enterprise-app.sh
chmod +x 02-configure-saml.sh
chmod +x 03-setup-claims.sh
chmod +x 04-update-backend-env.sh

# Or all at once
chmod +x *.sh
```

## Environment Management

### Development Environment (Default)
```bash
# In config.env
ENVIRONMENT=development
```

Scripts will use:
- `SP_BASE_URL_DEV` (typically http://localhost:8000)
- `FRONTEND_URL_DEV` (typically http://localhost:5173)

### Production Environment
```bash
# In config.env
ENVIRONMENT=production
```

Scripts will use:
- `SP_BASE_URL_PROD` (your production backend URL)
- `FRONTEND_URL_PROD` (your production frontend URL)

After changing environment, always run:
```bash
./04-update-backend-env.sh
```

## Documentation References

- **Full Setup Guide:** `../docs/setup-guide.md`
- **Testing Guide:** `../docs/testing-guide.md`
- **Troubleshooting:** `../docs/troubleshooting.md`
- **Configuration Guide:** `../config/README.md`
- **Quick Reference:** `../CONFIGURATION.md`

## Support

For detailed information about each script:
1. Open the script file
2. Read the comprehensive header documentation
3. Each script includes:
   - Purpose and description
   - Prerequisites
   - Usage instructions
   - What it does (step-by-step)
   - Expected outputs
   - Next steps
   - Troubleshooting tips
