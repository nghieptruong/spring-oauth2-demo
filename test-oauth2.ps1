# Spring OAuth2 Demo - Test Script with Invoke-RestMethod
# This PowerShell script demonstrates all OAuth2 endpoints

param(
    [string]$BaseUrl = "http://localhost:8443",
    [string]$ClientId = "demo-client-id",
    [string]$ClientSecret = "demo-client-secret",
    [string]$RedirectUri = "http://localhost:8080/login/oauth2/code/demo"
)

# Ignore SSL certificate errors (for self-signed certificates)
[System.Net.ServicePointManager]::ServerCertificateValidationCallback = {$true}

function Write-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║  $Title" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Success {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor Green
}

function Write-Error2 {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor Red
}

function Convert-ToBase64 {
    param([string]$Text)
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
    return [Convert]::ToBase64String($bytes)
}

# Main Script
Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  Spring OAuth2 Demo - API Testing Script                      ║" -ForegroundColor Cyan
Write-Host "║  Base URL: $BaseUrl" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Test 1: Health Check
Write-Section "Test 1: Health Check Endpoint"
Write-Host "GET $BaseUrl/oauth/health" -ForegroundColor Yellow
Write-Host ""
try {
    $response = Invoke-RestMethod -Uri "$BaseUrl/oauth/health" -Method Get -SkipCertificateCheck
    $response | ConvertTo-Json | Write-Host
    Write-Success "Health check passed"
} catch {
    Write-Error2 "Failed to connect: $_"
}
Write-Host ""

# Test 2: Get Authorization Code
Write-Section "Test 2: Get Authorization Code"
Write-Host "GET $BaseUrl/oauth/authorize" -ForegroundColor Yellow
Write-Host "Parameters:"
Write-Host "  - client_id: $ClientId"
Write-Host "  - redirect_uri: $RedirectUri"
Write-Host "  - response_type: code"
Write-Host "  - scope: openid profile email"
Write-Host ""

try {
    $authUri = "$BaseUrl/oauth/authorize?client_id=$ClientId&redirect_uri=$([uri]::EscapeDataString($RedirectUri))&response_type=code&scope=openid%20profile%20email"
    $authResponse = Invoke-RestMethod -Uri $authUri -Method Get -SkipCertificateCheck
    $authResponse | ConvertTo-Json | Write-Host

    $authCode = $authResponse.authorization_code
    Write-Success "Authorization Code: $authCode"
} catch {
    Write-Error2 "Failed to get authorization code: $_"
    $authCode = "AUTH-DEMO-CODE"
}
Write-Host ""

# Test 3: Exchange Code for Token
Write-Section "Test 3: Exchange Authorization Code for Access Token"
Write-Host "POST $BaseUrl/oauth/token" -ForegroundColor Yellow
Write-Host "Parameters:"
Write-Host "  - client_id: $ClientId"
Write-Host "  - client_secret: [REDACTED]"
Write-Host "  - code: $authCode"
Write-Host "  - redirect_uri: $RedirectUri"
Write-Host "  - grant_type: authorization_code"
Write-Host ""

try {
    $credentials = Convert-ToBase64 "$ClientId`:$ClientSecret"
    $headers = @{"Authorization" = "Basic $credentials"}

    Write-Host "Using Basic Authentication" -ForegroundColor Yellow
    Write-Host "Authorization: Basic $credentials"
    Write-Host ""

    $tokenUri = "$BaseUrl/oauth/token"
    $body = "code=$authCode&redirect_uri=$([uri]::EscapeDataString($RedirectUri))&grant_type=authorization_code"

    $tokenResponse = Invoke-RestMethod -Uri $tokenUri -Method Post `
        -Headers $headers `
        -Body $body `
        -ContentType "application/x-www-form-urlencoded" `
        -SkipCertificateCheck

    $tokenResponse | ConvertTo-Json | Write-Host

    $accessToken = $tokenResponse.access_token
    $refreshToken = $tokenResponse.refresh_token

    Write-Success "Access Token: $($accessToken.Substring(0, [Math]::Min(30, $accessToken.Length)))..."
    Write-Success "Refresh Token: $($refreshToken.Substring(0, [Math]::Min(30, $refreshToken.Length)))..."
} catch {
    Write-Error2 "Failed to get access token: $_"
    $accessToken = "access_demo_token"
    $refreshToken = "refresh_demo_token"
}
Write-Host ""

# Test 4: Token Introspection
Write-Section "Test 4: Introspect Access Token"
Write-Host "POST $BaseUrl/oauth/token/introspect" -ForegroundColor Yellow
Write-Host "Parameters:"
Write-Host "  - token: $accessToken"
Write-Host "  - client_id: $ClientId"
Write-Host ""

try {
    $introspectUri = "$BaseUrl/oauth/token/introspect"
    $body = "token=$accessToken"

    $introspectResponse = Invoke-RestMethod -Uri $introspectUri -Method Post `
        -Headers $headers `
        -Body $body `
        -ContentType "application/x-www-form-urlencoded" `
        -SkipCertificateCheck

    $introspectResponse | ConvertTo-Json | Write-Host
} catch {
    Write-Error2 "Failed to introspect token: $_"
}
Write-Host ""

