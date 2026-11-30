package in.iamandroid.apigateway;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webtestclient.autoconfigure.AutoConfigureWebTestClient;
import org.springframework.http.HttpHeaders;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.reactive.server.WebTestClient;

import java.io.IOException;
import java.io.OutputStream;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicInteger;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Drives a real signed JWT through the full gateway filter chain into a stub
 * downstream. The stub echoes the headers it received, so the assertions cover
 * what a service such as course-service would actually see after the gateway
 * verified the token and rewrote the identity headers.
 */
@SpringBootTest
@AutoConfigureWebTestClient
class GatewayJwtEndToEndTest {

    private static final String USER_ID = "197b7a63-5541-5052-88db-7a1eb783cd44";
    private static final String EMAIL = "dummy.validation+admin@example.invalid";
    private static final AtomicInteger DOWNSTREAM_CALLS = new AtomicInteger();
    private static HttpServer downstream;

    @Autowired
    private WebTestClient webTestClient;

    @Autowired
    private JwtDecoder jwtDecoder;

    private WebTestClient client;

    @Test
    void contextDecoderAcceptsTheTestToken() {
        String token = token(List.of("ROLE_ADMIN"), Instant.now().plusSeconds(3600));
        assertNotNull(jwtDecoder.decode(token));
    }

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("JWT_SECRET", () -> TestJwt.SECRET);
        // Supply the whole route list so the binder sees complete indexed definitions.
        // The course route points at the stub instead of a Eureka service.
        String stub = downstreamUri();
        registry.add("spring.cloud.gateway.server.webflux.routes[0].id", () -> "course-stub");
        registry.add("spring.cloud.gateway.server.webflux.routes[0].uri", () -> stub);
        registry.add("spring.cloud.gateway.server.webflux.routes[0].predicates[0]", () -> "Path=/api/v1/courses/**");
        registry.add("spring.cloud.gateway.server.webflux.routes[1].id", () -> "auth-service");
        registry.add("spring.cloud.gateway.server.webflux.routes[1].uri", () -> "lb://AUTH-SERVICE");
        registry.add("spring.cloud.gateway.server.webflux.routes[1].predicates[0]", () -> "Path=/api/v1/auth/**");
        registry.add("spring.cloud.gateway.server.webflux.routes[2].id", () -> "order-service");
        registry.add("spring.cloud.gateway.server.webflux.routes[2].uri", () -> "lb://ORDER-SERVICE");
        registry.add("spring.cloud.gateway.server.webflux.routes[2].predicates[0]", () -> "Path=/api/v1/orders/**");
        registry.add("spring.cloud.gateway.server.webflux.routes[3].id", () -> "ai-service");
        registry.add("spring.cloud.gateway.server.webflux.routes[3].uri", () -> "lb://AI-SERVICE");
        registry.add("spring.cloud.gateway.server.webflux.routes[3].predicates[0]", () -> "Path=/api/v1/ai/**");
    }

    @BeforeEach
    void reset() {
        DOWNSTREAM_CALLS.set(0);
        // The default 5s response timeout is too tight when the whole reactor runs.
        client = webTestClient.mutate().responseTimeout(Duration.ofSeconds(30)).build();
    }

    @AfterAll
    static void stopDownstream() {
        if (downstream != null) {
            downstream.stop(0);
            downstream = null;
        }
    }

    @Test
    void adminJwtReachesDownstreamWithAdminRoleAndNoClientHeaders() {
        String token = token(List.of("ROLE_ADMIN"), Instant.now().plusSeconds(3600));

        postCourseWrite(token)
                .expectStatus().isOk()
                .expectBody(String.class).value(body -> {
                    JsonNode json = parse(body);
                    assertEquals(USER_ID, json.get("userId").asText());
                    assertEquals(EMAIL, json.get("email").asText());
                    assertEquals("ROLE_ADMIN", json.get("roles").asText());
                    assertTrue(json.get("authorization").isNull());
                });

        assertEquals(1, DOWNSTREAM_CALLS.get());
    }

    @Test
    void traineeJwtReachesDownstreamWithTraineeRole() {
        String token = token(List.of("ROLE_TRAINEE"), Instant.now().plusSeconds(3600));

        postCourseWrite(token)
                .expectStatus().isOk()
                .expectBody(String.class).value(body -> {
                    JsonNode json = parse(body);
                    assertEquals("ROLE_TRAINEE", json.get("roles").asText());
                    assertEquals(USER_ID, json.get("userId").asText());
                });

        assertEquals(1, DOWNSTREAM_CALLS.get());
    }

    @Test
    void publicCourseReadReachesDownstreamWithoutIdentityHeaders() {
        client.get().uri("http://localhost:8080/api/v1/courses").exchange()
                .expectStatus().isOk()
                .expectBody(String.class).value(body -> {
                    JsonNode json = parse(body);
                    assertTrue(json.get("userId").isNull());
                    assertTrue(json.get("email").isNull());
                    assertTrue(json.get("roles").isNull());
                    assertTrue(json.get("authorization").isNull());
                });

        assertEquals(1, DOWNSTREAM_CALLS.get());
    }

    @Test
    void basicCredentialsAreRejectedBeforeDownstream() {
        client.post().uri("http://localhost:8080/api/v1/courses/categories")
                .header(HttpHeaders.AUTHORIZATION, "Basic dXNlcjp3cm9uZw==")
                .exchange()
                .expectStatus().isUnauthorized()
                .expectBody().jsonPath("$.code").isEqualTo("INVALID_CREDENTIALS");

        assertEquals(0, DOWNSTREAM_CALLS.get());
    }

    @Test
    void missingTokenAndForgedHeadersAreRejectedBeforeDownstream() {
        client.post().uri("http://localhost:8080/api/v1/courses/categories")
                .header("X-User-Id", USER_ID)
                .header("X-User-Email", EMAIL)
                .header("X-User-Roles", "ROLE_ADMIN")
                .exchange()
                .expectStatus().isUnauthorized()
                .expectBody().jsonPath("$.code").isEqualTo("UNAUTHENTICATED");

        assertEquals(0, DOWNSTREAM_CALLS.get());
    }

    @Test
    void expiredJwtIsRejectedBeforeDownstream() {
        String token = TestJwt.expiredToken(USER_ID, EMAIL, List.of("ROLE_ADMIN"));

        postCourseWrite(token)
                .expectStatus().isUnauthorized()
                .expectBody().jsonPath("$.code").isEqualTo("INVALID_CREDENTIALS");

        assertEquals(0, DOWNSTREAM_CALLS.get());
    }

    private WebTestClient.ResponseSpec postCourseWrite(String token) {
        return client.post().uri("http://localhost:8080/api/v1/courses/categories")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                .header("X-User-Id", "spoofed")
                .header("X-User-Email", "spoofed@example.invalid")
                .header("X-User-Roles", "ROLE_TRAINEE")
                .exchange();
    }

    private String token(List<String> roles, Instant expiresAt) {
        return TestJwt.token(USER_ID, EMAIL, roles, true, expiresAt);
    }

    private static synchronized String downstreamUri() {
        if (downstream == null) {
            try {
                downstream = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
                downstream.setExecutor(Executors.newCachedThreadPool());
                HttpHandler handler = GatewayJwtEndToEndTest::echoIdentity;
                downstream.createContext("/api/v1/courses", handler);
                downstream.start();
            } catch (IOException exception) {
                throw new IllegalStateException("Could not start stub downstream", exception);
            }
        }
        return "http://" + downstream.getAddress().getHostString() + ":" + downstream.getAddress().getPort();
    }

    private static void echoIdentity(HttpExchange exchange) throws IOException {
        exchange.getRequestBody().readAllBytes();
        com.sun.net.httpserver.Headers headers = exchange.getRequestHeaders();
        String body = "{"
                + "\"userId\":" + json(headers.getFirst("X-User-Id"))
                + ",\"email\":" + json(headers.getFirst("X-User-Email"))
                + ",\"roles\":" + json(headers.getFirst("X-User-Roles"))
                + ",\"authorization\":" + json(headers.getFirst("Authorization"))
                + "}";
        DOWNSTREAM_CALLS.incrementAndGet();
        byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().set("Content-Type", "application/json");
        exchange.sendResponseHeaders(200, bytes.length);
        try (OutputStream output = exchange.getResponseBody()) {
            output.write(bytes);
        }
    }

    private static JsonNode parse(String body) {
        try {
            return new ObjectMapper().readTree(body);
        } catch (IOException exception) {
            throw new IllegalStateException("Stub response was not JSON: " + body, exception);
        }
    }

    private static String json(String value) {
        if (value == null) {
            return "null";
        }
        return "\"" + value.replace("\\", "\\\\").replace("\"", "\\\"") + "\"";
    }
}
