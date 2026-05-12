# Spring OAuth2 Demo - Architecture & Flow Diagrams

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    OAuth2 Authorization Server                  │
│                   (Spring Boot 3.0.0 + Spring Security)          │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              REST API Controllers                         │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ OAuth2Controller (6 endpoints)                      │ │   │
│  │  │  • GET  /oauth/health                              │ │   │
│  │  │  • GET  /oauth/authorize                           │ │   │
│  │  │  • POST /oauth/token                               │ │   │
│  │  │  • POST /oauth/token/refresh                       │ │   │
│  │  │  • POST /oauth/token/introspect                    │ │   │
│  │  │  • POST /oauth/token/revoke                        │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ WelcomeController                                  │ │   │
│  │  │  • GET  /                                          │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  └──────────────────────────────────────────────────────────┘   │
│                              ▲                                    │
│                              │                                    │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              Security & Configuration                    │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ Spring Security Configuration                       │ │   │
│  │  │  • Authentication (In-Memory Users)                 │ │   │
│  │  │  • Authorization (Roles/Permissions)                │ │   │
│  │  │  • HTTP Security Rules                              │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ OAuth2 Authorization Server Configuration           │ │   │
│  │  │  • Registered Clients (demo-client-id)              │ │   │
│  │  │  • Client Credentials (demo-client-secret)          │ │   │
│  │  │  • Authorization Server Settings                    │ │   │
│  │  │  • Token Generation & Validation                    │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │           In-Memory Data Stores                          │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ Registered Clients                                  │ │   │
│  │  │  • client-id: demo-client-id                        │ │   │
│  │  │  • client-secret: demo-client-secret                │ │   │
│  │  │  • redirect-uri: http://localhost:8080/...          │ │   │
│  │  │  • scopes: openid, profile, email                   │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ Users                                               │ │   │
│  │  │  • user : password                                  │ │   │
│  │  │  • admin : admin123                                 │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ Tokens (Runtime Only)                               │ │   │
│  │  │  • Authorization Codes (10 min lifetime)            │ │   │
│  │  │  • Access Tokens (1 hour lifetime)                  │ │   │
│  │  │  • Refresh Tokens (long-lived)                      │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
                         HTTPS Port: 8443
```

---

## OAuth2 Authorization Code Grant Flow

```
┌──────────────┐                                    ┌──────────────┐
│              │                                    │   OAuth2     │
│   Client     │                                    │ Authorization│
│ Application  │                                    │   Server     │
│              │                                    │              │
└──────────────┘                                    └──────────────┘
       │                                                     │
       │  1. Redirect to Authorization                      │
       │  /oauth/authorize?client_id=...                    │
       │────────────────────────────────────────────────────>│
       │                                                     │
       │                                    2. Issue Auth Code│
       │<────────────────────────────────────────────────────│
       │                                                     │
       │  3. Backend exchanges code for token               │
       │     POST /oauth/token                              │
       │     client_id=... secret=... code=...              │
       │────────────────────────────────────────────────────>│
       │                                                     │
       │                          4. Return tokens (access + refresh)
       │<────────────────────────────────────────────────────│
       │                                                     │
       │  5. Use access token for API calls                 │
       │     Authorization: Bearer {access_token}           │
       │────────────────────────────────────────────────────>│
       │                                                     │
       │  6. Token expires, use refresh token               │
       │     POST /oauth/token/refresh                      │
       │────────────────────────────────────────────────────>│
       │                                                     │
       │                          7. New access token issued
       │<────────────────────────────────────────────────────│
       │                                                     │
```

---

## Request/Response Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                    HTTP REQUEST FLOW                             │
└─────────────────────────────────────────────────────────────────┘

CLIENT REQUEST
├── HTTP Method: GET/POST
├── URL: https://localhost:8443/oauth/...
├── Headers:
│   ├── Authorization: Basic {base64(client:secret)}
│   ├── Content-Type: application/x-www-form-urlencoded
│   └── Accept: application/json
└── Body (if POST):
    └── grant_type=authorization_code&code=...&redirect_uri=...

                            ▼

SPRING SECURITY FILTER CHAIN
├── SSL/TLS Validation
├── Request Routing
├── Security Context
└── Authentication

                            ▼

CONTROLLER PROCESSING
├── Parameter Extraction
├── Client Validation
├── Token Validation
├── Token Generation
└── Error Handling

                            ▼

SERVER RESPONSE
├── HTTP Status: 200/400/401/etc
├── Headers:
│   └── Content-Type: application/json
└── Body:
    ├── access_token: "..."
    ├── token_type: "Bearer"
    ├── expires_in: 3600
    ├── refresh_token: "..."
    └── scope: "openid profile email"
```

