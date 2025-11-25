# Troubleshooting Guide

Common issues and solutions for SAML authentication with Azure Entra ID.

## Issue 1: "Authentication failed" after Azure login

**Symptoms:**
- Redirected to Azure successfully
- Enter credentials
- Redirected back but see "Authentication failed" error

**Possible Causes & Solutions:**

### Certificate Mismatch
- **Cause**: IdP certificate in `.env` doesn't match Azure certificate
- **Solution**: 
  1. Download fresh certificate from Azure Portal
  2. Update `IDP_X509_CERT` in `.env`
  3. Remove line breaks from certificate (should be single line)
  4. Restart backend server

### Incorrect URLs
- **Cause**: Reply URL mismatch between Azure and backend
- **Solution**:
  1. Verify Azure Reply URL: `http://localhost:8000/saml/acs`
  2. Verify backend `SP_ACS_URL` matches
  3. Check for http vs https mismatch

### SAML Response Validation Failure
- **Cause**: Signature validation or audience mismatch
- **Solution**:
  1. Check backend logs for specific error
  2. Enable debug mode: Set `DEBUG=True` in `.env`
  3. Check SAML response for errors

## Issue 2: "Not authenticated" error

**Symptoms:**
- Redirected to Azure
- Login successful
- Backend returns "Not authenticated"

**Solutions:**

1. Check SAML attributes are being sent:
   - Azure Portal > Enterprise App > Single sign-on
   - Verify Attributes & Claims are configured
   - Ensure Name ID is set to email format

2. Verify backend is processing attributes:
   - Check `backend/app/saml/routes.py`
   - Add logging to see received attributes
   - Verify attribute mapping matches Azure claims

## Issue 3: CORS errors in browser console

**Symptoms:**
```
Access to XMLHttpRequest has been blocked by CORS policy
```

**Solution:**

1. Verify backend CORS settings in `.env`:
   ```env
   CORS_ORIGINS=http://localhost:5173
   ```

2. Check `backend/app/main.py` CORS middleware configuration

3. Restart backend server after changes

## Issue 4: 401 Unauthorized on API calls

**Symptoms:**
- Login successful
- Profile page loads but shows no data
- API calls return 401

**Solutions:**

1. **Check token in local storage:**
   - Open Developer Tools > Application > Local Storage
   - Verify `auth_token` exists
   - Decode token at jwt.io to check validity

2. **Verify Authorization header:**
   - Network tab > Check API request headers
   - Should have: `Authorization: Bearer <token>`

3. **Check JWT secret:**
   - Backend `JWT_SECRET_KEY` must be set
   - Should be a strong, random string

## Issue 5: Cannot access metadata endpoint

**Symptoms:**
```
curl http://localhost:8000/saml/metadata
Connection refused
```

**Solutions:**

1. Verify backend is running:
   ```bash
   cd backend
   uvicorn app.main:app --reload
   ```

2. Check port 8000 is not in use:
   ```bash
   lsof -i :8000
   ```

3. Verify python dependencies installed:
   ```bash
   pip install -r requirements.txt
   ```

## Issue 6: Certificate errors

**Symptoms:**
- "Certificate verification failed"
- "Invalid signature"

**Solutions:**

1. **Generate new certificates:**
   ```bash
   cd backend/certs
   openssl req -new -x509 -days 3652 -nodes -out sp.crt -keyout sp.key
   ```

2. **Upload new SP certificate to Azure:**
   - Azure Portal > Enterprise App > Single sign-on
   - If using signed requests, upload sp.crt

3. **Download fresh IdP certificate from Azure**

## Issue 7: Redirect loop

**Symptoms:**
- Continuously redirected between login and callback

**Solutions:**

1. Check frontend routing configuration
2. Verify AuthContext is properly handling token
3. Clear browser cache and local storage
4. Check for JavaScript errors in console

## Issue 8: User attributes missing

**Symptoms:**
- Login successful
- Profile shows "N/A" for user data

**Solutions:**

1. **Check Azure claim configuration:**
   - Ensure claims are configured in Azure Portal
   - Verify source attributes exist for the user

2. **Check attribute mapping in backend:**
   - `backend/app/saml/routes.py` line ~95
   - Update attribute names to match Azure claims
   - Common Azure claim URIs:
     ```
     http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress
     http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name
     ```

## Issue 9: Frontend not loading

**Symptoms:**
- `npm run dev` fails
- Blank page

**Solutions:**

1. **Check Node version:**
   ```bash
   node --version
   # Should be 18+ for Vite 5
   ```

2. **Reinstall dependencies:**
   ```bash
   cd frontend
   rm -rf node_modules package-lock.json
   npm install
   ```

3. **Check for errors in browser console**

## Issue 10: IdP-initiated login not working

**Symptoms:**
- SP-initiated (clicking login button) works
- Starting from Azure portal doesn't work

**Solutions:**

This implementation uses SP-initiated flow. To support IdP-initiated:

1. Add RelayState handling in `/saml/acs` endpoint
2. Configure Azure to send RelayState
3. Update redirect logic to use RelayState value

## Debugging Tips

### Enable Debug Mode

Backend `.env`:
```env
DEBUG=True
```

### Check Backend Logs

```bash
# Run with verbose logging
uvicorn app.main:app --reload --log-level debug
```

### Inspect SAML Response

Use browser developer tools:
1. Network tab
2. Find POST to `/saml/acs`
3. Check Form Data > SAMLResponse
4. Decode Base64 and inspect XML

### Test with SAML Tracer

Install SAML-tracer browser extension to inspect SAML messages.

## Getting Help

If issues persist:

1. Check backend logs for specific error messages
2. Verify all configuration matches setup guide
3. Test with a fresh user account
4. Review Azure Entra ID sign-in logs
5. Check [Azure SAML documentation](https://learn.microsoft.com/en-us/azure/active-directory/manage-apps/debug-saml-sso-issues)

## Common Configuration Mistakes

| Issue | Mistake | Solution |
|-------|---------|----------|
| 401 errors | Wrong JWT secret | Set strong JWT_SECRET_KEY |
| CORS errors | Missing frontend URL | Add to CORS_ORIGINS |
| Login fails | Wrong tenant ID | Verify IDP_ENTITY_ID |
| No attributes | Claims not configured | Configure in Azure Portal |
| Certificate errors | Expired certificate | Generate new certificates |
