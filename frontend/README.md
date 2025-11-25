# React + SAML Frontend

React SPA implementing SAML authentication flow with FastAPI backend.

## Setup

### 1. Install Dependencies
```bash
npm install
```

### 2. Configure Environment
Copy `.env.example` to `.env`:
```bash
cp .env.example .env
```

### 3. Run Development Server
```bash
npm run dev
```

## Project Structure

```
frontend/
├── src/
│   ├── components/          # React components
│   │   ├── LoginPage.jsx
│   │   ├── AuthCallback.jsx
│   │   ├── ProtectedRoute.jsx
│   │   ├── UserProfile.jsx
│   │   └── LogoutButton.jsx
│   ├── context/             # React Context
│   │   └── AuthContext.jsx
│   ├── services/            # API integration
│   │   └── api.js
│   ├── App.jsx              # Main app component
│   └── main.jsx             # Entry point
├── package.json
├── .env
└── README.md
```

## Features

- SAML 2.0 authentication flow
- Protected routes
- User profile display
- Session management
- API integration with JWT/cookies
