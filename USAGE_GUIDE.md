# Spring OAuth2 Demo - Quick Start Guide

## Project Overview

This is a complete OAuth2 Authorization Server implementation demonstrating the OAuth2 Authorization Code Grant flow. It provides REST API endpoints that allow you to:

1. Obtain an authorization code
2. Exchange the code for access and refresh tokens
3. Refresh expired access tokens
4. Introspect tokens to validate their status
5. Revoke tokens

## Quick Start

### Prerequisites
- Java 17 or higher
- Gradle (or use gradlew wrapper included)

### Build the Project
```powershell
cd C:\Data\Testing11\Classes\M03\spring-oauth2-demo
.\gradlew clean build
```

### Run the Application
```powershell
.\gradlew bootRun
```

The server will start on `http://localhost:8443`

## Web UI Login Demonstration

This application includes a complete web UI to demonstrate OAuth2 login flow:

### Access the Login Page
Visit: `http://localhost:8443/login`

### Available Login Methods
1. **Form Login**: Use demo credentials (user/password or admin/admin123)
2. **OAuth2 Login**: Click "Login with OAuth2 Demo Server" to experience the full OAuth2 flow

### After Successful Login
Users are redirected to: `http://localhost:8443/dashboard`

The dashboard displays:
- ✅ Successful authentication confirmation
- User information and authorities
- Available OAuth2 API endpoints
- Logout functionality

## API Endpoints Reference

### 1. Health Check
**Endpoint**: `GET /oauth/health`

Check if the OAuth2 server is running.

**cURL Example**:
```bash
curl http://localhost:8443/oauth/health
```

**Response**:
```json
{
  "status": "UP",
  "message": "OAuth2 Authorization Server is running",
  "demo_client_id": "demo-client-id"
}
```

---

### 2. Authorization Endpoint
**Endpoint**: `GET /oauth/authorize`

Initiates the OAuth2 flow by issuing an authorization code.

**Query Parameters**:
- `client_id` (required): Your application's client ID
- `redirect_uri` (required): Where to redirect after authorization
- `response_type` (optional, default: "code"): Always "code" for authorization code flow
- `scope` (optional): Requested scopes (e.g., "openid profile email")
- `state` (optional): CSRF protection token

**cURL Example**:
```bash
curl -X GET "http://localhost:8443/oauth/authorize?client_id=demo-client-id&redirect_uri=http://localhost:8080/login/oauth2/code/demo&response_type=code&scope=openid%20profile%20email&state=abc123xyz"
```

**Response**:
```json
{
  "authorization_code": "AUTH-1714525600000-4532",
  "redirect_url": "http://localhost:8080/login/oauth2/code/demo?code=AUTH-1714525600000-4532&state=abc123xyz",
  "expires_in": 600
}
```

**Note**: The authorization code is valid for 10 minutes (600 seconds).

---

### 3. Token Endpoint (Main Token Exchange)
**Endpoint**: `POST /oauth/token`

Exchange an authorization code for access and refresh tokens.

**Required Parameters**:
- `client_id`: Your application's client ID
- `client_secret`: Your application's client secret
- `code`: The authorization code from the authorize endpoint
- `redirect_uri`: Must match the redirect_uri used in the authorize request
- `grant_type`: Set to "authorization_code"

**Authentication Options**:
1. **Query Parameters** (Simple):
```bash
curl -X POST "http://localhost:8443/oauth/token?client_id=demo-client-id&client_secret=demo-client-secret&code=AUTH-1714525600000-4532&redirect_uri=http://localhost:8080/login/oauth2/code/demo&grant_type=authorization_code"
```

2. **Basic Authentication** (Recommended):
```bash
curl -X POST http://localhost:8443/oauth/token \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "code=AUTH-1714525600000-4532&redirect_uri=http://localhost:8080/login/oauth2/code/demo&grant_type=authorization_code"
```

**Response** (Success - HTTP 200):
```json
{
  "access_token": "access_1714525612345_-1234567",
  "token_type": "Bearer",
  "expires_in": 3600,
  "refresh_token": "refresh_1714525612345_12345",
  "scope": "openid profile email",
  "issued_at": 1714525612
}
```

**Response** (Invalid Client - HTTP 401):
```json
{
  "error": "invalid_client",
  "error_description": "Client authentication failed"
}
```

**Response** (Missing Code - HTTP 400):
```json
{
  "error": "invalid_request",
  "error_description": "Code is required"
}
```

---

### 4. Refresh Token Endpoint
**Endpoint**: `POST /oauth/token/refresh`

Get a new access token using a refresh token.

**Required Parameters**:
- `refresh_token`: The refresh token from the token endpoint
- `client_id` and `client_secret`: Client credentials (or use Basic Auth)

**cURL Example**:
```bash
curl -X POST http://localhost:8443/oauth/token/refresh \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "refresh_token=refresh_1714525612345_12345"
```

**Response**:
```json
{
  "access_token": "access_1714525720000_-1234567",
  "token_type": "Bearer",
  "expires_in": 3600,
  "refresh_token": "refresh_1714525720000_54321",
  "scope": "openid profile email",
  "issued_at": 1714525720
}
```

---

### 5. Token Introspection Endpoint
**Endpoint**: `POST /oauth/token/introspect`

Validate and get information about an access token.

