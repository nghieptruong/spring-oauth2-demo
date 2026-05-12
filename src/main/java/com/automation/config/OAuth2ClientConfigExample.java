package com.automation.config;

import org.springframework.context.annotation.Configuration;

/**
 * This class documents the OAuth2 client configuration needed to integrate with
 * this OAuth2 authorization server.
 *
 * Example integration for a Spring Boot OAuth2 client application:
 *
 * 1. Add to build.gradle:
 *    implementation 'org.springframework.boot:spring-boot-starter-oauth2-client'
 *
 * 2. Configure application.properties or application.yml:
 *
 *    spring:
 *      security:
 *        oauth2:
 *          client:
 *            registration:
 *              demo:
 *                client-id: demo-client-id
 *                client-secret: demo-client-secret
 *                client-authentication-method: basic
 *                authorization-grant-type: authorization_code
 *                redirect-uri: "{baseUrl}/login/oauth2/code/{registrationId}"
 *                scope: openid,profile,email
 *                client-name: OAuth2 Demo Server
 *            provider:
 *              demo:
 *                authorization-uri: http://localhost:8443/oauth/authorize
 *                token-uri: http://localhost:8443/oauth/token
 *                user-info-uri: http://localhost:8443/user
 *                user-name-attribute: sub
 *
 * 3. Example Security Configuration for OAuth2 Client:
 *
 *    @Configuration
 *    public class OAuth2ClientConfig {
 *
 *        @Bean
 *        public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
 *            http
 *                .authorizeHttpRequests(authorize -> authorize
 *                    .requestMatchers("/", "/error").permitAll()
 *                    .anyRequest().authenticated()
 *                )
 *                .oauth2Login()
 *                    .loginPage("/login")
 *                    .defaultSuccessUrl("/home")
 *                    .and()
 *                .logout()
 *                    .logoutUrl("/logout")
 *                    .logoutSuccessUrl("/");
 *
 *            return http.build();
 *        }
 *    }
 *
 * 4. Example Controller:
 *
 *    @GetMapping("/home")
 *    public String home(@RegisteredOAuth2AuthorizedClient("demo") OAuth2AuthorizedClient auth) {
 *        String accessToken = auth.getAccessToken().getTokenValue();
 *        // Use accessToken for API calls
 *        return "home";
 *    }
 */
@Configuration
public class OAuth2ClientConfigExample {
    // This class is for documentation purposes only
}