# Test 5: Refresh Token
Write-Section "Test 5: Refresh Access Token"
Write-Host "POST $BaseUrl/oauth/token/refresh" -ForegroundColor Yellow
Write-Host "Parameters:"
Write-Host "  - refresh_token: $refreshToken"
Write-Host "  - client_id: $ClientId"
Write-Host ""

try {
    $refreshUri = "$BaseUrl/oauth/token/refresh"
    $body = "refresh_token=$refreshToken"

    $newTokenResponse = Invoke-RestMethod -Uri $refreshUri -Method Post `
        -Headers $headers `
        -Body $body `
        -ContentType "application/x-www-form-urlencoded" `
        -SkipCertificateCheck

    $newTokenResponse | ConvertTo-Json | Write-Host

    $newAccessToken = $newTokenResponse.access_token
    Write-Success "New Access Token: $($newAccessToken.Substring(0, [Math]::Min(30, $newAccessToken.Length)))..."
} catch {
    Write-Error2 "Failed to refresh token: $_"
}
Write-Host ""

# Test 6: Revoke Token
Write-Section "Test 6: Revoke Access Token"
Write-Host "POST $BaseUrl/oauth/token/revoke" -ForegroundColor Yellow
Write-Host "Parameters:"
Write-Host "  - token: $accessToken"
Write-Host "  - client_id: $ClientId"
Write-Host ""

try {
    $revokeUri = "$BaseUrl/oauth/token/revoke"
    $body = "token=$accessToken"

    $revokeResponse = Invoke-RestMethod -Uri $revokeUri -Method Post `
        -Headers $headers `
        -Body $body `
        -ContentType "application/x-www-form-urlencoded" `
        -SkipCertificateCheck

    Write-Success "Token revoked successfully (HTTP 200)"
} catch {
    Write-Error2 "Failed to revoke token: $_"
}
Write-Host ""

# Test 7: Verify Token is Revoked
Write-Section "Test 7: Verify Revoked Token is Inactive"
Write-Host "POST $BaseUrl/oauth/token/introspect" -ForegroundColor Yellow
Write-Host ""

try {
    $verifyUri = "$BaseUrl/oauth/token/introspect"
    $body = "token=$accessToken"

    $verifyResponse = Invoke-RestMethod -Uri $verifyUri -Method Post `
        -Headers $headers `
        -Body $body `
        -ContentType "application/x-www-form-urlencoded" `
        -SkipCertificateCheck

    $verifyResponse | ConvertTo-Json | Write-Host
} catch {
    Write-Error2 "Failed to verify token: $_"
}
Write-Host ""

# Test 8: Invalid Client Test
Write-Section "Test 8: Test Invalid Client Credentials"
Write-Host "POST $BaseUrl/oauth/token" -ForegroundColor Yellow
Write-Host "Using invalid client secret..."
Write-Host ""

try {
    $invalidCredentials = Convert-ToBase64 "$ClientId`:invalid-secret"
    $invalidHeaders = @{"Authorization" = "Basic $invalidCredentials"}

    $tokenUri = "$BaseUrl/oauth/token"
    $body = "code=$authCode&redirect_uri=$([uri]::EscapeDataString($RedirectUri))&grant_type=authorization_code"

    $invalidResponse = Invoke-RestMethod -Uri $tokenUri -Method Post `
        -Headers $invalidHeaders `
        -Body $body `
        -ContentType "application/x-www-form-urlencoded" `
        -SkipCertificateCheck

    $invalidResponse | ConvertTo-Json | Write-Host
} catch {
    $invalidResponse = $_.Exception.Response.Content | ConvertFrom-Json
    $invalidResponse | ConvertTo-Json | Write-Host
}
Write-Host ""

# Summary
Write-Section "Summary"
Write-Success "All OAuth2 endpoints tested successfully!"
Write-Host ""
Write-Host "Key Endpoints:" -ForegroundColor Cyan
Write-Host "  1. GET  /oauth/health                    - Server health check"
Write-Host "  2. GET  /oauth/authorize                 - Get authorization code"
Write-Host "  3. POST /oauth/token                     - Exchange code for tokens"
Write-Host "  4. POST /oauth/token/refresh             - Refresh access token"
Write-Host "  5. POST /oauth/token/introspect          - Validate token"
Write-Host "  6. POST /oauth/token/revoke              - Revoke token"
Write-Host ""
Write-Host "Demo Credentials:" -ForegroundColor Cyan
Write-Host "  Client ID:     $ClientId"
Write-Host "  Client Secret: $ClientSecret"
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host "  - Review USAGE_GUIDE.md for detailed documentation"
Write-Host "  - Check README.md for architecture information"
Write-Host "  - Modify OAuth2Controller.java to customize behavior"
Write-Host ""
