#!/bin/bash

echo "=== Add SAML Certificate to Backend ==="
echo ""
echo "Please paste the SAML certificate content below."
echo "Include the -----BEGIN CERTIFICATE----- and -----END CERTIFICATE----- lines."
echo "Press Ctrl+D when done."
echo ""

cert_content=$(cat)

if [ -z "$cert_content" ]; then
    echo "Error: No certificate content provided"
    exit 1
fi

# Escape special characters for sed
cert_escaped=$(echo "$cert_content" | sed 's/[&/\]/\\&/g' | tr '\n' '|')

# Update backend .env
sed -i.bak "s|IDP_X509_CERT=.*|IDP_X509_CERT=\"${cert_content}\"|" backend/.env

echo ""
echo "✅ Certificate added to backend/.env"
echo ""
