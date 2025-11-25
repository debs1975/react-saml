# React + FastAPI SAML Authentication

A complete SAML 2.0 authentication implementation with React frontend and FastAPI backend, integrated with Azure Entra ID.

## Features

- ✅ SAML 2.0 Service Provider implementation
- ✅ Azure Entra ID integration
- ✅ JWT-based session management
- ✅ Protected API routes
- ✅ React SPA with authentication context
- ✅ Single Sign-On (SSO) and Single Logout (SLO)
- ✅ Secure session handling with HttpOnly cookies option

## Project Structure

```
react-saml/
├── backend/                 # FastAPI backend
│   ├── app/
│   │   ├── saml/           # SAML authentication module
│   │   ├── auth/           # Session & JWT management
│   │   └── api/            # Protected API endpoints
│   └── certs/              # SAML certificates
├── frontend/                # React frontend
│   └── src/
│       ├── components/     # React components
│       ├── context/        # Auth context provider
│       └── services/       # API service layer
├── azure-entra-setup/      # Azure configuration
│   ├── config/             # Centralized configuration
│   ├── configuration/      # SAML settings & mappings
│   ├── scripts/            # Setup automation scripts
│   └── docs/               # Detailed guides
└── docs/                   # Project documentation
    ├── design.md           # System design document
    └── plan.md             # Implementation plan
```

## Quick Start

### Prerequisites

- Python 3.9+
- Node.js 18+
- Azure subscription with Entra ID access

### 1. Backend Setup

```bash
cd backend

# Install dependencies
pip install -r requirements.txt

# Generate SAML certificates
openssl req -new -x509 -days 3652 -nodes -out certs/sp.crt -keyout certs/sp.key

# Configure environment
cp .env.example .env
# Edit .env with your Azure Entra ID details

# Run server
uvicorn app.main:app --reload --port 8000
```

### 2. Frontend Setup

```bash
cd frontend

# Install dependencies
npm install

# Configure environment
cp .env.example .env

# Run development server
npm run dev
```

### 3. Azure Entra ID Setup

#### 3.1. Centralized Configuration

```bash
cd azure-entra-setup/config

# Copy configuration template
cp config.env.example config.env

# Edit with your Azure details
nano config.env
# Required: AZURE_TENANT_ID, AZURE_TENANT_DOMAIN
```

#### 3.2. Automated Setup

```bash
cd azure-entra-setup/scripts

# Step 1: Create Enterprise Application
./01-create-enterprise-app.sh

# Step 2: Configure SAML settings
./02-configure-saml.sh

# Step 3: View claims setup guide
./03-setup-claims.sh

# Step 4: Sync configuration to backend
./04-update-backend-env.sh
```

#### 3.3. Manual Steps

1. Download certificate from Azure Portal (SAML Certificates section)
2. Add certificate content to backend `.env` as `IDP_X509_CERT`
3. Assign users to the application in Azure Portal

For detailed instructions: [Azure Setup Guide](azure-entra-setup/docs/setup-guide.md)

## API Endpoints

### SAML Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/saml/metadata` | SP metadata XML |
| GET | `/saml/login` | Initiate SAML login |
| POST | `/saml/acs` | Assertion Consumer Service |
| GET | `/saml/logout` | Single Logout |

### Protected API Endpoints

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/api/user` | Get current user info | ✓ |
| GET | `/api/protected` | Protected resource example | ✓ |

## Configuration

### Centralized Configuration (azure-entra-setup/config/config.env)

The project uses a centralized configuration file for all Azure and SAML settings:

```env
# Azure Tenant
AZURE_TENANT_ID=<your-tenant-id>
AZURE_TENANT_DOMAIN=<your-tenant>.onmicrosoft.com

# Environment
ENVIRONMENT=development  # or production

# Service Provider URLs (auto-constructed)
SP_BASE_URL_DEV=http://localhost:8000
SP_BASE_URL_PROD=https://your-domain.com

# Frontend URLs
FRONTEND_URL_DEV=http://localhost:5173
FRONTEND_URL_PROD=https://your-app-domain.com

