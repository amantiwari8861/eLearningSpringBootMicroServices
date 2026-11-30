package in.iamandroid.authservice.security;

import in.iamandroid.authservice.dto.LoginResponse;
import in.iamandroid.authservice.exception.InvalidOAuthCodeException;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

/** Short-lived, single-use bridge between the provider callback and the browser session. */
@Component
public class OAuthCodeStore {

    private static final long TTL_SECONDS = 120;

    private final Map<String, Redemption> codes = new ConcurrentHashMap<>();

    public String create(LoginResponse response) {
        Instant now = Instant.now();
        codes.entrySet().removeIf(entry -> entry.getValue().expiresAt().isBefore(now));
        String code = UUID.randomUUID().toString().replace("-", "");
        codes.put(code, new Redemption(response, now.plusSeconds(TTL_SECONDS)));
        return code;
    }

    public LoginResponse consume(String code) {
        Redemption redemption = codes.remove(code);
        if (redemption == null || redemption.expiresAt().isBefore(Instant.now())) {
            throw new InvalidOAuthCodeException();
        }
        return redemption.response();
    }

    private record Redemption(LoginResponse response, Instant expiresAt) {
    }
}
