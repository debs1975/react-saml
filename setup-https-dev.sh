#!/bin/bash

echo "=== Setting up HTTPS for Local Development ==="

# Create certs directory if it doesn't exist
mkdir -p backend/certs
mkdir -p frontend/certs

# Generate self-signed certificate for backend
openssl req -x509 -newkey rsa:4096 -keyout backend/certs/localhost-key.pem -out backend/certs/localhost-cert.pem -days 365 -nodes -subj "/C=US/ST=State/L=City/O=Dev/CN=localhost"

# Copy for frontend
cp backend/certs/localhost-cert.pem frontend/certs/
cp backend/certs/localhost-key.pem frontend/certs/

echo ""
echo "✅ SSL certificates generated in backend/certs/ and frontend/certs/"
echo ""
echo "Next steps:"
echo "1. Configure Azure Portal with HTTPS URLs"
echo "2. Update backend to use HTTPS"
echo "3. Update frontend Vite config for HTTPS"
echo ""
