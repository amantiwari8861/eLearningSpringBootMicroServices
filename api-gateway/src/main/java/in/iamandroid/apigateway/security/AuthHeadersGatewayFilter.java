package in.iamandroid.apigateway.security;

import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
public class AuthHeadersGatewayFilter implements GlobalFilter, Ordered {

    public static final String USER_ID_HEADER = "X-User-Id";
    public static final String USER_EMAIL_HEADER = "X-User-Email";
    public static final String USER_ROLES_HEADER = "X-User-Roles";

    private static final String BEARER_PREFIX = "Bearer ";
    private static final String INVALID_CREDENTIALS_MESSAGE = "The supplied credentials were rejected.";

    private final JwtDecoder jwtDecoder;
    private final GatewayErrorWriter errorWriter;

    public AuthHeadersGatewayFilter(JwtDecoder jwtDecoder, GatewayErrorWriter errorWriter) {
        this.jwtDecoder = jwtDecoder;
        this.errorWriter = errorWriter;
    }

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerWebExchange sanitizedExchange = withoutClientIdentityHeaders(exchange);
        ServerHttpRequest request = sanitizedExchange.getRequest();
        String path = request.getPath().value();

        if (isPublicPath(path, request.getMethod())) {
            return chain.filter(withoutForwardedAuthorization(sanitizedExchange));
        }

        String authorization = request.getHeaders().getFirst(HttpHeaders.AUTHORIZATION);
        if (authorization == null) {
            return unauthenticated(sanitizedExchange);
        }

        // Auth routes validate the bearer token themselves; other services trust the headers below.
        ServerWebExchange downstreamExchange = path.startsWith("/api/v1/auth/")
                ? sanitizedExchange
                : withoutForwardedAuthorization(sanitizedExchange);

        return authenticate(authorization)
                .flatMap(outcome -> {
                    if (outcome.failed()) {
                        return errorWriter.write(downstreamExchange, outcome.status(), outcome.code(), outcome.message());
                    }

                    GatewayIdentity identity = outcome.identity().orElse(null);
                    if (!isUsableIdentity(identity)) {
                        return invalidIdentity(downstreamExchange);
                    }

                    return path.startsWith("/api/v1/auth/")
                            ? chain.filter(downstreamExchange)
                            : chain.filter(withIdentityHeaders(downstreamExchange, identity));
                });
    }

    @Override
    public int getOrder() {
        return Ordered.HIGHEST_PRECEDENCE;
    }

    private Mono<AuthOutcome> authenticate(String authorization) {
        if (!authorization.startsWith(BEARER_PREFIX)) {
            return Mono.just(invalidCredentials());
        }
        String token = authorization.substring(BEARER_PREFIX.length()).trim();
        if (token.isEmpty()) {
            return Mono.just(invalidCredentials());
        }
        return Mono.fromCallable(() -> jwtDecoder.decode(token))
                .map(jwt -> AuthOutcome.success(Optional.ofNullable(toIdentity(jwt))))
                .onErrorResume(error -> Mono.just(invalidCredentials()));
    }

    private GatewayIdentity toIdentity(Jwt jwt) {
        String userId = jwt.getSubject();
        String email = jwt.getClaimAsString("email");
        List<String> roles = jwt.getClaimAsStringList("roles");
        Boolean enabled = jwt.getClaim("enabled");
        if (userId == null || email == null || email.isBlank()) {
            return null;
        }
        try {
            return new GatewayIdentity(
                    UUID.fromString(userId),
                    email,
                    roles == null ? Set.of() : new HashSet<>(roles),
                    Boolean.TRUE.equals(enabled));
        } catch (IllegalArgumentException exception) {
            return null;
        }
    }

    private boolean isPublicPath(String path, HttpMethod method) {
        return path.equals("/api/v1/auth/register")
                || path.equals("/api/v1/auth/login")
                || path.equals("/api/v1/auth/oauth/exchange")
                || path.startsWith("/oauth2/")
                || path.startsWith("/login/oauth2/")
                || path.startsWith("/actuator/")
                || (method == HttpMethod.GET
                        && (path.equals("/api/v1/courses") || path.startsWith("/api/v1/courses/")));
    }

    private ServerWebExchange withoutClientIdentityHeaders(ServerWebExchange exchange) {
        ServerHttpRequest request = exchange.getRequest().mutate()
                .headers(headers -> {
                    headers.remove(USER_ID_HEADER);
                    headers.remove(USER_EMAIL_HEADER);
                    headers.remove(USER_ROLES_HEADER);
                })
                .build();
        return exchange.mutate().request(request).build();
    }

    private ServerWebExchange withoutForwardedAuthorization(ServerWebExchange exchange) {
        ServerHttpRequest request = exchange.getRequest().mutate()
                .headers(headers -> headers.remove(HttpHeaders.AUTHORIZATION))
                .build();
        return exchange.mutate().request(request).build();
    }

    private boolean isUsableIdentity(GatewayIdentity identity) {
        return identity != null
                && identity.enabled()
                && identity.id() != null
                && identity.email() != null
                && !identity.email().isBlank();
    }

    private ServerWebExchange withIdentityHeaders(ServerWebExchange exchange, GatewayIdentity identity) {
        Set<String> roles = identity.roles() == null ? Set.of() : identity.roles();
        String rolesHeader = roles.stream()
                .map(role -> role.startsWith("ROLE_") ? role : "ROLE_" + role)
                .sorted()
                .collect(Collectors.joining(","));

        ServerHttpRequest request = exchange.getRequest().mutate()
                .headers(headers -> {
                    headers.set(USER_ID_HEADER, identity.id().toString());
                    headers.set(USER_EMAIL_HEADER, identity.email());
                    headers.set(USER_ROLES_HEADER, rolesHeader);
                })
                .build();
        return exchange.mutate().request(request).build();
    }

    private Mono<Void> unauthenticated(ServerWebExchange exchange) {
        exchange.getResponse().getHeaders().set(HttpHeaders.WWW_AUTHENTICATE, "Bearer realm=\"lms\"");
        return errorWriter.write(exchange, HttpStatus.UNAUTHORIZED,
                "UNAUTHENTICATED", "Authentication is required to access this resource.");
    }

    private Mono<Void> invalidIdentity(ServerWebExchange exchange) {
        exchange.getResponse().getHeaders().set(HttpHeaders.WWW_AUTHENTICATE, "Bearer realm=\"lms\"");
        return errorWriter.write(exchange, HttpStatus.UNAUTHORIZED,
                "INVALID_IDENTITY", "The authenticated identity could not be used.");
    }

    private static AuthOutcome invalidCredentials() {
        return AuthOutcome.failure(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS", INVALID_CREDENTIALS_MESSAGE);
    }

    private record AuthOutcome(
            Optional<GatewayIdentity> identity,
            HttpStatus status,
            String code,
            String message
    ) {
        private static AuthOutcome success(Optional<GatewayIdentity> identity) {
            return new AuthOutcome(identity, null, null, null);
        }

        private static AuthOutcome failure(HttpStatus status, String code, String message) {
            return new AuthOutcome(Optional.empty(), status, code, message);
        }

        private boolean failed() {
            return status != null;
        }
    }
}
