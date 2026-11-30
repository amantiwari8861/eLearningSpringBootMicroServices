package in.iamandroid.authservice;

import java.util.UUID;

final class AuthTestJwt {

    static final String SECRET = UUID.randomUUID().toString() + UUID.randomUUID().toString();

    private AuthTestJwt() {
    }
}
