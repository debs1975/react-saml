# Azure Entra ID SAML Setup Guide

This guide walks you through configuring Azure Entra ID (formerly Azure Active Directory) as a SAML Identity Provider for your application.

## Prerequisites

- Azure subscription
- Global Administrator or Application Administrator role in Azure Entra ID
- Service Provider (SP) metadata endpoint accessible: `http://localhost:8000/saml/metadata`

## Step 1: Create Enterprise Application

1. Sign in to the [Azure Portal](https://portal.azure.com)
2. Navigate to **Azure Entra ID** > **Enterprise applications**
3. Click **+ New application**
4. Click **+ Create your own application**
5. Enter application name: `SAML Authentication App`
6. Select **Integrate any other application you don't find in the gallery (Non-gallery)**
7. Click **Create**

## Step 2: Configure SAML

1. In the Enterprise Application, go to **Single sign-on** from the left menu
2. Select **SAML** as the single sign-on method

### 2.1 Basic SAML Configuration

Click **Edit** on the Basic SAML Configuration section:

- **Identifier (Entity ID)**: `http://localhost:8000/saml/metadata`
- **Reply URL (Assertion Consumer Service URL)**: `http://localhost:8000/saml/acs`
- **Sign on URL** (optional): `http://localhost:8000/saml/login`
- **Logout URL** (optional): `http://localhost:8000/saml/logout`

Click **Save**

### 2.2 Attributes & Claims

Click **Edit** on the Attributes & Claims section:

**Required Claims:**
1. **Unique User Identifier (Name ID)**
   - Format: Email address
   - Source attribute: `user.mail`

**Additional Claims:**
1. **Email**
   - Namespace: `http://schemas.xmlsoap.org/ws/2005/05/identity/claims`
   - Name: `emailaddress`
   - Source attribute: `user.mail`

2. **Display Name**
   - Namespace: `http://schemas.xmlsoap.org/ws/2005/05/identity/claims`
   - Name: `name`
   - Source attribute: `user.displayname`

3. **Given Name** (Optional)
   - Namespace: `http://schemas.xmlsoap.org/ws/2005/05/identity/claims`
   - Name: `givenname`
   - Source attribute: `user.givenname`

4. **Surname** (Optional)
   - Namespace: `http://schemas.xmlsoap.org/ws/2005/05/identity/claims`
   - Name: `surname`
   - Source attribute: `user.surname`

Click **Save**

### 2.3 SAML Certificates

1. In the **SAML Certificates** section, download **Certificate (Base64)**
2. Copy the certificate content
3. Paste it into your backend `.env` file as `IDP_X509_CERT`

### 2.4 Setup Application

In the **Set up Application** section, copy the following values:

- **Login URL**: Copy to `IDP_SSO_URL` in `.env`
- **Azure AD Identifier**: Copy to `IDP_ENTITY_ID` in `.env`
- **Logout URL**: Copy to `IDP_SLO_URL` in `.env`

## Step 3: Assign Users

1. Go to **Users and groups** from the left menu
2. Click **+ Add user/group**
3. Select users or groups who should have access
4. Click **Assign**

## Step 4: Update Backend Configuration

Edit `backend/.env`:

```env
# Replace with your actual tenant ID (found in Azure AD Identifier)
IDP_ENTITY_ID=https://sts.windows.net/<TENANT_ID>/
IDP_SSO_URL=https://login.microsoftonline.com/<TENANT_ID>/saml2
IDP_SLO_URL=https://login.microsoftonline.com/<TENANT_ID>/saml2

# Paste the downloaded certificate (remove line breaks, keep as single line)
IDP_X509_CERT=MIIDPjCCAi...
```

## Step 5: Test the Integration

1. Start your backend server:
   ```bash
   cd backend
   uvicorn app.main:app --reload
   ```

2. Start your frontend server:
   ```bash
   cd frontend
   npm run dev
   ```

3. Navigate to `http://localhost:5173`
4. Click "Login with SSO"
5. You should be redirected to Azure sign-in page
6. Sign in with an assigned user
7. After successful authentication, you should be redirected back to the application

## Production Deployment

For production deployment:

1. Update all URLs to use `https://` instead of `http://`
2. Replace `localhost` with your actual domain
3. Update the configuration in both Azure Portal and your `.env` file
4. Ensure SSL certificates are properly configured
5. Consider using Azure Key Vault for storing secrets

## Troubleshooting

If you encounter issues, refer to the [Troubleshooting Guide](troubleshooting.md).

## Additional Resources

- [Azure Entra ID SAML Documentation](https://learn.microsoft.com/en-us/azure/active-directory/manage-apps/configure-saml-single-sign-on)
- [SAML 2.0 Protocol](https://docs.oasis-open.org/security/saml/v2.0/)
