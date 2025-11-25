# Certificate Storage

This directory is for storing the Azure Entra ID signing certificate.

## How to get the certificate

1. Sign in to [Azure Portal](https://portal.azure.com)
2. Navigate to **Azure Entra ID** > **Enterprise applications**
3. Select your SAML application
4. Go to **Single sign-on**
5. In the **SAML Certificates** section, click **Download** next to **Certificate (Base64)**
6. Save the downloaded certificate as `entra-signing.cer` in this directory

## Using the certificate

The certificate content needs to be copied to your backend `.env` file:

1. Open the downloaded `entra-signing.cer` file
2. Copy the entire content (including BEGIN and END lines)
3. Remove all line breaks to make it a single line
4. Paste into `backend/.env` as the value for `IDP_X509_CERT`

Example:
```env
IDP_X509_CERT=MIIDPjCCAiagAwIBAgIQVAbCDE...rest-of-certificate...==
```

## Security Note

**Do not commit certificates to version control in production environments.**

For production:
- Use Azure Key Vault or similar secret management
- Add `*.cer` and `*.pem` to `.gitignore`
- Rotate certificates regularly
