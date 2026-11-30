package in.iamandroid.authservice.service;

import in.iamandroid.authservice.config.JwtConfig;
import in.iamandroid.authservice.dto.UserResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class JwtTokenService {

    private final JwtEncoder jwtEncoder;

    public String issue(UserResponse user) {
        Instant now = Instant.now();
        Set<String> roles = user.roles() == null
                ? Set.of()
                : user.roles().stream().map(Enum::name).sorted().collect(Collectors.toSet());

        JwtClaimsSet claims = JwtClaimsSet.builder()
                .issuer(JwtConfig.ISSUER)
                .issuedAt(now)
                .expiresAt(now.plusSeconds(JwtConfig.TOKEN_TTL_SECONDS))
                .subject(user.id().toString())
                .claim("email", user.email())
                .claim("name", user.name())
                .claim("roles", roles)
                .claim("enabled", user.enabled())
                .build();

        JwsHeader header = JwsHeader.with(MacAlgorithm.HS256).build();
        return jwtEncoder.encode(JwtEncoderParameters.from(header, claims)).getTokenValue();
    }
}
