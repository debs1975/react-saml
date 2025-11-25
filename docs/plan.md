# Implementation Plan: React + FastAPI SAML Authentication

This document outlines the step-by-step plan to implement the SAML authentication system.

## Phase 1: Project Initialization & Setup

### 1.1. Directory Structure Setup
- [ ] Create root directories: `backend`, `frontend`, `azure-entra-setup`.
- [ ] Create subdirectories as per the design document.
- [ ] Initialize Git repository.

### 1.2. Backend Environment
- [ ] Create `backend/requirements.txt` with dependencies (`fastapi`, `uvicorn`, `python3-saml`, `python-multipart`, `python-dotenv`).
- [ ] Create `backend/.env` template.
- [ ] Generate self-signed certificates for development in `backend/certs/` (`sp.key`, `sp.crt`).

### 1.3. Frontend Environment
- [ ] Initialize React app in `frontend/` (using Vite or CRA).
- [ ] Install dependencies: `axios`, `react-router-dom`.
- [ ] Create `frontend/.env` for API configuration.

---

## Phase 2: Backend Implementation (FastAPI)

### 2.1. Core Application Setup
- [ ] Implement `backend/app/main.py` with basic FastAPI app instance.
- [ ] Configure CORS to allow requests from Frontend URL.
- [ ] Implement `backend/app/config.py` to load environment variables.

### 2.2. SAML Module Implementation
- [ ] Implement `backend/app/saml/settings.py`:
    -   Function to construct `python3-saml` configuration dictionary from env vars.
    -   Load certificates from `certs/` folder.
- [ ] Implement `backend/app/saml/utils.py`:
    -   Helper to prepare request data (request object) for `python3-saml`.
- [ ] Implement `backend/app/saml/routes.py`:
    -   `GET /saml/metadata`: Return SP metadata.
    -   `GET /saml/login`: Initialize auth, return redirect URL.
    -   `POST /saml/acs`: Handle IdP response, validate, extract attributes.

### 2.3. Authentication & Session Management
- [ ] Implement `backend/app/auth/session.py`:
    -   Logic to create/sign JWTs or manage secure cookies.
- [ ] Implement `backend/app/auth/middleware.py`:
    -   Dependency to verify session/token on protected routes.
- [ ] Update `POST /saml/acs` to create a session upon successful SAML validation and redirect to frontend with token/cookie.

### 2.4. API Endpoints
- [ ] Implement `backend/app/api/routes.py`:
    -   `GET /api/user`: Return user attributes from current session.
    -   `GET /api/protected`: Dummy protected endpoint.

---

## Phase 3: Frontend Implementation (React)

### 3.1. API Service Layer
- [ ] Implement `frontend/src/services/api.js`:
    -   Axios instance setup.
    -   Interceptors to attach tokens (if using JWT) or handle 401 errors.

### 3.2. Authentication Context
- [ ] Implement `frontend/src/context/AuthContext.jsx`:
    -   State: `user`, `isAuthenticated`, `isLoading`.
    -   `login()`: Redirects to backend login.
    -   `checkAuth()`: Calls `/api/user` on mount.
    -   `logout()`: Calls backend logout.

### 3.3. Components & Pages
- [ ] Implement `LoginPage.jsx`: Simple view with "Login" button.
- [ ] Implement `AuthCallback.jsx`:
    -   Route target for backend redirect after ACS.
    -   Triggers `checkAuth()` or token storage, then redirects to Profile.
- [ ] Implement `UserProfile.jsx`: Display user attributes.
- [ ] Implement `ProtectedRoute.jsx`: Wrapper to redirect unauthenticated users.

### 3.4. Routing
- [ ] Configure `App.jsx` with `react-router-dom` routes.

---

## Phase 4: Azure Entra ID Integration

### 4.1. Centralized Configuration Setup
- [ ] Create `azure-entra-setup/config/` directory.
- [ ] Create `config.env.example` with all configuration parameters.
- [ ] Create `config.env` from example.
- [ ] Update `config.env` with Azure tenant information:
    -   Azure Tenant ID
    -   Azure Tenant Domain
    -   Application name
- [ ] Configure environment settings (development/production).
- [ ] Set Service Provider base URLs.
- [ ] Set Frontend URLs.
- [ ] Configure JWT settings.

### 4.2. Azure Application Creation
- [ ] Run `scripts/01-create-enterprise-app.sh` to create Enterprise Application.
- [ ] Verify Application ID is saved to `config.env`.
- [ ] Verify Service Principal ID is saved to `config.env`.

### 4.3. Azure SAML Configuration
- [ ] Run `scripts/02-configure-saml.sh` to configure basic SAML settings.
- [ ] Manually configure in Azure Portal:
    -   Navigate to Single sign-on > SAML
    -   Verify Basic SAML Configuration (auto-configured by script)
    -   Configure Attributes & Claims:
        -   Identifier (Entity ID): From `config.env`
        -   Reply URL (ACS URL): From `config.env`
        -   Name ID: user.mail (Email format)
        -   Additional claims: email, name, givenname, surname

### 4.4. Certificate Management
- [ ] Download Azure certificate from Portal.
- [ ] Save certificate to `azure-entra-setup/certificates/`.
- [ ] Extract certificate content (single line format).

### 4.5. Backend Configuration Sync
- [ ] Run `scripts/update-backend-env.sh` to sync config to backend.
- [ ] Verify backend `.env` is updated with:
    -   SP Entity ID, ACS URL, SLS URL
    -   IdP Entity ID, SSO URL, SLO URL
    -   Frontend URL
    -   JWT settings
- [ ] Manually add `IDP_X509_CERT` to backend `.env`.

### 4.6. User Assignment
- [ ] Assign users/groups to the application in Azure Portal.
- [ ] Update `ASSIGNED_USERS` in `config.env` for documentation.

### 4.7. Integration Testing
- [ ] Start backend and frontend servers.
- [ ] Test full flow: Login -> Azure -> ACS -> Frontend -> User Profile.
- [ ] Verify user attributes are correctly mapped.
- [ ] Test logout flow.

### 4.8. Environment Switching
- [ ] Document process for switching between dev and production.
- [ ] Update `config.env` with production URLs.
- [ ] Re-run `update-backend-env.sh` for production deployment.

---

## Phase 5: Documentation & Polish

### 5.1. Azure Setup Documentation
- [ ] Populate `azure-entra-setup/config/` with configuration templates.
- [ ] Create `config/README.md` documenting all parameters.
- [ ] Update scripts to use centralized configuration.
- [ ] Create `scripts/update-backend-env.sh` for config synchronization.
- [ ] Populate `azure-entra-setup/configuration/` with claim mappings.
- [ ] Create setup automation scripts in `scripts/`.
- [ ] Document configuration workflow in guides.

### 5.2. Final Review
- [ ] Verify error handling (e.g., failed SAML validation).
- [ ] Ensure secure flags on cookies.
- [ ] Finalize `README.md` in root.