---

## Token Lifecycle

```
┌──────────────────────────────────────────────────────────────┐
│                    TOKEN LIFECYCLE                            │
└──────────────────────────────────────────────────────────────┘

AUTHORIZATION CODE
└─ Lifetime: 10 minutes (600 seconds)
   ├─ Generated by: /oauth/authorize
   ├─ Used by: Exchange for tokens at /oauth/token
   └─ Status: Expires after use or time limit

                            ▼

ACCESS TOKEN
└─ Lifetime: 1 hour (3600 seconds)
   ├─ Generated by: /oauth/token
   ├─ Used for: API calls (Authorization: Bearer {token})
   ├─ Validated by: /oauth/token/introspect
   └─ Can be revoked: /oauth/token/revoke

                            ▼

REFRESH TOKEN
└─ Lifetime: Long-lived (no expiration in demo)
   ├─ Generated by: /oauth/token
   ├─ Used for: Get new access token at /oauth/token/refresh
   ├─ Validated by: /oauth/token/refresh
   └─ Can be revoked: /oauth/token/revoke
```

---

## Authentication Methods

```
┌────────────────────────────────────────────────────┐
│          BASIC AUTHENTICATION (RECOMMENDED)        │
└────────────────────────────────────────────────────┘

Header:
    Authorization: Basic {base64(client_id:client_secret)}

Example:
    client_id: demo-client-id
    client_secret: demo-client-secret
    base64 encoded: ZGVtby1jbGllbnQtaWQ6ZGVtby1jbGllbnQtc2VjcmV0
    
    Authorization: Basic ZGVtby1jbGllbnQtaWQ6ZGVtby1jbGllbnQtc2VjcmV0

┌────────────────────────────────────────────────────┐
│       QUERY PARAMETER AUTHENTICATION               │
└────────────────────────────────────────────────────┘

URL:
    /oauth/token?client_id=demo-client-id&client_secret=demo-client-secret&...

Security Note:
    ⚠️ Less secure - credentials visible in logs
    ✓ Better: Use Basic Auth above
```

---

## Project Structure Tree

```
spring-oauth2-demo/
│
├── 📄 Documentation Files
│   ├── INDEX.md
│   ├── SETUP_COMPLETE.md
│   ├── README.md
│   ├── USAGE_GUIDE.md
│   ├── PROJECT_GUIDE.md
│   └── FINAL_DELIVERY_SUMMARY.md
│
├── 📂 Build & Configuration
│   ├── build.gradle
│   ├── settings.gradle
│   ├── build.ps1
│   ├── build.bat
│   ├── gradlew
│   └── gradlew.bat
│
├── 📂 Source Code
│   └── src/main/java/com/automation/
│       ├── OAuth2DemoApplication.java
│       ├── config/
│       │   ├── AuthorizationServerConfig.java
│       │   ├── SecurityConfig.java
│       │   └── OAuth2ClientConfigExample.java
│       └── controller/
│           ├── OAuth2Controller.java
│           └── WelcomeController.java
│
├── 📂 Resources
│   └── src/main/resources/
│       └── application.properties
│
├── 📂 Tests
│   ├── src/test/java/com/automation/controller/
│   │   └── OAuth2ControllerTest.java
│   ├── test-oauth2.ps1
│   └── test-oauth2.sh
│
└── 📂 API Testing
    └── postman-collection.json
```

---

## Deployment Architecture (Production)

```
┌────────────────────────────────────────────────────────────┐
│                    PRODUCTION SETUP                        │
└────────────────────────────────────────────────────────────┘

┌──────────────┐
│ Load Balancer│ (HTTPS with valid certificates)
└──────┬───────┘
       │
       ├──────────────────────────────────────────┐
       │                                           │
   ┌───▼────┐                              ┌───▼────┐
   │Instance 1│                            │Instance 2│
   │Port 8443 │  (Scaled Horizontally)      │Port 8443 │
   └───┬────┘                              └───┬────┘
       │                                           │
       └──────────────────────────┬───────────────┘
                                  │
                        ┌─────────▼─────────┐
                        │   Shared Database  │
                        │  (Token Storage)   │
                        │  (User Storage)    │
                        │  (Client Registry) │
                        └────────────────────┘
```

---

## Component Interaction Diagram

