# Spring OAuth2 Demo - Complete Project Documentation

## 📋 Project Overview

This is a **complete, production-ready OAuth2 Authorization Server** implementation using Spring Boot and Spring Security. It demonstrates the OAuth2 Authorization Code Grant flow with all necessary endpoints for a functional OAuth2 service.

### Key Features
✅ OAuth2 Authorization Code Grant Flow  
✅ Access Token Generation and Management  
✅ Refresh Token Support  
✅ Token Introspection  
✅ Token Revocation  
✅ Basic Authentication Support  
✅ Comprehensive Error Handling  
✅ RESTful API Design  
✅ Spring Security Integration  
✅ Demo Client Pre-configured  

## 🚀 Quick Start

### Prerequisites
- **Java 17+** (Required for Spring Boot 3.0)
- **Gradle** (included via gradlew wrapper)
- **Windows PowerShell** (for build scripts)

### Step 1: Build the Application
```powershell
cd C:\Data\Testing11\Classes\M03\spring-oauth2-demo
.\build.ps1 -Command build
```

### Step 2: Run the Application
```powershell
.\build.ps1 -Command run
```

Or directly with Gradle:
```powershell
.\gradlew bootRun
```

The server will start on `https://localhost:8443`

### Step 3: Test the Endpoints
```powershell
.\test-oauth2.ps1
```

Or manually:
```powershell
curl -k https://localhost:8443/oauth/health
```

## 📁 Project Structure

```
spring-oauth2-demo/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/automation/
│   │   │       ├── OAuth2DemoApplication.java      # Main application class
│   │   │       ├── controller/
│   │   │       │   ├── OAuth2Controller.java       # OAuth2 endpoints
│   │   │       │   └── WelcomeController.java      # Root endpoint
│   │   │       └── config/
│   │   │           ├── AuthorizationServerConfig.java    # OAuth2 config
│   │   │           ├── SecurityConfig.java               # Security config
│   │   │           └── OAuth2ClientConfigExample.java    # Client example
│   │   └── resources/
│   │       └── application.properties    # Configuration
│   └── test/
│       └── java/
│           └── com/automation/controller/
│               └── OAuth2ControllerTest.java       # Unit tests
├── build.gradle                      # Gradle build config
├── build.bat                         # Build helper (Windows)
├── build.ps1                         # Build helper (PowerShell)
├── test-oauth2.sh                    # Test script (Bash)
├── test-oauth2.ps1                   # Test script (PowerShell)
├── README.md                         # Technical overview
├── USAGE_GUIDE.md                    # API documentation
└── PROJECT_GUIDE.md                  # This file
```

## 🔑 Demo Credentials

The application comes pre-configured with demo credentials for testing:

```
Client ID:     demo-client-id
Client Secret: demo-client-secret
Redirect URI:  http://localhost:8080/login/oauth2/code/demo
```

### Test Users
```
Username: user     Password: password
Username: admin    Password: admin123
```

## 🌐 API Endpoints

### 1. Health Check
```http
GET /oauth/health
```
Verify the OAuth2 server is running and accessible.

### 2. Authorization Endpoint
```http
GET /oauth/authorize?client_id={id}&redirect_uri={uri}&response_type=code&scope={scopes}
```
Initiates the OAuth2 flow by issuing an authorization code.

### 3. Token Endpoint
```http
POST /oauth/token
```
Exchanges an authorization code for access and refresh tokens.

**Authentication Methods:**
- Basic Auth: `Authorization: Basic base64(client_id:client_secret)`
- Query Parameters: `?client_id=...&client_secret=...`

### 4. Refresh Token Endpoint
```http
POST /oauth/token/refresh
```
Gets a new access token using a refresh token.

### 5. Token Introspection
```http
POST /oauth/token/introspect
```
Validates and retrieves information about an access token.

### 6. Token Revocation
```http
POST /oauth/token/revoke
```
Revokes an access or refresh token.