**Required Parameters**:
- `token`: The access token to introspect
- `client_id` and `client_secret`: Client credentials (or use Basic Auth)

**cURL Example**:
```bash
curl -X POST http://localhost:8443/oauth/token/introspect \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "token=access_1714525612345_-1234567"
```

**Response** (Token is valid - HTTP 200):
```json
{
  "active": true,
  "scope": "openid profile email",
  "client_id": "demo-client-id",
  "username": "user",
  "token_type": "Bearer",
  "exp": 1714529212
}
```

**Response** (Token is invalid - HTTP 200):
```json
{
  "active": false
}
```

---

### 6. Token Revocation Endpoint
**Endpoint**: `POST /oauth/token/revoke`

Revoke an access token.

**Required Parameters**:
- `token`: The access token to revoke
- `client_id` and `client_secret`: Client credentials (or use Basic Auth)

**cURL Example**:
```bash
curl -X POST http://localhost:8443/oauth/token/revoke \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "token=access_1714525612345_-1234567"
```

**Response** (HTTP 200):
```
(Empty response with 200 status)
```

---

## Complete OAuth2 Authorization Code Flow Example

Here's a step-by-step example of the complete flow:

### Step 1: Get Authorization Code
```bash
curl -X GET "http://localhost:8443/oauth/authorize?client_id=demo-client-id&redirect_uri=http://localhost:8080/callback&response_type=code&scope=openid%20profile%20email&state=random123"
```

**Save the authorization code** from the response: `AUTH-1714525600000-4532`

### Step 2: Exchange Code for Tokens
```bash
curl -X POST http://localhost:8443/oauth/token \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "code=AUTH-1714525600000-4532&redirect_uri=http://localhost:8080/callback&grant_type=authorization_code"
```

**Save the access_token and refresh_token** from the response

### Step 3: Use the Access Token
Include the access token in API calls:
```bash
curl -H "Authorization: Bearer access_1714525612345_-1234567" \
  http://localhost:8443/api/user/profile
```

### Step 4: When Token Expires, Refresh It
```bash
curl -X POST http://localhost:8443/oauth/token/refresh \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "refresh_token=refresh_1714525612345_12345"
```

### Step 5: Optionally Revoke Tokens
```bash
curl -X POST http://localhost:8443/oauth/token/revoke \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "token=access_1714525612345_-1234567"
```

---

## Configuration

### Client Credentials (Hardcoded for Demo)
- **Client ID**: `demo-client-id`
- **Client Secret**: `demo-client-secret`
- **Default Redirect URI**: `http://localhost:8080/login/oauth2/code/demo`

### Server Configuration
Edit `src/main/resources/application.properties`:

```properties
# Server settings
server.port=8443
server.ssl.enabled=false

# OAuth2 settings
oauth2.client.id=demo-client-id
oauth2.client.secret=demo-client-secret

# Logging
logging.level.com.automation=DEBUG
```

---

## Common Use Cases

### Postman Collection Example

1. **GET Authorization Code**
   - Method: GET
   - URL: `{{base_url}}/oauth/authorize?client_id={{client_id}}&redirect_uri={{redirect_uri}}&response_type=code`

2. **POST Get Access Token**
   - Method: POST
   - URL: `{{base_url}}/oauth/token`
   - Auth: Basic Auth with client_id:client_secret
   - Body (form-data):
     - code: `{{authorization_code}}`
     - redirect_uri: `{{redirect_uri}}`
     - grant_type: `authorization_code`

3. **POST Refresh Token**
   - Method: POST
   - URL: `{{base_url}}/oauth/token/refresh`
   - Auth: Basic Auth with client_id:client_secret
   - Body (form-data):
     - refresh_token: `{{refresh_token}}`

---

## Error Handling

All endpoints return standard OAuth2 error responses:

```json
{
  "error": "error_code",
  "error_description": "Human readable description"
}
```

### Common Error Codes:
- **invalid_client**: Client authentication failed
- **invalid_request**: Missing required parameters
- **unsupported_grant_type**: Grant type not supported
- **invalid_grant**: Invalid authorization code or refresh token
- **invalid_redirect_uri**: Redirect URI doesn't match

---

## Security Considerations

⚠️ **This is a demo application for learning purposes only!**

For production use:
1. Use a database to store clients, tokens, and refresh tokens
2. Implement proper token expiration and validation
3. Use HTTPS with valid certificates (not self-signed)
4. Never hardcode credentials
5. Implement rate limiting
6. Add CSRF protection
7. Use strong, randomly-generated secrets
8. Implement proper logging and monitoring
9. Add OpenID Connect support
10. Implement password hashing for user credentials

---

## Testing

Run the included test suite:
```bash
.\gradlew test
```

Tests cover:
- Health check endpoint
- Authorization code generation
- Token exchange with valid and invalid credentials
- Token introspection
- Token revocation
- Welcome page

---

## Troubleshooting

**Issue**: Port Already in Use
**Solution**: Change port in application.properties or kill the process using port 8443

**Issue**: Connection Refused
**Solution**: Make sure the application is running with `./gradlew bootRun`

---

## References

- [OAuth 2.0 RFC 6749](https://tools.ietf.org/html/rfc6749)
- [Spring Security OAuth2](https://spring.io/projects/spring-security-oauth)
- [OpenID Connect](https://openid.net/connect/)