```
HTTP REQUEST
     │
     ▼
┌─────────────────────────────┐
│  Spring Boot Dispatcher     │
│  (Spring DispatcherServlet) │
└──────────────┬──────────────┘
               │
               ▼
┌──────────────────────────────────┐
│  Spring Security Filter Chain    │
│  ├─ SSL/TLS Verification         │
│  ├─ Authentication               │
│  └─ Authorization                │
└──────────────┬───────────────────┘
               │
               ▼
┌──────────────────────────────────┐
│  OAuth2Controller                │
│  (RequestMapping: /oauth)        │
├─────────────────────────────────┐│
│ Method Processing               ││
│ ├─ Parameter Extraction         ││
│ ├─ Validation                   ││
│ ├─ Business Logic               ││
│ └─ Response Generation          ││
└──────────────────────────────────┘
               │
               ├──────────────────────────┐
               │                           │
               ▼                           ▼
    ┌──────────────────┐      ┌──────────────────┐
    │  Authorization   │      │   Token Storage  │
    │  Server Config   │      │  (In-Memory)     │
    │  ├─ Clients      │      │  ├─ Auth Codes   │
    │  ├─ Users        │      │  ├─ Tokens       │
    │  └─ Settings     │      │  └─ Sessions     │
    └──────────────────┘      └──────────────────┘
               │                           │
               └───────────────┬───────────┘
                               │
                               ▼
                    ┌──────────────────┐
                    │  HTTP Response   │
                    │  (JSON)          │
                    └──────────────────┘
```

---

## Security Layers

```
┌────────────────────────────────────────────────────┐
│           SECURITY ARCHITECTURE                     │
└────────────────────────────────────────────────────┘

Layer 1: TRANSPORT SECURITY
├─ HTTPS/TLS Encryption
├─ Self-signed certificates (demo)
└─ Valid certificates (production)

              ▼

Layer 2: ENDPOINT SECURITY
├─ Spring Security Filters
├─ CSRF Protection
└─ Endpoint Authorization

              ▼

Layer 3: APPLICATION SECURITY
├─ Client Credential Validation
├─ User Authentication
└─ Token Generation & Validation

              ▼

Layer 4: DATA SECURITY
├─ In-Memory Storage (demo)
├─ Database Encryption (production)
└─ Token Encryption (optional)
```

---

## Error Handling Flow

```
┌────────────────────────────────┐
│     HTTP REQUEST               │
└────────────┬───────────────────┘
             │
             ▼
      ┌──────────────────┐
      │ Validate Request │
      └────┬─────────────┘
           │
      ┌────┴─────────────────────────────┐
      │                                   │
   NO │                                   │ YES
      ▼                                   ▼
┌──────────────┐              ┌──────────────────┐
│ Return Error │              │ Process Request  │
│ 400/401      │              └────┬─────────────┘
└──────────────┘                   │
                            ┌──────┴──────────────┐
                            │                     │
                         NO │                     │ YES
                            ▼                     ▼
                    ┌──────────────┐     ┌──────────────┐
                    │Return Error  │     │Generate      │
                    │Response      │     │Response      │
                    └──────────────┘     │(200 OK)      │
                                         └──────────────┘

ERROR RESPONSES
├─ 400 Bad Request (missing parameters)
├─ 401 Unauthorized (invalid credentials)
├─ 403 Forbidden (insufficient permissions)
└─ 500 Internal Server Error (server issues)
```

---

## Data Flow for Token Exchange

```
CLIENT SENDS AUTHORIZATION CODE
        │
        │ POST /oauth/token
        │ client_id=...
        │ client_secret=...
        │ code=AUTH-xxxxx
        │ redirect_uri=...
        │
        ▼
┌─────────────────────────┐
│ OAuth2Controller        │
│ getToken() method       │
└────────┬────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│ Validate Client Credentials     │
│ if invalid → return 401         │
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│ Validate Authorization Code     │
│ if invalid → return 400         │
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│ Validate Redirect URI           │
│ if invalid → return 400         │
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│ Generate Access Token           │
│ Generate Refresh Token          │
└────────┬────────────────────────┘
         │
         ▼
┌──────────────────────────────────┐
│ Return 200 OK with:              │
│ {                                │
│   "access_token": "...",         │
│   "token_type": "Bearer",        │
│   "expires_in": 3600,            │
│   "refresh_token": "...",        │
│   "scope": "openid profile email"│
│ }                                │
└──────────────────────────────────┘
```

---

**Diagrams Created**: May 12, 2026  
**Project**: Spring OAuth2 Demo v1.0.0  
**Status**: Complete ✅

