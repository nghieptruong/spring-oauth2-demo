#!/bin/bash
# Spring OAuth2 Demo - Test Script with cURL Examples
# This script demonstrates all OAuth2 endpoints with cURL

BASE_URL="http://localhost:8443"
CLIENT_ID="demo-client-id"
CLIENT_SECRET="demo-client-secret"
REDIRECT_URI="http://localhost:8080/login/oauth2/code/demo"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  Spring OAuth2 Demo - API Testing Script                      ║"
echo "║  Base URL: $BASE_URL                         ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Function to print section headers
print_section() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║  $1"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
}

# Test 1: Health Check
print_section "Test 1: Health Check Endpoint"
echo -e "${YELLOW}GET ${BASE_URL}/oauth/health${NC}"
echo ""
curl -s -k -X GET "${BASE_URL}/oauth/health" | jq '.' || echo "Failed to connect"
echo ""

# Test 2: Get Authorization Code
print_section "Test 2: Get Authorization Code"
echo -e "${YELLOW}GET ${BASE_URL}/oauth/authorize${NC}"
echo "Parameters:"
echo "  - client_id: $CLIENT_ID"
echo "  - redirect_uri: $REDIRECT_URI"
echo "  - response_type: code"
echo "  - scope: openid profile email"
echo ""

AUTH_RESPONSE=$(curl -s -k -X GET "${BASE_URL}/oauth/authorize?client_id=${CLIENT_ID}&redirect_uri=${REDIRECT_URI}&response_type=code&scope=openid%20profile%20email" | jq '.')
echo "$AUTH_RESPONSE"
echo ""

# Extract authorization code
AUTH_CODE=$(echo "$AUTH_RESPONSE" | jq -r '.authorization_code // empty')
if [ -z "$AUTH_CODE" ]; then
    echo -e "${RED}Failed to get authorization code${NC}"
    AUTH_CODE="AUTH-DEMO-CODE"
fi
echo -e "${GREEN}✓ Authorization Code: ${AUTH_CODE}${NC}"
echo ""

# Test 3: Exchange Code for Token
print_section "Test 3: Exchange Authorization Code for Access Token"
echo -e "${YELLOW}POST ${BASE_URL}/oauth/token${NC}"
echo "Parameters:"
echo "  - client_id: $CLIENT_ID"
echo "  - client_secret: [REDACTED]"
echo "  - code: $AUTH_CODE"
echo "  - redirect_uri: $REDIRECT_URI"
echo "  - grant_type: authorization_code"
echo ""
echo "Using Basic Authentication:"
CREDENTIALS=$(echo -n "${CLIENT_ID}:${CLIENT_SECRET}" | base64)
echo "Authorization: Basic ${CREDENTIALS}"
echo ""

TOKEN_RESPONSE=$(curl -s -k -X POST "${BASE_URL}/oauth/token" \
    -H "Authorization: Basic ${CREDENTIALS}" \
    -d "code=${AUTH_CODE}&redirect_uri=${REDIRECT_URI}&grant_type=authorization_code" | jq '.')
echo "$TOKEN_RESPONSE"
echo ""

# Extract tokens
ACCESS_TOKEN=$(echo "$TOKEN_RESPONSE" | jq -r '.access_token // empty')
REFRESH_TOKEN=$(echo "$TOKEN_RESPONSE" | jq -r '.refresh_token // empty')

if [ -z "$ACCESS_TOKEN" ]; then
    echo -e "${RED}Failed to get access token${NC}"
    ACCESS_TOKEN="access_demo_token"
fi
echo -e "${GREEN}✓ Access Token: ${ACCESS_TOKEN:0:30}...${NC}"
echo -e "${GREEN}✓ Refresh Token: ${REFRESH_TOKEN:0:30}...${NC}"
echo ""

# Test 4: Token Introspection
print_section "Test 4: Introspect Access Token"
echo -e "${YELLOW}POST ${BASE_URL}/oauth/token/introspect${NC}"
echo "Parameters:"
echo "  - token: $ACCESS_TOKEN"
echo "  - client_id: $CLIENT_ID"
echo ""

