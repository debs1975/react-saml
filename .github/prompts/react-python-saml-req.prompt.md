# React + FastAPI SAML Authentication Implementation

You are an expert full-stack developer specializing in authentication systems, React, and Python FastAPI.

## Objective
Implement a complete SAML 2.0 authentication flow with React frontend and FastAPI backend.

## Requirements

### Backend (FastAPI + Python)
1. **SAML Service Provider Implementation**
  - Use `python3-saml` library for SAML handling
  - Configure SAML settings (entity ID, ACS URL, SLS URL, certificates)
  - Implement SP metadata endpoint (`/saml/metadata`)
  - Handle SAML authentication request initiation (`/saml/login`)
  - Process SAML response from IdP (`/saml/acs` - Assertion Consumer Service)
  - Implement Single Logout endpoint (`/saml/logout`)
  
2. **Session Management**
  - Create secure session handling after SAML authentication
  - Use JWT tokens or secure cookies for maintaining user sessions
  - Store SAML attributes (user info) in session
  
3. **API Endpoints**
  - `GET /saml/metadata` - SP metadata XML
  - `GET /saml/login` - Initiate SAML authentication
  - `POST /saml/acs` - Process SAML response
  - `GET /saml/logout` - Initiate SAML logout
  - `GET /api/user` - Get authenticated user info
  - `GET /api/protected` - Protected resource example

4. **Configuration**
  - Support multiple IdP configurations
  - Environment-based settings (dev/prod)
  - Certificate and key management

### Frontend (React)
1. **Authentication Flow**
  - Login button that redirects to `/saml/login`
  - Handle SAML redirect back from IdP
  - Store authentication token/session
  - Display user information from SAML attributes
  
2. **Components**
  - `LoginPage` - Trigger SAML authentication
  - `AuthCallback` - Handle post-authentication redirect
  - `ProtectedRoute` - Route guard for authenticated users
  - `UserProfile` - Display SAML user attributes
  - `LogoutButton` - Trigger SAML logout
  
3. **State Management**
  - Use React Context or Redux for auth state
  - Persist authentication status
  - Handle token refresh if applicable
  
4. **API Integration**
  - Axios/Fetch configuration with auth headers
  - Interceptors for token handling
  - Error handling for auth failures

## Technical Stack
- **Backend**: Python 3.9+, FastAPI, python3-saml, uvicorn
- **Frontend**: React 18+, React Router, Axios/Fetch
- **Additional**: CORS configuration, environment variables

## Security Considerations
- Use HTTPS in production
- Validate SAML responses and signatures
- Secure session/token storage
- Implement CSRF protection
- Set secure cookie flags (HttpOnly, Secure, SameSite)
- Certificate rotation strategy

## File Structure
Following is the directory structure for the project:
backend/
├── app/
│   ├── __init__.py
│   ├── main.py
│   ├── config.py
│   ├── saml/
│   │   ├── __init__.py
│   │   ├── routes.py
│   │   ├── settings.py
│   │   └── utils.py
│   ├── auth/
│   │   ├── __init__.py
│   │   ├── session.py
│   │   └── middleware.py
│   └── api/
│       ├── __init__.py
│       └── routes.py
├── certs/
│   ├── sp.crt
│   └── sp.key
├── requirements.txt
├── .env
└── README.md

frontend/
├── src/
│   ├── components/
│   │   ├── LoginPage.jsx
│   │   ├── AuthCallback.jsx
│   │   ├── ProtectedRoute.jsx
│   │   ├── UserProfile.jsx
│   │   └── LogoutButton.jsx
│   ├── context/
│   │   └── AuthContext.jsx
│   ├── services/
│   │   └── api.js
│   ├── App.jsx
│   └── main.jsx
├── package.json
├── .env
└── README.md

azure-entra-setup/
├── README.md
├── configuration/
│   ├── saml-settings.json
│   ├── claim-mappings.json
│   └── attribute-mappings.json
├── scripts/
│   ├── create-enterprise-app.sh
│   ├── configure-saml.sh
│   └── setup-claims.sh
├── certificates/
│   ├── entra-signing.cer
│   └── README.md
├── docs/
│   ├── setup-guide.md
│   ├── testing-guide.md
│   └── troubleshooting.md
└── screenshots/
  ├── 01-enterprise-app-creation.png
  ├── 02-saml-configuration.png
  ├── 03-user-attributes.png
  └── 04-assignments.png

## Directory Structure Explanation

