# SAML Authentication Backend

FastAPI backend implementing SAML 2.0 Service Provider functionality.

## Setup

### 1. Install Dependencies
```bash
pip install -r requirements.txt
```

### 2. Generate Certificates
```bash
openssl req -new -x509 -days 3652 -nodes -out certs/sp.crt -keyout certs/sp.key
```

### 3. Configure Environment
Copy `.env.example` to `.env` and update with your IdP details:
```bash
cp .env.example .env
```

### 4. Run Development Server
```bash
uvicorn app.main:app --reload --port 8000
```

## API Endpoints

- `GET /saml/metadata` - SP Metadata XML
- `GET /saml/login` - Initiate SAML authentication
- `POST /saml/acs` - Assertion Consumer Service
- `GET /saml/logout` - Single Logout
- `GET /api/user` - Get authenticated user info
- `GET /api/protected` - Protected resource example

## Directory Structure

```
backend/
├── app/
│   ├── __init__.py
│   ├── main.py              # FastAPI application entry point
│   ├── config.py            # Configuration management
│   ├── saml/                # SAML authentication module
│   │   ├── __init__.py
│   │   ├── routes.py        # SAML endpoints
│   │   ├── settings.py      # SAML configuration
│   │   └── utils.py         # SAML helper functions
│   ├── auth/                # Session & authentication
│   │   ├── __init__.py
│   │   ├── session.py       # JWT/session management
│   │   └── middleware.py    # Auth middleware
│   └── api/                 # Business logic endpoints
│       ├── __init__.py
│       └── routes.py        # API routes
├── certs/                   # SAML certificates
│   ├── sp.crt
│   └── sp.key
├── requirements.txt
├── .env
└── README.md
```
