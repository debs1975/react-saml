#!/bin/bash

# Activate virtual environment
source venv/bin/activate

# Start FastAPI with HTTPS using Uvicorn
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000 \
  --ssl-keyfile=./certs/localhost-key.pem \
  --ssl-certfile=./certs/localhost-cert.pem