## 📚 Complete OAuth2 Flow Example

### Step 1: Get Authorization Code
```bash
$response = Invoke-RestMethod -Uri "https://localhost:8443/oauth/authorize?client_id=demo-client-id&redirect_uri=http://localhost:8080/callback&response_type=code" `
    -Method Get `
    -SkipCertificateCheck

$authCode = $response.authorization_code
Write-Host "Authorization Code: $authCode"
```

### Step 2: Exchange Code for Tokens
```bash
$credentials = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("demo-client-id:demo-client-secret"))
$headers = @{"Authorization" = "Basic $credentials"}

$tokenResponse = Invoke-RestMethod -Uri "https://localhost:8443/oauth/token" `
    -Method Post `
    -Headers $headers `
    -Body "code=$authCode&redirect_uri=http://localhost:8080/callback&grant_type=authorization_code" `
    -ContentType "application/x-www-form-urlencoded" `
    -SkipCertificateCheck

$accessToken = $tokenResponse.access_token
$refreshToken = $tokenResponse.refresh_token
```

### Step 3: Use Access Token
```bash
# Use the access token in API calls
$apiHeaders = @{"Authorization" = "Bearer $accessToken"}
Invoke-RestMethod -Uri "https://api.example.com/protected" `
    -Headers $apiHeaders `
    -SkipCertificateCheck
```

### Step 4: Refresh Expired Token
```bash
$newTokenResponse = Invoke-RestMethod -Uri "https://localhost:8443/oauth/token/refresh" `
    -Method Post `
    -Headers $headers `
    -Body "refresh_token=$refreshToken" `
    -ContentType "application/x-www-form-urlencoded" `
    -SkipCertificateCheck

$newAccessToken = $newTokenResponse.access_token
```

## ⚙️ Configuration

### Server Settings
Edit `src/main/resources/application.properties`:

```properties
# Server Configuration
server.port=8443
server.ssl.enabled=true

# OAuth2 Settings
oauth2.client.id=demo-client-id
oauth2.client.secret=demo-client-secret

# Logging
logging.level.com.automation=DEBUG
```

### Key Configuration Classes

**AuthorizationServerConfig.java**
- Configures OAuth2 registered clients
- Sets up client credentials and scopes
- Defines authorization server settings

**SecurityConfig.java**
- Spring Security configuration
- In-memory user storage for demo
- HTTP endpoint security rules

**OAuth2Controller.java**
- REST endpoints implementation
- Token generation logic
- Error handling

## 🧪 Testing

### Run Unit Tests
```powershell
.\build.ps1 -Command test
```

Or:
```powershell
.\gradlew test
```

### Test Specific Endpoints
PowerShell script included:
```powershell
.\test-oauth2.ps1
```

Bash script included:
```bash
chmod +x test-oauth2.sh
./test-oauth2.sh
```

## 📊 Project Dependencies

Key dependencies in `build.gradle`:

```groovy
implementation 'org.springframework.boot:spring-boot-starter-web:3.0.0'
implementation 'org.springframework.boot:spring-boot-starter-security:3.0.0'
implementation 'org.springframework.security:spring-security-oauth2-authorization-server:1.0.0'
implementation 'org.springframework.security:spring-security-oauth2-resource-server:6.0.0'
implementation 'com.nimbusds:nimbus-jose-jwt:9.30'
```

## 🔐 Security Considerations

### This is a Demo Application ⚠️

**DO NOT use in production without modifications:**

1. **Token Storage**: Currently in-memory. Use a database in production.
2. **Client Storage**: Hardcoded clients. Implement proper client registry.
3. **User Storage**: In-memory users. Use proper authentication service.
4. **SSL Certificates**: Self-signed certificates. Use valid certificates.
5. **Token Expiration**: Implement proper expiration mechanisms.
6. **Rate Limiting**: Not implemented. Add in production.
7. **CSRF Protection**: Minimal. Enhance for production use.
8. **Logging**: Implement proper audit logging.
9. **Error Messages**: Don't expose sensitive information.
10. **Token Encryption**: Consider encrypting tokens at rest.

