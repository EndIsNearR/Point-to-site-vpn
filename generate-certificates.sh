#!/bin/bash

# Certificate Generation Script for Azure Point-to-Site VPN
# This script creates self-signed certificates for testing purposes
# In production, use certificates from a trusted Certificate Authority (CA)

echo "🔐 Generating Self-Signed Certificates for Point-to-Site VPN"
echo "============================================================"
echo ""

# Set certificate details
CERT_DIR="."
ROOT_CERT_NAME="P2SRootCert"
CLIENT_CERT_NAME="P2SClientCert"
DAYS_VALID=365

# Generate Root Certificate (like a master key)
echo "1️⃣  Creating Root Certificate (CA)..."
openssl genrsa -out ${CERT_DIR}/rootCA.key 4096

openssl req -x509 -new -nodes \
  -key ${CERT_DIR}/rootCA.key \
  -sha256 -days ${DAYS_VALID} \
  -out ${CERT_DIR}/rootCA.crt \
  -subj "/C=US/ST=State/L=City/O=Organization/OU=IT/CN=${ROOT_CERT_NAME}"

echo "✅ Root certificate created: rootCA.crt"
echo ""

# Generate Client Certificate (for your computer to authenticate)
echo "2️⃣  Creating Client Certificate..."
openssl genrsa -out ${CERT_DIR}/clientCert.key 4096

openssl req -new \
  -key ${CERT_DIR}/clientCert.key \
  -out ${CERT_DIR}/clientCert.csr \
  -subj "/C=US/ST=State/L=City/O=Organization/OU=IT/CN=${CLIENT_CERT_NAME}"

openssl x509 -req \
  -in ${CERT_DIR}/clientCert.csr \
  -CA ${CERT_DIR}/rootCA.crt \
  -CAkey ${CERT_DIR}/rootCA.key \
  -CAcreateserial \
  -out ${CERT_DIR}/clientCert.crt \
  -days ${DAYS_VALID} \
  -sha256

echo "✅ Client certificate created: clientCert.crt"
echo ""

# Create PKCS12 format for Windows (combines key and certificate)
echo "3️⃣  Creating Windows-compatible certificate (PKCS12)..."
openssl pkcs12 -export \
  -out ${CERT_DIR}/clientCert.pfx \
  -inkey ${CERT_DIR}/clientCert.key \
  -in ${CERT_DIR}/clientCert.crt \
  -certfile ${CERT_DIR}/rootCA.crt \
  -passout pass:

echo "✅ Client certificate (PFX) created: clientCert.pfx"
echo ""

# Display certificate information
echo "📋 Certificate Summary:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Root Certificate: rootCA.crt (upload to Azure)"
echo "Client Certificate: clientCert.pfx (install on your PC)"
echo ""
echo "🔍 Root Certificate Details:"
openssl x509 -in ${CERT_DIR}/rootCA.crt -noout -subject -dates
echo ""

echo "✅ Certificate generation complete!"
echo ""
echo "📝 Next Steps:"
echo "1. Keep rootCA.key PRIVATE - never share it!"
echo "2. The rootCA.crt will be used by Terraform (already referenced in main.tf)"
echo "3. Install clientCert.pfx on your computer to authenticate to the VPN"
echo "   - Double-click the .pfx file"
echo "   - Follow the import wizard"
echo "   - Install to 'Current User' > 'Personal' store"
echo ""
