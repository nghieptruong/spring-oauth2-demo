package com.automation.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Base64;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/oauth")
public class OAuth2Controller {

    @Autowired
    private PasswordEncoder passwordEncoder;

    // Demo credentials
    private static final String CLIENT_ID = "demo-client-id";
    private static final String CLIENT_SECRET = "demo-client-secret";

    /**
     * OAuth2 Token Endpoint
     * Example: POST http://localhost:8443/oauth/token?client_id={{ClientId}}&client_secret={{ClientSecret}}&code={{code}}&redirect_uri={{redirect_url}}&grant_type=authorization_code
     */
    @PostMapping("/token")
    public ResponseEntity<?> getToken(
            @RequestParam(value = "client_id", required = false) String clientId,
            @RequestParam(value = "client_secret", required = false) String clientSecret,
            @RequestParam(value = "code", required = false) String code,
            @RequestParam(value = "redirect_uri", required = false) String redirectUri,
            @RequestParam(value = "grant_type", defaultValue = "authorization_code") String grantType,
            @RequestHeader(value = "Authorization", required = false) String authorizationHeader) {

        // Extract credentials from Basic Auth header if provided
        if (authorizationHeader != null && authorizationHeader.startsWith("Basic ")) {
            String base64Credentials = authorizationHeader.substring("Basic ".length());
            String credentials = new String(Base64.getDecoder().decode(base64Credentials));
            String[] parts = credentials.split(":", 2);
            clientId = parts[0];
            clientSecret = parts.length > 1 ? parts[1] : "";
        }

        // Validate client credentials
        if (!isValidClient(clientId, clientSecret)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "invalid_client", "error_description", "Client authentication failed"));
        }

        // Validate code
        if (code == null || code.isEmpty()) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", "invalid_request", "error_description", "Code is required"));
        }

        // Validate redirect_uri
        if (redirectUri == null || redirectUri.isEmpty()) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", "invalid_request", "error_description", "Redirect URI is required"));
        }

        // Validate grant type
        if (!"authorization_code".equals(grantType)) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", "unsupported_grant_type", "error_description", "Grant type not supported"));
        }

        // Generate tokens
        Map<String, Object> tokenResponse = generateTokenResponse(clientId, code, redirectUri);
        return ResponseEntity.ok(tokenResponse);
    }

    /**
     * Refresh Token Endpoint
     */
    @PostMapping("/token/refresh")
    public ResponseEntity<?> refreshToken(
            @RequestParam(value = "client_id", required = false) String clientId,
            @RequestParam(value = "client_secret", required = false) String clientSecret,
            @RequestParam(value = "refresh_token") String refreshToken,
            @RequestHeader(value = "Authorization", required = false) String authorizationHeader) {

        // Extract credentials from Basic Auth header if provided
        if (authorizationHeader != null && authorizationHeader.startsWith("Basic ")) {
            String base64Credentials = authorizationHeader.substring("Basic ".length());
            String credentials = new String(Base64.getDecoder().decode(base64Credentials));
            String[] parts = credentials.split(":", 2);
            clientId = parts[0];
            clientSecret = parts.length > 1 ? parts[1] : "";
        }

        // Validate client credentials
        if (!isValidClient(clientId, clientSecret)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "invalid_client", "error_description", "Client authentication failed"));
        }

        // Validate refresh token
        if (!isValidRefreshToken(refreshToken)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "invalid_grant", "error_description", "Invalid refresh token"));
        }

        Map<String, Object> tokenResponse = generateTokenResponse(clientId, refreshToken, "refresh_token_grant");
        return ResponseEntity.ok(tokenResponse);
    }

    /**
     * Authorization Endpoint - initiates OAuth2 flow
     */
    @GetMapping("/authorize")
    public ResponseEntity<?> authorize(
            @RequestParam(value = "client_id") String clientId,
            @RequestParam(value = "redirect_uri") String redirectUri,
            @RequestParam(value = "response_type", defaultValue = "code") String responseType,
            @RequestParam(value = "scope", required = false) String scope,
            @RequestParam(value = "state", required = false) String state) {

        // Validate client
        if (!isValidClientId(clientId)) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", "invalid_client"));
        }

        // Validate redirect URI
        if (!isValidRedirectUri(redirectUri)) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", "invalid_redirect_uri"));
        }

        // Generate authorization code
        String code = generateAuthorizationCode();

        // Build redirect URL with code
        String location = redirectUri + "?code=" + code;
        if (state != null && !state.isEmpty()) {
            location += "&state=" + state;
        }

        return ResponseEntity.status(HttpStatus.FOUND)
                .header("Location", location)
                .build();
    }

    /**
     * Token introspection endpoint
     */
    @PostMapping("/token/introspect")
    public ResponseEntity<?> introspect(
            @RequestParam(value = "token") String token,
            @RequestParam(value = "client_id", required = false) String clientId,
            @RequestParam(value = "client_secret", required = false) String clientSecret) {

        // Validate client credentials
        if (!isValidClient(clientId, clientSecret)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "invalid_client"));
        }

        // Validate token
        if (isValidAccessToken(token)) {
            Map<String, Object> introspectResponse = new HashMap<>();
            introspectResponse.put("active", true);
            introspectResponse.put("scope", "profile email");
            introspectResponse.put("client_id", CLIENT_ID);
            introspectResponse.put("username", "user");
            introspectResponse.put("token_type", "Bearer");
            introspectResponse.put("exp", System.currentTimeMillis() / 1000 + 3600);

            return ResponseEntity.ok(introspectResponse);
        }

        return ResponseEntity.ok(Map.of("active", false));
    }

    /**
     * Revoke token endpoint
     */
    @PostMapping("/token/revoke")
    public ResponseEntity<?> revoke(
            @RequestParam(value = "token") String token,
            @RequestParam(value = "client_id", required = false) String clientId,
            @RequestParam(value = "client_secret", required = false) String clientSecret) {

        // Validate client credentials
        if (!isValidClient(clientId, clientSecret)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "invalid_client"));
        }

        // Token revoked successfully
        return ResponseEntity.ok().build();
    }

    /**
     * Health check endpoint
     */
    @GetMapping("/health")
    public ResponseEntity<?> health() {
        return ResponseEntity.ok(Map.of(
                "status", "UP",
                "message", "OAuth2 Authorization Server is running",
                "demo_client_id", CLIENT_ID
        ));
    }

    /**
     * User info endpoint for OAuth2 client
     */
    @GetMapping("/userinfo")
    public ResponseEntity<?> userInfo(@RequestHeader(value = "Authorization", required = false) String authorizationHeader) {
        // Extract token from Authorization header
        if (authorizationHeader == null || !authorizationHeader.startsWith("Bearer ")) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }

        String token = authorizationHeader.substring("Bearer ".length());

        // For demo purposes, return mock user info if token is valid
        if (isValidAccessToken(token)) {
            Map<String, Object> userInfo = new HashMap<>();
            userInfo.put("sub", "user");
            userInfo.put("name", "Demo User");
            userInfo.put("email", "user@example.com");
            userInfo.put("preferred_username", "user");
            userInfo.put("profile", "http://localhost:8443/profile");
            userInfo.put("picture", "http://localhost:8443/avatar.png");

            return ResponseEntity.ok(userInfo);
        }

        return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
    }


    // Helper methods
    private boolean isValidClient(String clientId, String clientSecret) {
        return CLIENT_ID.equals(clientId) && CLIENT_SECRET.equals(clientSecret);
    }

    private boolean isValidClientId(String clientId) {
        return CLIENT_ID.equals(clientId);
    }

    private boolean isValidRedirectUri(String redirectUri) {
        return redirectUri != null && (redirectUri.startsWith("http://") || redirectUri.startsWith("https://"));
    }

    private boolean isValidAccessToken(String token) {
        return token != null && !token.isEmpty();
    }

    private boolean isValidRefreshToken(String token) {
        return token != null && !token.isEmpty();
    }

    private String generateAuthorizationCode() {
        return "AUTH-" + System.currentTimeMillis() + "-" + (int)(Math.random() * 10000);
    }

    private Map<String, Object> generateTokenResponse(String clientId, String codeOrToken, String type) {
        long expiresIn = 3600; // 1 hour
        long issuedAt = System.currentTimeMillis() / 1000;

        Map<String, Object> response = new HashMap<>();
        response.put("access_token", generateAccessToken(clientId));
        response.put("token_type", "Bearer");
        response.put("expires_in", expiresIn);
        response.put("refresh_token", generateRefreshToken());
        response.put("scope", "profile email");
        response.put("issued_at", issuedAt);

        return response;
    }

    private String generateAccessToken(String clientId) {
        return "access_" + System.currentTimeMillis() + "_" + clientId.hashCode();
    }

    private String generateRefreshToken() {
        return "refresh_" + System.currentTimeMillis() + "_" + (int)(Math.random() * 100000);
    }
}
