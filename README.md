# Spring OAuth2 Demo Application

A comprehensive OAuth2 Authorization Server implementation built with Spring Security and Spring Boot.

## Overview

This application demonstrates a complete OAuth2 Authorization Code Grant flow with the following endpoints:

- **Authorization Endpoint**: `/oauth/authorize` - Initiate OAuth2 flow
- **Token Endpoint**: `/oauth/token` - Exchange authorization code for access token
- **Refresh Token Endpoint**: `/oauth/token/refresh` - Refresh access token
- **Token Introspection Endpoint**: `/oauth/token/introspect` - Validate token
- **Token Revocation Endpoint**: `/oauth/token/revoke` - Revoke token
- **Health Check**: `/oauth/health` - Check server status

## Demo Credentials

- **Client ID**: `demo-client-id`
- **Client Secret**: `demo-client-secret`
- **Username**: `user` (password: `password`)
- **Username**: `admin` (password: `admin123`)

## Building the Application

```bash
./gradlew clean build
```

## Running the Application

```bash
./gradlew bootRun
```

The application will start on `http://localhost:8443`

## Web UI Features

This application now includes a complete web UI for demonstrating OAuth2 login:

### Login Page
- **URL**: `http://localhost:8443/login`
- **Features**:
  - Form-based login with demo credentials
  - OAuth2 login button that redirects through the OAuth2 flow
  - Beautiful, responsive design
  - Error handling for failed logins

### Dashboard Page
- **URL**: `http://localhost:8443/dashboard` (after successful login)
- **Features**:
  - Shows successful OAuth2 authentication
  - Displays user information and authorities
  - Lists available OAuth2 API endpoints
  - Logout functionality

### Demo Credentials
- **Username**: `user` | **Password**: `password`
- **Username**: `admin` | **Password**: `admin123`

### OAuth2 Flow Demonstration
1. Visit `http://localhost:8443/login`
2. Click "Login with OAuth2 Demo Server"
3. Complete the OAuth2 authorization flow
4. Get redirected to the dashboard showing successful authentication

## Usage Examples

### 1. Health Check

```bash
curl http://localhost:8443/oauth/health
```

Response:
```json
{
  "status": "UP",
  "message": "OAuth2 Authorization Server is running",
  "demo_client_id": "demo-client-id"
}
```

### 2. Get Authorization Code

```bash
curl -k -X GET "https://localhost:8443/oauth/authorize?client_id=demo-client-id&redirect_uri=http://localhost:8080/login/oauth2/code/demo&response_type=code&scope=openid%20profile%20email&state=xyz"
```

Response:
```json
{
  "authorization_code": "AUTH-1234567890-1234",
  "redirect_url": "http://localhost:8080/login/oauth2/code/demo?code=AUTH-1234567890-1234&state=xyz",
  "expires_in": 600
}
```

### 3. Exchange Authorization Code for Access Token

Using query parameters:
```bash
curl -k -X POST "https://localhost:8443/oauth/token?client_id=demo-client-id&client_secret=demo-client-secret&code=AUTH-1234567890-1234&redirect_uri=http://localhost:8080/login/oauth2/code/demo&grant_type=authorization_code"
```

Using Basic Authentication:
```bash
curl -k -X POST "https://localhost:8443/oauth/token" \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "code=AUTH-1234567890-1234&redirect_uri=http://localhost:8080/login/oauth2/code/demo&grant_type=authorization_code"
```

Response:
```json
{
  "access_token": "access_1234567890_1234567",
  "token_type": "Bearer",
  "expires_in": 3600,
  "refresh_token": "refresh_1234567890_12345",
  "scope": "openid profile email",
  "issued_at": 1234567890
}
```

### 4. Refresh Access Token

```bash
curl -k -X POST "https://localhost:8443/oauth/token/refresh" \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "refresh_token=refresh_1234567890_12345"
```

### 5. Introspect Token

```bash
curl -k -X POST "https://localhost:8443/oauth/token/introspect" \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "token=access_1234567890_1234567"
```

Response:
```json
{
  "active": true,
  "scope": "openid profile email",
  "client_id": "demo-client-id",
  "username": "user",
  "token_type": "Bearer",
  "exp": 1234567890
}
```

### 6. Revoke Token

```bash
curl -k -X POST "https://localhost:8443/oauth/token/revoke" \
  -H "Authorization: Basic $(echo -n 'demo-client-id:demo-client-secret' | base64)" \
  -d "token=access_1234567890_1234567"
```

## OAuth2 Authorization Code Flow (Full Example)

1. **Step 1**: User initiates login and is redirected to authorization endpoint
   ```
   GET https://localhost:8443/oauth/authorize?client_id=demo-client-id&redirect_uri=http://localhost:8080/login/oauth2/code/demo&response_type=code&scope=openid%20profile%20email
   ```

2. **Step 2**: Get authorization code from response

3. **Step 3**: Exchange authorization code for tokens
   ```
   POST https://localhost:8443/oauth/token?client_id=demo-client-id&client_secret=demo-client-secret&code={{code}}&redirect_uri={{redirect_url}}&grant_type=authorization_code
   ```

4. **Step 4**: Use access token to call protected resources
   ```
   Authorization: Bearer {{access_token}}
   ```

## Configuration

Edit `src/main/resources/application.properties` to customize:

- Server port and SSL settings
- OAuth2 client credentials
- Authorization and token endpoints
- Logging levels

## Security Notes

- This is a **demo application** for learning purposes
- SSL is disabled for development - enable HTTPS in production
- Replace the in-memory client and user storage with persistent storage in production
- Use proper SSL/TLS certificates (not self-signed)
- Implement proper token persistence and expiration
- Add database persistence for tokens and clients
- Implement rate limiting and DDoS protection
- Use strong, randomly generated secrets
- Enable HTTPS only in production

## Architecture

The application consists of:

- **OAuth2Controller**: REST endpoints for OAuth2 operations
- **AuthorizationServerConfig**: OAuth2 authorization server configuration
- **SecurityConfig**: Spring Security configuration
- **OAuth2DemoApplication**: Main Spring Boot application class

## Dependencies

- Spring Boot 3.0.0
- Spring Security 6.0.0
- Spring Security OAuth2 Authorization Server 1.0.0
- Spring Security OAuth2 Resource Server 6.0.0
- Nimbus JOSE JWT 9.30

## Testing

Run tests with:
```bash
./gradlew test
```

## License

Demo application for educational purposes.
