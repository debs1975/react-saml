# System Design Document: React + FastAPI SAML Authentication

## 1. Introduction
This document outlines the design for a full-stack application implementing SAML 2.0 authentication using a React frontend and a FastAPI backend. The system serves as a Service Provider (SP) integrating with an Identity Provider (IdP) like Azure Entra ID.

## 2. System Architecture

### High-Level Overview
The application follows a decoupled architecture:
- **Frontend**: A React Single Page Application (SPA) handling user interface and client-side routing.
- **Backend**: A Python FastAPI service acting as the SAML Service Provider and API server.
- **Identity Provider (IdP)**: External service (e.g., Azure Entra ID) handling user authentication.

### Authentication Flow (SP-Initiated)
1.  **Initiation**: User clicks "Login" on the Frontend.
2.  **Redirect**: Frontend redirects user to Backend endpoint `/saml/login`.
3.  **SAML Request**: Backend generates a SAML AuthNRequest and redirects the user's browser to the IdP's Single Sign-On (SSO) URL.
4.  **Authentication**: User authenticates with the IdP (enters credentials).
5.  **SAML Response**: IdP generates a SAML Response (Assertion) and posts it to the Backend's Assertion Consumer Service (ACS) endpoint `/saml/acs`.
6.  **Validation**: Backend validates the SAML Response (signature, audience, conditions) using `python3-saml`.
7.  **Session Creation**: Upon successful validation, Backend creates a local session (JWT or Secure Cookie) containing user attributes.
8.  **Completion**: Backend redirects user back to the Frontend (e.g., `/auth/callback` or dashboard) with session artifacts.
9.  **Access**: Frontend uses the session artifact to make authenticated API calls.

## 3. Backend Design (FastAPI)

### Tech Stack
-   **Framework**: FastAPI
-   **SAML Library**: `python3-saml`
-   **Server**: Uvicorn
-   **Python Version**: 3.9+

### Module Structure
-   `app.saml`: Handles all SAML-specific logic (metadata generation, request creation, response processing).
-   `app.auth`: Manages application sessions and middleware for route protection.
-   `app.api`: Contains business logic endpoints.

### API Endpoints

| Method | Endpoint | Description | Auth Required |
| :--- | :--- | :--- | :--- |
| `GET` | `/saml/metadata` | Returns SP Metadata XML for IdP configuration. | No |
| `GET` | `/saml/login` | Initiates SAML flow, redirects to IdP. | No |
| `POST` | `/saml/acs` | Processes SAML Response from IdP. Sets session. | No |
| `GET` | `/saml/logout` | Initiates Single Logout (SLO). | Yes |
| `GET` | `/api/user` | Returns current authenticated user details. | Yes |
| `GET` | `/api/protected` | Example protected resource. | Yes |

### Session Management
-   **Mechanism**: Secure, HttpOnly cookies or JWT passed in Authorization header.
-   **Content**: User identity (NameID), attributes (email, roles), and expiration.
-   **Security**:
    -   `SameSite=Lax` or `Strict`
    -   `Secure=True` (HTTPS only)
    -   `HttpOnly=True` (Prevent XSS access)

## 4. Frontend Design (React)

### Tech Stack
-   **Library**: React 18+
-   **Routing**: React Router
-   **HTTP Client**: Axios or Fetch

### Component Structure
-   `LoginPage`: Landing page with "Login with SSO" button.
-   `AuthCallback`: Route handling the redirect back from the backend after successful login. Verifies session status.
-   `ProtectedRoute`: Higher-Order Component (HOC) or wrapper to protect routes requiring authentication.
-   `UserProfile`: Displays user data retrieved from `/api/user`.
-   `AuthContext`: React Context provider managing global authentication state (`isAuthenticated`, `user`, `loading`).

### State Management
-   **AuthContext**: Stores the current user object and authentication status.
-   **Persistence**: Checks for existing session (via API call to `/api/user`) on application load.

## 5. Configuration & Security

### Configuration Files
-   **Backend**: `.env` file for secrets, IdP URLs, and certificate paths. `saml/settings.py` for mapping env vars to `python3-saml` config format.
-   **Frontend**: `.env` for API base URL.
-   **Azure Setup**: 
    -   **Centralized Config**: `azure-entra-setup/config/config.env` - Single source of truth for all Azure and SAML configuration
    -   **Configuration Propagation**: Scripts automatically sync config to backend `.env` and other components
    -   **Claim Mappings**: JSON files in `azure-entra-setup/configuration/` for claim and attribute mappings

### Centralized Configuration Management
The `azure-entra-setup/config/config.env` file serves as the central configuration hub:
-   **Azure Tenant Settings**: Tenant ID, domain, application IDs
-   **Environment Management**: Automatic switching between dev/prod URLs
-   **SAML Endpoints**: Auto-constructed from base URLs
-   **Security Settings**: JWT configuration, secrets management
-   **Script Integration**: All setup scripts load and use centralized config
-   **Synchronization**: `update-backend-env.sh` syncs config to backend `.env`

### Certificates
-   **SP Private Key (`sp.key`)**: Used to sign SAML requests (if required) and decrypt assertions.
-   **SP Public Cert (`sp.crt`)**: Included in SP metadata for the IdP.
-   **IdP Public Cert**: Used to validate IdP signatures.

### Security Measures
-   **CSRF Protection**: Implement CSRF tokens for state-changing requests.
-   **Input Validation**: Validate all SAML attributes and API inputs.
-   **HTTPS**: Enforced in production for secure cookie transmission.

## 6. Directory Structure
(As defined in requirements)

```text
backend/
├── app/
│   ├── saml/
│   ├── auth/
│   └── api/
├── certs/
└── ...

frontend/
├── src/
│   ├── components/
│   ├── context/
│   └── services/
└── ...

azure-entra-setup/
├── config/                  # Centralized configuration
│   ├── config.env          # Main configuration file
│   ├── config.env.example  # Configuration template
│   └── README.md
├── configuration/          # SAML mappings
├── scripts/               # Automated setup scripts
├── certificates/          # IdP certificates
└── docs/                 # Setup guides
```
