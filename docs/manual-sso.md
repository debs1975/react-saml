# Manual SAML SSO Setup in Azure Portal

This guide provides step-by-step instructions for manually creating and configuring an Enterprise Application with SAML Single Sign-On in Azure Portal.

## Prerequisites

- Azure account with appropriate permissions
- Access to Azure Portal (https://portal.azure.com)
- Application details from `azure-entra-setup/config/config.env`

## Configuration Values

Use these values from your configuration:

- **App Name:** `astra-saml-app-dev`
- **Application (Client) ID:** `018b4d6a-8933-4296-b629-60f568fd20a1`
- **Tenant ID:** `6b4b1216-b77f-4f81-badf-f0ffe794aef1`
- **Tenant Domain:** `astrapia.onmicrosoft.com`

---

## Step 1: Access Azure Portal

1. Navigate to https://portal.azure.com
2. Sign in with your Azure account

---

## Step 2: Navigate to Enterprise Applications

1. In the search bar at the top of the Azure Portal, type **"Enterprise applications"**
2. Click on **Enterprise applications** from the search results

---

## Step 3: Create New Application

1. Click the **+ New application** button at the top of the page
2. Click **+ Create your own application**
3. In the "Create your own application" dialog:
   - **Name:** Enter `astra-saml-app-dev`
   - Select the option: **"Integrate any other application you don't find in the gallery (Non-gallery)"**
   - Click **Create**
4. Wait for the application to be created (this may take a few seconds)

---

## Step 4: Set Up Single Sign-On

1. After the app is created, you'll be on the application's Overview page
2. In the left navigation menu, click **Single sign-on**
3. You'll see several SSO method options
4. Click on **SAML** to select SAML-based authentication

---

## Step 5: Configure Basic SAML Settings

1. In the SAML-based Sign-on page, find section **"1. Basic SAML Configuration"**
2. Click the **Edit** button (pencil icon) in the top-right corner of this section
3. Fill in the following fields:

   ### Identifier (Entity ID)
   ```
   api://018b4d6a-8933-4296-b629-60f568fd20a1
   ```
   
   > **Note:** Click "+ Add identifier" if you need to add this field
   
   ### Reply URL (Assertion Consumer Service URL)
   ```
   http://localhost:8000/saml/acs
   ```
   
   > **Note:** This is where Azure will send the SAML response after authentication
   
   ### Sign on URL (Optional)
   ```
   http://localhost:5173
   ```
   
   > **Note:** This is your React frontend URL
   
   ### Logout URL (Optional)
   ```
   http://localhost:8000/saml/logout
   ```
   
   > **Note:** This URL handles SAML logout requests

4. Click **Save** at the top of the section
5. Close the Basic SAML Configuration panel

---

## Step 6: Configure Attributes & Claims

1. Find section **"2. Attributes & Claims"**
2. Click the **Edit** button (pencil icon)

### 6.1 Configure Name ID (Unique User Identifier)

1. Click on the **Unique User Identifier (Name ID)** row
2. Configure the following:
   - **Name ID format:** Select `Email address` from dropdown
   - **Source:** Select `Attribute`
   - **Source attribute:** Select or type `user.mail`
3. Click **Save**
4. Return to the Attributes & Claims page

### 6.2 Add Additional Claims

For each claim below, click **+ Add new claim** and fill in the details:

#### Claim 1: Email Address
- **Name:** `emailaddress`
- **Namespace:** `http://schemas.xmlsoap.org/ws/2005/05/identity/claims`
- **Source:** `Attribute`
- **Source attribute:** `user.mail`
- Click **Save**

#### Claim 2: Display Name
- **Name:** `name`
- **Namespace:** `http://schemas.xmlsoap.org/ws/2005/05/identity/claims`
- **Source:** `Attribute`
- **Source attribute:** `user.displayname`
- Click **Save**

#### Claim 3: First Name (Given Name)
- **Name:** `givenname`
- **Namespace:** `http://schemas.xmlsoap.org/ws/2005/05/identity/claims`
- **Source:** `Attribute`
- **Source attribute:** `user.givenname`
- Click **Save**

#### Claim 4: Last Name (Surname)
- **Name:** `surname`
- **Namespace:** `http://schemas.xmlsoap.org/ws/2005/05/identity/claims`
- **Source:** `Attribute`
- **Source attribute:** `user.surname`
- Click **Save**

### 6.3 Optional: Add Microsoft Object Identifier
- **Name:** `objectidentifier`
- **Namespace:** `http://schemas.microsoft.com/identity/claims`
- **Source:** `Attribute`
- **Source attribute:** `user.objectid`
- Click **Save**

---

## Step 7: Download SAML Signing Certificate

1. Scroll down to section **"3. SAML Signing Certificate"**
2. Find the row labeled **Certificate (Base64)**
3. Click the **Download** link next to it
4. Save the certificate file (it will be named something like `astra-saml-app-dev.cer`)
5. **Keep this file safe** - you'll need it for backend configuration

---

## Step 8: Note Identity Provider URLs

1. Scroll down to section **"4. Set up astra-saml-app-dev"**
2. You'll see several URLs. Copy these for your reference:
   - **Login URL:** The endpoint where authentication requests are sent
   - **Azure AD Identifier:** The unique identifier for your Azure AD tenant
   - **Logout URL:** The endpoint for logout requests

> **Note:** These URLs are automatically configured and will be available in the SAML metadata

---

## Step 9: Assign Users to the Application

1. In the left navigation menu, click **Users and groups**
2. Click **+ Add user/group** at the top
3. Under "Users":
   - Click **None Selected**
   - Search for your user account
   - Select your user
   - Click **Select** at the bottom
4. Click **Assign** to complete the assignment

> **Important:** Users must be assigned to the application before they can authenticate via SAML

---

## Step 10: Configure Backend with Certificate

After downloading the certificate in Step 7:

1. Open the downloaded `.cer` file in a text editor (VS Code, Notepad, etc.)
2. Copy the **entire content** including the BEGIN and END lines:
   ```
   -----BEGIN CERTIFICATE-----
   MIIDdzCCAl+gAwIBAgIE...
   (multiple lines of certificate data)
   ...
   -----END CERTIFICATE-----
   ```
3. This content will be added to your `backend/.env` file as the `IDP_X509_CERT` variable

### Backend Environment Configuration

The certificate content should be added to `backend/.env` in this format:

```bash
IDP_X509_CERT="-----BEGIN CERTIFICATE-----
MIIDdzCCAl+gAwIBAgIE...
(certificate content here)
...
-----END CERTIFICATE-----"
```

You can use the automated script to do this:
```bash
cd azure-entra-setup/scripts
./04-update-backend-env.sh
```

Then manually paste the certificate content when prompted, or edit `backend/.env` directly.

---

## Step 11: Test the Configuration (Optional)

1. Return to the **Single sign-on** page
2. At the bottom of the page, you'll see a **Test** section
3. Click **Test** button
4. Click **Test sign in**
5. A new browser window will open to test the SAML authentication flow
6. Sign in with your assigned user account
7. Verify that authentication completes successfully

---

## Verification Checklist

After completing all steps, verify:

- ✅ Enterprise Application created with name `astra-saml-app-dev`
- ✅ SAML SSO method selected and configured
- ✅ Entity ID set to `api://018b4d6a-8933-4296-b629-60f568fd20a1`
- ✅ Reply URL set to `http://localhost:8000/saml/acs`
- ✅ Sign-on URL set to `http://localhost:5173`
- ✅ Logout URL set to `http://localhost:8000/saml/logout`
- ✅ Name ID configured as Email address format with source `user.mail`
- ✅ All 4 required claims added (emailaddress, name, givenname, surname)
- ✅ SAML certificate downloaded
- ✅ At least one user assigned to the application
- ✅ Certificate content copied to backend configuration

---

## Troubleshooting

### Application not visible in Enterprise Applications

If you created the app but can't find it:

1. Go to **Azure Entra ID** → **App registrations**
2. Search for `astra-saml-app-dev`
3. Click on it
4. In the Overview page, look for "Managed application in local directory"
5. Click the link - this will take you to the Enterprise Application

### SSO Option Not Visible

If Single sign-on option is not showing:

1. Ensure the app is in **Enterprise applications** (not just App registrations)
2. Check that SAML SSO mode is enabled:
   ```bash
   az ad sp show --id 018b4d6a-8933-4296-b629-60f568fd20a1 --query preferredSingleSignOnMode
   ```
3. If it returns `null`, enable it:
   ```bash
   az ad sp update --id <service-principal-object-id> --set preferredSingleSignOnMode=saml
   ```

### Certificate Issues

If you're having trouble with the certificate:

- Ensure you downloaded **Certificate (Base64)** format, not other formats
- Verify the certificate includes the BEGIN and END marker lines
- Check that there are no extra spaces or line breaks when copying
- The certificate should be one continuous block of base64-encoded text

### User Cannot Authenticate

If a user gets an error during authentication:

1. Verify the user is assigned to the application (Step 9)
2. Check that the user has a valid email address in Azure AD
3. Verify the Reply URL matches exactly (including http:// and port)
4. Ensure the backend application is running on the correct port

---

## Next Steps

After completing this manual setup:

1. **Update Backend Configuration:**
   ```bash
   cd azure-entra-setup/scripts
   ./04-update-backend-env.sh
   ```

2. **Start Backend Server:**
   ```bash
   cd backend
   uvicorn app.main:app --reload
   ```

3. **Start Frontend Application:**
   ```bash
   cd frontend
   npm run dev
   ```

4. **Test SAML Login:**
   - Navigate to `http://localhost:5173`
   - Click the "Login with SAML" button
   - Verify authentication flow completes successfully

---

## Additional Resources

- [Azure SAML Documentation](https://learn.microsoft.com/en-us/azure/active-directory/manage-apps/configure-saml-single-sign-on)
- [SAML 2.0 Protocol Specification](https://docs.oasis-open.org/security/saml/v2.0/)
- Project Documentation: `azure-entra-setup/README.md`
- Configuration Reference: `azure-entra-setup/config/config.env`

---

## Support

If you encounter issues not covered in this guide:

1. Check the Azure Portal for error messages
2. Review the backend application logs
3. Verify all configuration values match between Azure and your local config
4. Consult the automated setup scripts in `azure-entra-setup/scripts/` for reference
