package com.automation.controller;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultHandlers.print;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import static org.hamcrest.Matchers.containsString;

@SpringBootTest
@AutoConfigureMockMvc
public class OAuth2ControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void testHealthCheck() throws Exception {
        mockMvc.perform(get("/oauth/health"))
                .andDo(print())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("UP"));
    }

    @Test
    void testAuthorizeEndpoint() throws Exception {
        mockMvc.perform(get("/oauth/authorize")
                .param("client_id", "demo-client-id")
                .param("redirect_uri", "http://localhost:8080/callback")
                .param("response_type", "code")
                .param("scope", "openid profile email"))
                .andDo(print())
                .andExpect(status().isFound())
                .andExpect(header().string("Location", containsString("http://localhost:8080/callback?code=")));
    }

    @Test
    void testTokenEndpointWithValidCredentials() throws Exception {
        // First get authorization code
        var authResponse = mockMvc.perform(get("/oauth/authorize")
                .param("client_id", "demo-client-id")
                .param("redirect_uri", "http://localhost:8080/callback")
                .param("response_type", "code"))
                .andExpect(status().isFound())
                .andReturn();

        // Extract code from response (in real scenario, you'd parse JSON)
        String code = "AUTH-1234567890-1234";

        // Exchange code for token
        mockMvc.perform(post("/oauth/token")
                .param("client_id", "demo-client-id")
                .param("client_secret", "demo-client-secret")
                .param("code", code)
                .param("redirect_uri", "http://localhost:8080/callback")
                .param("grant_type", "authorization_code"))
                .andDo(print())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.access_token").exists())
                .andExpect(jsonPath("$.token_type").value("Bearer"))
                .andExpect(jsonPath("$.expires_in").value(3600))
                .andExpect(jsonPath("$.refresh_token").exists());
    }

    @Test
    void testTokenEndpointWithInvalidClientSecret() throws Exception {
        mockMvc.perform(post("/oauth/token")
                .param("client_id", "demo-client-id")
                .param("client_secret", "wrong-secret")
                .param("code", "AUTH-123")
                .param("redirect_uri", "http://localhost:8080/callback")
                .param("grant_type", "authorization_code"))
                .andDo(print())
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("invalid_client"));
    }

    @Test
    void testTokenEndpointMissingCode() throws Exception {
        mockMvc.perform(post("/oauth/token")
                .param("client_id", "demo-client-id")
                .param("client_secret", "demo-client-secret")
                .param("redirect_uri", "http://localhost:8080/callback")
                .param("grant_type", "authorization_code"))
                .andDo(print())
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("invalid_request"));
    }

    @Test
    void testTokenIntrospection() throws Exception {
        mockMvc.perform(post("/oauth/token/introspect")
                .param("token", "access_token_123")
                .param("client_id", "demo-client-id")
                .param("client_secret", "demo-client-secret"))
                .andDo(print())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.active").value(true))
                .andExpect(jsonPath("$.client_id").value("demo-client-id"));
    }

    @Test
    void testTokenRevocation() throws Exception {
        mockMvc.perform(post("/oauth/token/revoke")
                .param("token", "access_token_123")
                .param("client_id", "demo-client-id")
                .param("client_secret", "demo-client-secret"))
                .andDo(print())
                .andExpect(status().isOk());
    }
}
