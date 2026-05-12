package com.automation.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
public class WelcomeController {

    @GetMapping("/home")
    public Map<String, Object> home() {
        Map<String, Object> response = new HashMap<>();
        response.put("application", "Spring OAuth2 Demo");
        response.put("version", "1.0.0");
        response.put("status", "Running");
        response.put("endpoints", Map.ofEntries(
                Map.entry("health", "/oauth/health"),
                Map.entry("authorize", "GET /oauth/authorize"),
                Map.entry("token", "POST /oauth/token"),
                Map.entry("refresh_token", "POST /oauth/token/refresh"),
                Map.entry("introspect", "POST /oauth/token/introspect"),
                Map.entry("revoke", "POST /oauth/token/revoke")
        ));
        response.put("demo_credentials", Map.of(
                "client_id", "demo-client-id",
                "client_secret", "demo-client-secret"
        ));
        return response;
    }
}

