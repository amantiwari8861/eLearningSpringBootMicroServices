package in.iamandroid.apigateway;

import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Collection;
import java.util.UUID;

final class TestJwt {

    static final String SECRET = UUID.randomUUID().toString() + UUID.randomUUID().toString();
    private static final SecretKey KEY = new SecretKeySpec(SECRET.getBytes(StandardCharsets.UTF_8), "HmacSHA256");

    private TestJwt() {
    }

    static JwtDecoder decoder() {
        NimbusJwtDecoder decoder = NimbusJwtDecoder.withSecretKey(KEY)
                .macAlgorithm(MacAlgorithm.HS256)
                .build();
        decoder.setJwtValidator(JwtValidators.createDefaultWithIssuer("lms-auth"));
        return decoder;
    }

    static String token(String userId, String email, Collection<String> roles, boolean enabled, Instant expiresAt) {
        return token(userId, email, roles, enabled, Instant.now().minusSeconds(5), expiresAt);
    }

    static String expiredToken(String userId, String email, Collection<String> roles) {
        Instant now = Instant.now();
        return token(userId, email, roles, true, now.minusSeconds(120), now.minusSeconds(60));
    }

    private static String token(
            String userId,
            String email,
            Collection<String> roles,
            boolean enabled,
            Instant issuedAt,
            Instant expiresAt
    ) {
        JwtClaimsSet claims = JwtClaimsSet.builder()
                .issuer("lms-auth")
                .issuedAt(issuedAt)
                .expiresAt(expiresAt)
                .subject(userId)
                .claim("email", email)
                .claim("roles", roles)
                .claim("enabled", enabled)
                .build();
        JwtEncoder encoder = NimbusJwtEncoder.withSecretKey(KEY)
                .algorithm(MacAlgorithm.HS256)
                .build();
        return encoder.encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims))
                .getTokenValue();
    }
}