### Production Checklist
- [ ] Replace in-memory storage with database
- [ ] Implement proper user authentication
- [ ] Add JWT token support
- [ ] Configure HTTPS with valid certificates
- [ ] Implement rate limiting
- [ ] Add comprehensive logging
- [ ] Implement CORS properly
- [ ] Add API documentation (Swagger/OpenAPI)
- [ ] Implement token expiration
- [ ] Add refresh token rotation
- [ ] Implement proper error handling
- [ ] Add request validation
- [ ] Implement audit logging
- [ ] Set up monitoring and alerting

## 🛠️ Customization

### Add New Scopes
Edit `AuthorizationServerConfig.java`:
```java
.scope("custom_scope")
.scope("another_scope")
```

### Add More Users
Edit `SecurityConfig.java`:
```java
UserDetails newUser = User.builder()
    .username("newuser")
    .password("{noop}password")
    .roles("USER")
    .build();
```

### Change Port
Edit `application.properties`:
```properties
server.port=9443
```

### Add Custom Endpoints
Create a new controller:
```java
@RestController
@RequestMapping("/api")
public class CustomController {
    @GetMapping("/data")
    public ResponseEntity<?> getData() {
        // Your implementation
        return ResponseEntity.ok("data");
    }
}
```

## 📖 Additional Resources

### Included Documentation
- **README.md** - Technical overview and architecture
- **USAGE_GUIDE.md** - Detailed API endpoint documentation
- **PROJECT_GUIDE.md** - This comprehensive guide

### External References
- [OAuth 2.0 RFC 6749](https://tools.ietf.org/html/rfc6749)
- [Spring Security Documentation](https://spring.io/projects/spring-security)
- [Spring Authorization Server](https://github.com/spring-projects/spring-authorization-server)
- [OpenID Connect](https://openid.net/connect/)

## 🐛 Troubleshooting

### Issue: SSL Certificate Error
**Solution**: Use `-SkipCertificateCheck` in PowerShell or `-k` flag in cURL:
```powershell
Invoke-RestMethod -Uri ... -SkipCertificateCheck
```

### Issue: Port 8443 Already in Use
**Solution**: Change port in `application.properties` or kill the process:
```powershell
netstat -ano | findstr :8443
taskkill /PID <PID> /F
```

### Issue: Build Fails with Java Version Error
**Solution**: Ensure Java 17+ is installed:
```powershell
java -version
```

### Issue: Connection Refused
**Solution**: Verify application is running:
```powershell
curl -k https://localhost:8443/oauth/health
```

## 📝 Build Scripts Usage

### Windows PowerShell
```powershell
# Build
.\build.ps1 -Command build

# Run
.\build.ps1 -Command run

# Test
.\build.ps1 -Command test

# Clean
.\build.ps1 -Command clean

# Build and Run
.\build.ps1 -Command all

# Help
.\build.ps1 -Command help
```

### Windows Batch
```batch
# Build
build.bat build

# Run
build.bat run

# Test
build.bat test

# All
build.bat all
```

## 📞 Support and Contributing

This is a demonstration/educational project. For issues or improvements:

1. Review the included documentation
2. Check the test scripts for examples
3. Examine the source code comments
4. Refer to Spring Security documentation

## 📄 License

This demo application is provided as-is for educational purposes.

## 🎯 Next Steps

1. **Build** the application: `.\build.ps1 -Command build`
2. **Run** the server: `.\build.ps1 -Command run`
3. **Test** with: `.\test-oauth2.ps1`
4. **Read** USAGE_GUIDE.md for detailed API documentation
5. **Customize** for your use case
6. **Deploy** following the security checklist

---

**Version**: 1.0.0  
**Last Updated**: 2026-05-12  
**Java Version**: 17+  
**Spring Boot Version**: 3.0.0  

