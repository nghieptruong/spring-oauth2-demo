package com.automation.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
public class RootController {

    /**
     * Root endpoint - application information
     */
    @GetMapping("/")
    public ResponseEntity<?> root() {
        return ResponseEntity.ok(Map.of(
                "application", "Spring OAuth2 Demo",
                "version", "1.0",
                "description", "OAuth2 Authorization Server with UI Demo",
                "endpoints", Map.of(
                        "health", "/oauth/health",
                        "authorize", "/oauth/authorize",
                        "token", "/oauth/token",
                        "token_refresh", "/oauth/token/refresh",
                        "token_introspect", "/oauth/token/introspect",
                        "token_revoke", "/oauth/token/revoke",
                        "userinfo", "/userinfo",
                        "login_ui", "/login",
                        "dashboard", "/dashboard"
                ),
                "demo_credentials", Map.of(
                        "client_id", "demo-client-id",
                        "client_secret", "demo-client-secret",
                        "users", Map.of(
                                "user", "password",
                                "admin", "admin123"
                        )
                )
        ));
    }
}
