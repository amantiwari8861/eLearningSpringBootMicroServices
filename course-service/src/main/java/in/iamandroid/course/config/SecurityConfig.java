package in.iamandroid.course.config;

import in.iamandroid.course.security.ApiErrorResponseWriter;
import in.iamandroid.course.security.IdentityHeaderAuthenticationFilter;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
@RequiredArgsConstructor
public class SecurityConfig {

    private final IdentityHeaderAuthenticationFilter identityHeaderFilter;
    private final ApiErrorResponseWriter errorResponseWriter;

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http, @Value("${management.server.port:-1}") int managementPort
    ) throws Exception {
        http
                .csrf(csrf -> csrf.disable())
                .addFilterBefore(identityHeaderFilter, UsernamePasswordAuthenticationFilter.class)
                .authorizeHttpRequests(requests -> requests
                        .requestMatchers("/actuator/health").permitAll()
                        .requestMatchers(request -> request.getLocalPort() == managementPort
                                && HttpMethod.GET.matches(request.getMethod())
                                && "/actuator/prometheus".equals(request.getRequestURI())).permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/v1/courses", "/api/v1/courses/**").permitAll()
                        .requestMatchers(
                                HttpMethod.POST,
                                "/api/v1/courses/categories",
                                "/api/v1/courses",
                                "/api/v1/courses/*/modules",
                                "/api/v1/courses/*/modules/*/lessons"
                        ).hasAnyRole("ADMIN", "INSTRUCTOR")
                        .anyRequest().authenticated())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .httpBasic(basic -> basic.disable())
                .exceptionHandling(exceptions -> exceptions
                        .authenticationEntryPoint((request, response, exception) -> {
                            response.setHeader(HttpHeaders.WWW_AUTHENTICATE, "Bearer realm=\"lms\"");
                            errorResponseWriter.write(request, response, HttpStatus.UNAUTHORIZED,
                                    "UNAUTHENTICATED", "Authentication is required to access this resource.");
                        })
                        .accessDeniedHandler((request, response, exception) ->
                                errorResponseWriter.write(request, response, HttpStatus.FORBIDDEN,
                                        "FORBIDDEN", "You do not have permission to perform this action.")));

        return http.build();
    }
}
