package in.iamandroid.apigateway;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import in.iamandroid.apigateway.security.AuthHeadersGatewayFilter;
import in.iamandroid.apigateway.security.GatewayErrorWriter;
import org.junit.jupiter.api.Test;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.mock.http.server.reactive.MockServerHttpRequest;
import org.springframework.mock.web.server.MockServerWebExchange;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.time.Instant;
import java.util.List;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicReference;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class AuthHeadersGatewayFilterTest {

    private static final String USER_ID = "197b7a63-5541-5052-88db-7a1eb783cd44";
    private static final String USER_EMAIL = "dummy.validation+trainee@example.invalid";

    private final ObjectMapper objectMapper = new ObjectMapper().findAndRegisterModules();

    @Test
    void validatesTokenAndReplacesClientIdentityHeaders() {
        AuthHeadersGatewayFilter filter = filter();
        MockServerWebExchange exchange = MockServerWebExchange.from(
                MockServerHttpRequest.get("/api/v1/orders/enrollments/me")
                        .header(HttpHeaders.AUTHORIZATION, bearer(validToken()))
                        .header(AuthHeadersGatewayFilter.USER_ID_HEADER, "spoofed")
                        .build());

        AtomicReference<ServerWebExchange> forwarded = new AtomicReference<>();
        GatewayFilterChain chain = next -> {
            forwarded.set(next);
            return Mono.empty();
        };

        filter.filter(exchange, chain).block();

        assertEquals(USER_ID,
                forwarded.get().getRequest().getHeaders().getFirst(AuthHeadersGatewayFilter.USER_ID_HEADER));
        assertEquals(USER_EMAIL,
                forwarded.get().getRequest().getHeaders().getFirst(AuthHeadersGatewayFilter.USER_EMAIL_HEADER));
        assertEquals("ROLE_TRAINEE",
                forwarded.get().getRequest().getHeaders().getFirst(AuthHeadersGatewayFilter.USER_ROLES_HEADER));
        assertNull(forwarded.get().getRequest().getHeaders().getFirst(HttpHeaders.AUTHORIZATION));
    }

    @Test
    void rejectsRequestsWithoutToken() throws Exception {
        MockServerWebExchange exchange = MockServerWebExchange.from(
                MockServerHttpRequest.get("/api/v1/orders/enrollments/me").build());
        AtomicBoolean chainCalled = new AtomicBoolean(false);

        filter().filter(exchange, next -> {
            chainCalled.set(true);
            return Mono.empty();
        }).block();

        assertFalse(chainCalled.get());
        assertApiError(exchange, HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED",
                "Authentication is required to access this resource.");
        assertEquals("Bearer realm=\"lms\"", exchange.getResponse().getHeaders().getFirst(HttpHeaders.WWW_AUTHENTICATE));
    }

    @Test
    void rejectsBasicCredentials() throws Exception {
        MockServerWebExchange exchange = MockServerWebExchange.from(
                MockServerHttpRequest.get("/api/v1/orders/enrollments/me")
                        .header(HttpHeaders.AUTHORIZATION, "Basic dXNlcjp3cm9uZw==")
                        .build());
        AtomicBoolean chainCalled = new AtomicBoolean(false);

        filter().filter(exchange, next -> {
            chainCalled.set(true);
            return Mono.empty();
        }).block();

        assertFalse(chainCalled.get());
        assertApiError(exchange, HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS",
                "The supplied credentials were rejected.");
    }

    @Test
    void rejectsMalformedToken() throws Exception {
        MockServerWebExchange exchange = exchangeWithBearer("not-a-jwt");
        AtomicBoolean chainCalled = new AtomicBoolean(false);

        filter().filter(exchange, next -> {
            chainCalled.set(true);
            return Mono.empty();
        }).block();

        assertFalse(chainCalled.get());
        assertApiError(exchange, HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS",
                "The supplied credentials were rejected.");
    }

    @Test
    void rejectsExpiredToken() throws Exception {
        String expired = TestJwt.expiredToken(USER_ID, USER_EMAIL, List.of("ROLE_TRAINEE"));
        MockServerWebExchange exchange = exchangeWithBearer(expired);
        AtomicBoolean chainCalled = new AtomicBoolean(false);

        filter().filter(exchange, next -> {
            chainCalled.set(true);
            return Mono.empty();
        }).block();

        assertFalse(chainCalled.get());
        assertApiError(exchange, HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS",
                "The supplied credentials were rejected.");
    }

    @Test
    void publicCourseGetDoesNotRequireToken() {
        MockServerWebExchange exchange = MockServerWebExchange.from(
                MockServerHttpRequest.get("/api/v1/courses")
                        .header(HttpHeaders.AUTHORIZATION, bearer(validToken()))
                        .header(AuthHeadersGatewayFilter.USER_ID_HEADER, "spoofed")
                        .build());
        AtomicReference<ServerWebExchange> forwarded = new AtomicReference<>();

        filter().filter(exchange, next -> {
            forwarded.set(next);
            return Mono.empty();
        }).block();

        assertNull(forwarded.get().getRequest().getHeaders().getFirst(AuthHeadersGatewayFilter.USER_ID_HEADER));
        assertNull(forwarded.get().getRequest().getHeaders().getFirst(HttpHeaders.AUTHORIZATION));
        assertEquals("/api/v1/courses", forwarded.get().getRequest().getPath().value());
    }

    @Test
    void coursePostStillRequiresToken() throws Exception {
        MockServerWebExchange exchange = MockServerWebExchange.from(
                MockServerHttpRequest.post("/api/v1/courses").body("{}"));
        AtomicBoolean chainCalled = new AtomicBoolean(false);

        filter().filter(exchange, next -> {
            chainCalled.set(true);
            return Mono.empty();
        }).block();

        assertFalse(chainCalled.get());
        assertApiError(exchange, HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED",
                "Authentication is required to access this resource.");
    }

    @Test
    void publicRegistrationDoesNotForwardClientIdentityHeaders() {
        MockServerWebExchange exchange = MockServerWebExchange.from(
                MockServerHttpRequest.post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .header(HttpHeaders.AUTHORIZATION, bearer(validToken()))
                        .header(AuthHeadersGatewayFilter.USER_ID_HEADER, "spoofed")
                        .body("{}"));
        AtomicReference<ServerWebExchange> forwarded = new AtomicReference<>();

        filter().filter(exchange, next -> {
            forwarded.set(next);
            return Mono.empty();
        }).block();

        assertNull(forwarded.get().getRequest().getHeaders().getFirst(AuthHeadersGatewayFilter.USER_ID_HEADER));
        assertNull(forwarded.get().getRequest().getHeaders().getFirst(HttpHeaders.AUTHORIZATION));
        assertEquals("/api/v1/auth/register", forwarded.get().getRequest().getPath().value());
    }

    @Test
    void publicLoginDoesNotForwardClientIdentityHeaders() {
        MockServerWebExchange exchange = MockServerWebExchange.from(
                MockServerHttpRequest.post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .header(HttpHeaders.AUTHORIZATION, bearer(validToken()))
                        .header(AuthHeadersGatewayFilter.USER_ID_HEADER, "spoofed")
                        .body("{}"));
        AtomicReference<ServerWebExchange> forwarded = new AtomicReference<>();

        filter().filter(exchange, next -> {
            forwarded.set(next);
            return Mono.empty();
        }).block();

        assertNull(forwarded.get().getRequest().getHeaders().getFirst(AuthHeadersGatewayFilter.USER_ID_HEADER));
        assertNull(forwarded.get().getRequest().getHeaders().getFirst(HttpHeaders.AUTHORIZATION));
        assertEquals("/api/v1/auth/login", forwarded.get().getRequest().getPath().value());
    }

    @Test
    void oauthBrowserPathsArePublicAndStripClientIdentityHeaders() {
        for (String path : List.of("/oauth2/authorization/google", "/login/oauth2/code/github")) {
            MockServerWebExchange exchange = MockServerWebExchange.from(
                    MockServerHttpRequest.get(path)
                            .header(AuthHeadersGatewayFilter.USER_ID_HEADER, "spoofed"));
            AtomicReference<ServerWebExchange> forwarded = new AtomicReference<>();

            filter().filter(exchange, next -> {
                forwarded.set(next);
                return Mono.empty();
            }).block();

            assertEquals(path, forwarded.get().getRequest().getPath().value());
            assertNull(forwarded.get().getRequest().getHeaders().getFirst(AuthHeadersGatewayFilter.USER_ID_HEADER));
        }
    }

    @Test
    void downstreamFailureIsNotReportedAsUnauthorized() {
        MockServerWebExchange exchange = exchangeWithBearer(validToken());

        IllegalStateException thrown = assertThrows(IllegalStateException.class,
                () -> filter().filter(exchange, next -> Mono.error(new IllegalStateException("upstream failure")))
                        .block());

        assertEquals("upstream failure", thrown.getMessage());
        assertNull(exchange.getResponse().getStatusCode());
    }

    @Test
    void protectedAuthRouteKeepsBearerTokenAndStripsIdentityHeaders() {
        String token = validToken();
        MockServerWebExchange exchange = MockServerWebExchange.from(
                MockServerHttpRequest.get("/api/v1/auth/me")
                        .header(HttpHeaders.AUTHORIZATION, bearer(token))
                        .header(AuthHeadersGatewayFilter.USER_ID_HEADER, "spoofed")
                        .build());
        AtomicReference<ServerWebExchange> forwarded = new AtomicReference<>();

        filter().filter(exchange, next -> {
            forwarded.set(next);
            return Mono.empty();
        }).block();

        assertEquals(bearer(token), forwarded.get().getRequest().getHeaders().getFirst(HttpHeaders.AUTHORIZATION));
        assertNull(forwarded.get().getRequest().getHeaders().getFirst(AuthHeadersGatewayFilter.USER_ID_HEADER));
    }

    @Test
    void identityWithoutUsableIdOrEmailIsRejected() throws Exception {
        MockServerWebExchange exchange = exchangeWithBearer(
                TestJwt.token("", "", List.of("ROLE_TRAINEE"), true, Instant.now().plusSeconds(3600)));
        AtomicBoolean chainCalled = new AtomicBoolean(false);

        filter().filter(exchange, next -> {
            chainCalled.set(true);
            return Mono.empty();
        }).block();

        assertFalse(chainCalled.get());
        assertApiError(exchange, HttpStatus.UNAUTHORIZED, "INVALID_IDENTITY",
                "The authenticated identity could not be used.");
    }

    @Test
    void disabledIdentityIsRejected() throws Exception {
        MockServerWebExchange exchange = exchangeWithBearer(
                TestJwt.token(USER_ID, USER_EMAIL, List.of("ROLE_TRAINEE"), false, Instant.now().plusSeconds(3600)));
        AtomicBoolean chainCalled = new AtomicBoolean(false);

        filter().filter(exchange, next -> {
            chainCalled.set(true);
            return Mono.empty();
        }).block();

        assertFalse(chainCalled.get());
        assertApiError(exchange, HttpStatus.UNAUTHORIZED, "INVALID_IDENTITY",
                "The authenticated identity could not be used.");
    }

    @Test
    void rolesWithoutPrefixAreNormalized() {
        String token = TestJwt.token(USER_ID, USER_EMAIL, List.of("ADMIN", "INSTRUCTOR"), true,
                Instant.now().plusSeconds(3600));
        MockServerWebExchange exchange = exchangeWithBearer(token);
        AtomicReference<ServerWebExchange> forwarded = new AtomicReference<>();

        filter().filter(exchange, next -> {
            forwarded.set(next);
            return Mono.empty();
        }).block();

        assertEquals("ROLE_ADMIN,ROLE_INSTRUCTOR",
                forwarded.get().getRequest().getHeaders().getFirst(AuthHeadersGatewayFilter.USER_ROLES_HEADER));
    }

    private void assertApiError(
            MockServerWebExchange exchange,
            HttpStatus status,
            String code,
            String message
    ) throws Exception {
        assertEquals(status, exchange.getResponse().getStatusCode());
        assertEquals(MediaType.APPLICATION_JSON, exchange.getResponse().getHeaders().getContentType());
        JsonNode body = objectMapper.readTree(exchange.getResponse().getBodyAsString().block());
        assertEquals(status.value(), body.get("status").asInt());
        assertEquals(code, body.get("code").asText());
        assertEquals(message, body.get("message").asText());
        assertEquals(exchange.getRequest().getPath().value(), body.get("path").asText());
        assertTrue(body.hasNonNull("timestamp"));
        assertTrue(body.get("errors").isArray());
    }

    private AuthHeadersGatewayFilter filter() {
        return new AuthHeadersGatewayFilter(TestJwt.decoder(), new GatewayErrorWriter(objectMapper));
    }

    private String validToken() {
        return TestJwt.token(USER_ID, USER_EMAIL, List.of("ROLE_TRAINEE"), true,
                Instant.now().plusSeconds(3600));
    }

    private String bearer(String token) {
        return "Bearer " + token;
    }

    private MockServerWebExchange exchangeWithBearer(String token) {
        return MockServerWebExchange.from(
                MockServerHttpRequest.get("/api/v1/orders/enrollments/me")
                        .header(HttpHeaders.AUTHORIZATION, bearer(token))
                        .build());
    }
}
