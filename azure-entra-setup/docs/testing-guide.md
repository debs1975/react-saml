# Testing Guide

This guide provides steps to test your SAML integration with Azure Entra ID.

## Pre-Testing Checklist

- [ ] Backend server is running on port 8000
- [ ] Frontend server is running on port 5173
- [ ] Azure Enterprise Application is created and configured
- [ ] At least one user is assigned to the application
- [ ] Backend `.env` file has correct IdP configuration
- [ ] SAML certificates are generated in `backend/certs/`

## Test 1: SP Metadata Endpoint

Test that the Service Provider metadata is accessible:

```bash
curl http://localhost:8000/saml/metadata
```

**Expected Result:** XML metadata response containing SP configuration

## Test 2: Health Check

Verify the backend is running:

```bash
curl http://localhost:8000/health
```

**Expected Result:** `{"status": "healthy"}`

## Test 3: SAML Login Flow

1. Open browser and navigate to: `http://localhost:5173`
2. Click "Login with SSO" button
3. You should be redirected to Azure sign-in page
4. Sign in with a test user that has been assigned to the application
5. After successful authentication, you should be redirected to the profile page
6. Verify user information is displayed correctly

**Expected Result:** User is authenticated and sees their profile information

## Test 4: Protected API Access

After successful login, the frontend should be able to access protected endpoints.

Open browser developer tools and check the Network tab for:

```
GET /api/user - Should return 200 with user data
GET /api/protected - Should return 200 with protected resource
```

## Test 5: Token Validation

1. Log in successfully
2. Open browser developer tools > Application > Local Storage
3. Verify `auth_token` is stored
4. Copy the token value
5. Decode the JWT at [jwt.io](https://jwt.io)
6. Verify the token contains correct user data and expiration

## Test 6: Logout Flow

1. While logged in, click the "Logout" button
2. You should be redirected to Azure logout page
3. After logout, verify:
   - Token is removed from local storage
   - Attempting to access `/profile` redirects to `/login`
   - API calls without token return 401

## Test 7: Session Expiration

1. Log in successfully
2. Wait for token expiration (default: 60 minutes) OR manually change the JWT expiration in `.env` to 1 minute for faster testing
3. Try to access a protected resource
4. Should automatically redirect to login page

## Test 8: Unauthorized Access

1. Without logging in, try to access: `http://localhost:5173/profile`
2. Should be redirected to login page

## Test 9: Invalid Token

1. Open browser developer tools
2. Manually modify the `auth_token` in local storage
3. Try to access the profile page
4. Should be redirected to login page

## Testing with Multiple Users

1. Assign multiple users to the application in Azure Portal
2. Test login with different users
3. Verify each user sees their own information

## Testing Claims/Attributes

1. Log in successfully
2. Go to profile page
3. Check the "SAML Attributes" section
4. Verify all configured claims are present:
   - Email address
   - Display name
   - Given name
   - Surname

## Automated Testing (Optional)

You can create automated tests using tools like:

- **Pytest** for backend API testing
- **Cypress** or **Playwright** for frontend E2E testing

Example pytest test for metadata endpoint:

```python
def test_saml_metadata():
    response = client.get("/saml/metadata")
    assert response.status_code == 200
    assert "EntityDescriptor" in response.text
```

## Common Issues

If tests fail, check the [Troubleshooting Guide](troubleshooting.md) for solutions.

## Test Results Documentation

Keep a log of test results:

| Test | Status | Date | Notes |
|------|--------|------|-------|
| SP Metadata | ✅ Pass | YYYY-MM-DD | |
| Login Flow | ✅ Pass | YYYY-MM-DD | |
| Protected API | ✅ Pass | YYYY-MM-DD | |
| Logout | ✅ Pass | YYYY-MM-DD | |

## Next Steps

After successful testing:

1. Review security configurations
2. Prepare for production deployment
3. Set up monitoring and logging
4. Document any customizations