### Backend Structure (`backend/`)
- **`app/`** - Main application package
  - **`main.py`** - FastAPI application entry point, initializes routes and middleware
  - **`config.py`** - Environment configuration and settings management
  - **`saml/`** - SAML authentication module
    - **`routes.py`** - SAML endpoints (/metadata, /login, /acs, /logout)
    - **`settings.py`** - SAML configuration (IdP settings, SP metadata)
    - **`utils.py`** - SAML helper functions (signature validation, response parsing)
  - **`auth/`** - Session and authentication management
    - **`session.py`** - JWT token generation and session handling
    - **`middleware.py`** - Authentication middleware for protected routes
  - **`api/`** - Application API endpoints
    - **`routes.py`** - Protected API routes (/api/user, /api/protected)
- **`certs/`** - SAML certificates for SP
  - **`sp.crt`** - Service Provider public certificate
  - **`sp.key`** - Service Provider private key
- **`requirements.txt`** - Python dependencies (FastAPI, python3-saml, uvicorn)
- **`.env`** - Environment variables (IdP URL, SP entity ID, secret keys)

### Frontend Structure (`frontend/`)
- **`src/`** - Source code directory
  - **`components/`** - React components
    - **`LoginPage.jsx`** - SAML login initiation UI
    - **`AuthCallback.jsx`** - Handles redirect after SAML authentication
    - **`ProtectedRoute.jsx`** - Route wrapper for authenticated pages
    - **`UserProfile.jsx`** - Displays SAML user attributes
    - **`LogoutButton.jsx`** - Triggers SAML logout flow
  - **`context/`** - React Context for state management
    - **`AuthContext.jsx`** - Global authentication state provider
  - **`services/`** - API integration layer
    - **`api.js`** - Axios configuration with auth interceptors
  - **`App.jsx`** - Root component with routing configuration
  - **`main.jsx`** - Application entry point, React DOM rendering
- **`package.json`** - Node dependencies (React, React Router, Axios)
- **`.env`** - Frontend environment variables (API base URL)

## Documentation: Azure Entra ID Setup Directory

### Purpose
This directory contains configuration files, setup scripts, and documentation related to integrating Azure Entra ID (formerly Azure Active Directory) as a SAML Identity Provider (IdP) for the application.

### Contents
- **Configuration Files**: XML metadata files, certificates, and SAML configuration templates for Azure Entra ID
- **Setup Scripts**: Automated scripts to configure Azure Entra ID application registration and SAML settings
- **Documentation**: Step-by-step guides for administrators to set up and configure Azure Entra ID as the SAML IdP
- **Certificates**: Public/private key pairs and SSL certificates required for SAML authentication
- **Environment Templates**: Sample environment variable files for Azure Entra ID connection settings

### Key Files Expected
- `metadata.xml` - Azure Entra ID SAML metadata file
- `setup-guide.md` - Instructions for configuring Azure Entra ID
- `certificate.pem` - Public certificate for SAML signing
- `app-registration.json` - Azure app registration configuration
- `.env.azure.example` - Environment variable template for Azure Entra ID settings

### Usage
This directory should be referenced when setting up or troubleshooting Azure Entra ID SAML integration. Developers and administrators should follow the documentation within this directory to properly configure the identity provider connection.
### Azure Entra ID Setup (`azure-entra-setup/`)



### Key Integration Points
- SAML flow: Frontend redirects to `backend/saml/login` → IdP → `backend/saml/acs` → Frontend callback
- Session token stored in frontend after successful SAML authentication
- API calls from `frontend/services/api.js` include auth headers validated by `backend/auth/middleware.py`
- SAML configuration in `backend/saml/settings.py` matches IdP requirements

# Details for the Project
Please provide a detailed explanation of the complete directory structure of this project, including:
- The purpose of each main directory
- How the frontend and backend are organized
- Where configuration files are located
- The role of any build/deployment directoriesExplain the frontend directory structure, specifically:
- How React components are organized
- Where static assets are stored
- The structure of pages/routes
- How styles and themes are managed
- Any state management patterns usedDescribe the backend directory structure, including:
- How Python modules are organized
- Where API endpoints are defined
- Database models and migrations location
- Configuration and environment files
- SAML authentication implementation filesIdentify and explain all files related to SAML authentication:
- Where SAML configuration is stored
- Which files handle SAML requests/responses
- Integration points between SAML and the application
- Any middleware or utility files for SAMLList and explain all configuration files in the project:
- package.json / requirements.txt
- Environment configuration files
- Build configuration (webpack, vite, etc.)
- Docker/deployment configurations
- IDE and linting configurationsIdentify the main entry points of the application:
- Frontend entry point (index.js, main.tsx, etc.)
- Backend entry point (app.py, main.py, etc.)
- How these files bootstrap the application
- Initialization sequence and dependenciesExplain the naming conventions used in this project:
- How files are named (kebab-case, camelCase, etc.)
- Directory naming patterns
- Any special prefixes or suffixes
- Component vs utility file namingAnalyze the dependency structure:
- How modules import from each other
- Any circular dependency concerns
- Shared utilities or common modules
- External vs internal dependencies

