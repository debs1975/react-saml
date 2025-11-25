# 🚀 SAML Application Setup Complete!

## ✅ What's Been Configured

- **Enterprise Application:** astra-saml-app-dev
- **App ID:** 13586c4b-f7f0-4acc-a702-74c7e8381751
- **SAML SSO:** Enabled and configured
- **Certificate:** Downloaded and added to backend
- **HTTPS:** SSL certificates generated for local development

## 📋 Current Status

✅ Backend: Ready (Python virtual environment configured)
⚠️ Frontend: Requires Node.js upgrade (currently 18.20.8, need 20.19+ or 22.12+)

---

## 🔧 Required: Upgrade Node.js

The frontend requires Node.js 20.19+ or 22.12+

### Option 1: Using Homebrew
```bash
brew install node@20
brew unlink node@18
brew link node@20
```

### Option 2: Using nvm (if installed)
```bash
nvm install 20
nvm use 20
```

### Verify Installation
```bash
node --version  # Should show v20.x or v22.x
```

---

## 🚀 Starting the Application

### Terminal 1: Backend Server

```bash
cd backend
source venv/bin/activate
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000 \
  --ssl-keyfile=./certs/localhost-key.pem \
  --ssl-certfile=./certs/localhost-cert.pem
```

**Backend will be running at:** `https://localhost:8000`

### Terminal 2: Frontend Server

```bash
cd frontend
npm run dev
```

**Frontend will be running at:** `https://localhost:5173`

---

## 🔐 Azure Portal Configuration Summary

Your Enterprise Application is configured with:

**Basic SAML Configuration:**
- **Identifier (Entity ID):** `https://localhost:8000/saml/metadata`
- **Reply URL:** `https://localhost:8000/saml/acs`
- **Logout URL:** `https://localhost:8000/saml/logout`

**Attributes & Claims:**
- Name ID: `user.mail` (Email format)
- emailaddress: `user.mail`
- name: `user.displayname`
- givenname: `user.givenname`
- surname: `user.surname`

**Certificate:**
- Downloaded and configured in `backend/.env`
- Valid until: November 25, 2028

---

## 🧪 Testing SAML Login

1. **Open your browser:** Navigate to `https://localhost:5173`
   
2. **Accept SSL warnings:** Click "Advanced" → "Proceed to localhost" (self-signed certificates)

3. **Click "Login with SAML"** button

4. **Authenticate:** You'll be redirected to Microsoft login page

5. **Success:** After authentication, you'll be redirected back to your app

---

## 🗂️ Important Files

### Configuration Files
- `azure-entra-setup/config/config.env` - Azure configuration
- `azure-entra-setup/config/azure-infra.json` - Infrastructure tracking
- `backend/.env` - Backend environment (includes certificate)

### SSL Certificates
- `backend/certs/localhost-cert.pem` - SSL certificate
- `backend/certs/localhost-key.pem` - SSL private key
- `azure-entra-setup/certificates/astra-saml-app-dev.cer` - IdP certificate

### Documentation
- `docs/manual-sso.md` - Manual setup guide for Azure Portal
- `azure-entra-setup/README.md` - Setup scripts documentation

---

## 🐛 Troubleshooting

### Backend Issues

**Issue:** Module not found errors
```bash
cd backend
source venv/bin/activate
pip install -r requirements.txt
```

**Issue:** Port already in use
```bash
lsof -ti:8000 | xargs kill -9
```

### Frontend Issues

**Issue:** Node.js version error
- Upgrade to Node.js 20+ (see instructions above)

**Issue:** CORS errors
- Verify backend `.env` has `CORS_ORIGINS=https://localhost:5173`
- Restart backend server

### SAML Issues

**Issue:** Certificate errors
- Verify certificate in `backend/.env` includes BEGIN/END lines
- Check certificate hasn't expired

**Issue:** 401 Unauthorized
- Verify user is assigned to Enterprise Application in Azure Portal
- Check claims configuration matches documentation

**Issue:** Redirect URI mismatch
- Verify Azure Portal Reply URL: `https://localhost:8000/saml/acs`
- Must match exactly (including https://)

---

## 📞 Next Steps After Setup

1. ✅ Upgrade Node.js to version 20+
2. ✅ Start both backend and frontend servers
3. ✅ Test SAML login flow
4. ✅ Assign additional users in Azure Portal (if needed)
5. ✅ Review and customize claims mapping
6. ✅ Plan for production deployment

---

## 🔄 Restarting from Scratch

If you need to recreate the setup:

```bash
cd azure-entra-setup/scripts
./01-create-enterprise-app.sh
./02-configure-saml.sh
./03-setup-claims.sh  # Manual Portal steps
./04-update-backend-env.sh
```

---

## 📚 Additional Resources

- **Azure SAML Docs:** https://learn.microsoft.com/en-us/azure/active-directory/manage-apps/configure-saml-single-sign-on
- **python3-saml Library:** https://github.com/SAML-Toolkits/python3-saml
- **FastAPI Docs:** https://fastapi.tiangolo.com/

---

**🎉 Your SAML SSO setup is complete! Upgrade Node.js and you're ready to test.**