# Security
JWT_SECRET_KEY=your-secret-key
```

**Benefits:**
- Single source of truth for all configuration
- Easy environment switching (dev/prod)
- Automatic URL construction for SAML endpoints
- Scripts automatically sync to backend `.env`

Use `scripts/update-backend-env.sh` to sync configuration to backend.

### Backend Environment Variables

After running `update-backend-env.sh`, verify `backend/.env` contains:

```env
# FastAPI
APP_NAME="SAML Authentication Service"
DEBUG=True
FRONTEND_URL=http://localhost:5173

# Service Provider
SP_ENTITY_ID=http://localhost:8000/saml/metadata
SP_ACS_URL=http://localhost:8000/saml/acs
SP_SLS_URL=http://localhost:8000/saml/logout

# Identity Provider (Azure Entra ID)
IDP_ENTITY_ID=https://sts.windows.net/<TENANT_ID>/
IDP_SSO_URL=https://login.microsoftonline.com/<TENANT_ID>/saml2
IDP_SLO_URL=https://login.microsoftonline.com/<TENANT_ID>/saml2
IDP_X509_CERT=<CERTIFICATE_CONTENT>

# Session
JWT_SECRET_KEY=your-secret-key
JWT_ALGORITHM=HS256
JWT_EXPIRATION_MINUTES=60

# CORS
CORS_ORIGINS=http://localhost:5173
```

### Frontend Environment Variables

```env
VITE_API_BASE_URL=http://localhost:8000
```

## Authentication Flow

1. User clicks "Login with SSO" on React app
2. Frontend redirects to `/saml/login`
3. Backend generates SAML AuthNRequest and redirects to Azure
4. User authenticates with Azure
5. Azure posts SAML Response to `/saml/acs`
6. Backend validates response, creates JWT token
7. Backend redirects to frontend with token
8. Frontend stores token and accesses protected resources

## Development

### Running Tests

Backend:
```bash
cd backend
pytest
```

Frontend:
```bash
cd frontend
npm test
```

### Debug Mode

Enable debug logging in `backend/.env`:
```env
DEBUG=True
```

## Security Considerations

- ✅ HTTPS required in production
- ✅ SAML response signature validation
- ✅ Secure JWT secret key
- ✅ HttpOnly cookies for session tokens
- ✅ CORS properly configured
- ✅ CSRF protection
- ✅ Input validation
- ✅ Certificate rotation strategy

## Production Deployment

1. Update all URLs to use HTTPS
2. Use production-grade secrets (Azure Key Vault recommended)
3. Configure proper CORS origins
4. Enable certificate validation
5. Set up monitoring and logging
6. Implement rate limiting
7. Use production WSGI server (e.g., Gunicorn)

## Documentation

- [System Design](docs/design.md) - Architecture and design decisions
- [Implementation Plan](docs/plan.md) - Development roadmap
- [Azure Setup Guide](azure-entra-setup/docs/setup-guide.md) - Azure configuration
- [Testing Guide](azure-entra-setup/docs/testing-guide.md) - Testing procedures
- [Troubleshooting](azure-entra-setup/docs/troubleshooting.md) - Common issues

## Technology Stack

**Backend:**
- FastAPI - Modern Python web framework
- python3-saml - SAML library
- PyJWT - JWT token handling
- Uvicorn - ASGI server

**Frontend:**
- React 18 - UI library
- React Router - Client-side routing
- Axios - HTTP client
- Vite - Build tool

**Identity Provider:**
- Azure Entra ID (formerly Azure AD)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For issues and questions:
- Check the [Troubleshooting Guide](azure-entra-setup/docs/troubleshooting.md)
- Review [Azure SAML Documentation](https://learn.microsoft.com/en-us/azure/active-directory/manage-apps/configure-saml-single-sign-on)
- Open an issue on GitHub

## Acknowledgments

- [python3-saml](https://github.com/onelogin/python3-saml)
- [FastAPI](https://fastapi.tiangolo.com/)
- [React](https://react.dev/)
- [Azure Documentation](https://learn.microsoft.com/)