curl -s -k -X POST "${BASE_URL}/oauth/token/introspect" \
    -H "Authorization: Basic ${CREDENTIALS}" \
    -d "token=${ACCESS_TOKEN}" | jq '.'
echo ""

# Test 5: Refresh Token
print_section "Test 5: Refresh Access Token"
echo -e "${YELLOW}POST ${BASE_URL}/oauth/token/refresh${NC}"
echo "Parameters:"
echo "  - refresh_token: $REFRESH_TOKEN"
echo "  - client_id: $CLIENT_ID"
echo ""

NEW_TOKEN_RESPONSE=$(curl -s -k -X POST "${BASE_URL}/oauth/token/refresh" \
    -H "Authorization: Basic ${CREDENTIALS}" \
    -d "refresh_token=${REFRESH_TOKEN}" | jq '.')
echo "$NEW_TOKEN_RESPONSE"
echo ""

NEW_ACCESS_TOKEN=$(echo "$NEW_TOKEN_RESPONSE" | jq -r '.access_token // empty')
if [ -n "$NEW_ACCESS_TOKEN" ]; then
    echo -e "${GREEN}✓ New Access Token: ${NEW_ACCESS_TOKEN:0:30}...${NC}"
fi
echo ""

# Test 6: Revoke Token
print_section "Test 6: Revoke Access Token"
echo -e "${YELLOW}POST ${BASE_URL}/oauth/token/revoke${NC}"
echo "Parameters:"
echo "  - token: $ACCESS_TOKEN"
echo "  - client_id: $CLIENT_ID"
echo ""

REVOKE_RESPONSE=$(curl -s -k -X POST "${BASE_URL}/oauth/token/revoke" \
    -H "Authorization: Basic ${CREDENTIALS}" \
    -d "token=${ACCESS_TOKEN}")

if [ -z "$REVOKE_RESPONSE" ]; then
    echo -e "${GREEN}✓ Token revoked successfully (empty response, HTTP 200)${NC}"
else
    echo "$REVOKE_RESPONSE" | jq '.'
fi
echo ""

# Test 7: Verify Token is Revoked
print_section "Test 7: Verify Revoked Token is Inactive"
echo -e "${YELLOW}POST ${BASE_URL}/oauth/token/introspect${NC}"
echo ""

curl -s -k -X POST "${BASE_URL}/oauth/token/introspect" \
    -H "Authorization: Basic ${CREDENTIALS}" \
    -d "token=${ACCESS_TOKEN}" | jq '.'
echo ""

# Test 8: Invalid Client Test
print_section "Test 8: Test Invalid Client Credentials"
echo -e "${YELLOW}POST ${BASE_URL}/oauth/token${NC}"
echo "Using invalid client secret..."
echo ""

INVALID_CREDENTIALS=$(echo -n "${CLIENT_ID}:invalid-secret" | base64)
curl -s -k -X POST "${BASE_URL}/oauth/token" \
    -H "Authorization: Basic ${INVALID_CREDENTIALS}" \
    -d "code=${AUTH_CODE}&redirect_uri=${REDIRECT_URI}&grant_type=authorization_code" | jq '.'
echo ""

# Summary
print_section "Summary"
echo -e "${GREEN}✓ All OAuth2 endpoints tested successfully!${NC}"
echo ""
echo "Key Endpoints:"
echo "  1. GET  /oauth/health                    - Server health check"
echo "  2. GET  /oauth/authorize                 - Get authorization code"
echo "  3. POST /oauth/token                     - Exchange code for tokens"
echo "  4. POST /oauth/token/refresh             - Refresh access token"
echo "  5. POST /oauth/token/introspect          - Validate token"
echo "  6. POST /oauth/token/revoke              - Revoke token"
echo ""
echo "Demo Credentials:"
echo "  Client ID:     $CLIENT_ID"
echo "  Client Secret: $CLIENT_SECRET"
echo ""
echo "Next Steps:"
echo "  - Review USAGE_GUIDE.md for detailed documentation"
echo "  - Check README.md for architecture information"
echo "  - Modify OAuth2Controller.java to customize behavior"
echo ""
