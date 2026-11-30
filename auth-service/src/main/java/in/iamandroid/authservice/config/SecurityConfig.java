package in.iamandroid.authservice.config;

import in.iamandroid.authservice.security.ApiErrorResponseWriter;
import in.iamandroid.authservice.security.CustomUserDetailsService;
import in.iamandroid.authservice.security.OAuth2FailureHandler;
import in.iamandroid.authservice.security.OAuth2SuccessHandler;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
@RequiredArgsConstructor
public class SecurityConfig {

    private final CustomUserDetailsService userDetailsService;
    private final ApiErrorResponseWriter errorResponseWriter;
    private final OAuth2SuccessHandler oauth2SuccessHandler;
    private final OAuth2FailureHandler oauth2FailureHandler;

    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration configuration) throws Exception {
        return configuration.getAuthenticationManager();
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http, @Value("${management.server.port:-1}") int managementPort
    ) throws Exception {
        http
                .csrf(csrf -> csrf.disable())
                .userDetailsService(userDetailsService)
                .authorizeHttpRequests(requests -> requests
                        .requestMatchers(HttpMethod.POST, "/api/v1/auth/register", "/api/v1/auth/login",
                                "/api/v1/auth/oauth/exchange").permitAll()
                        .requestMatchers("/oauth2/**", "/login/oauth2/**").permitAll()
                        .requestMatchers("/actuator/health").permitAll()
                        .requestMatchers(request -> request.getLocalPort() == managementPort
                                && HttpMethod.GET.matches(request.getMethod())
                                && "/actuator/prometheus".equals(request.getRequestURI())).permitAll()
                        .anyRequest().authenticated())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .oauth2Login(oauth2 -> oauth2
                        .successHandler(oauth2SuccessHandler)
                        .failureHandler(oauth2FailureHandler))
                .oauth2ResourceServer(oauth2 -> oauth2
                        .jwt(Customizer.withDefaults())
                        .authenticationEntryPoint((request, response, exception) -> {
                            response.setHeader(HttpHeaders.WWW_AUTHENTICATE, "Bearer realm=\"lms\"");
                            boolean supplied = request.getHeader(HttpHeaders.AUTHORIZATION) != null;
                            errorResponseWriter.write(request, response, HttpStatus.UNAUTHORIZED,
                                    supplied ? "INVALID_CREDENTIALS" : "UNAUTHENTICATED",
                                    supplied ? "The supplied bearer token is invalid or expired."
                                            : "Authentication is required to access this resource.");
                        }))
                .exceptionHandling(exceptions -> exceptions
                        .authenticationEntryPoint((request, response, exception) -> {
                            response.setHeader(HttpHeaders.WWW_AUTHENTICATE, "Bearer realm=\"lms\"");
                            errorResponseWriter.write(request, response, HttpStatus.UNAUTHORIZED,
                                    "UNAUTHENTICATED", "Authentication is required to access this resource.");
                        })
                        .accessDeniedHandler((request, response, exception) ->
                                errorResponseWriter.write(request, response, HttpStatus.FORBIDDEN,
                                        "FORBIDDEN", "You do not have permission to access this resource.")));

        return http.build();
    }
}
