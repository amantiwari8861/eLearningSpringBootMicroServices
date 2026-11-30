# ADR 0004 — JWT bearer authentication and role-based access

**Status** Accepted on 2026-11-28 for the current LMS increment.

## Context

Authentication used HTTP Basic on every request. The gateway called `GET /api/v1/auth/me` with the forwarded credentials to learn the caller's identity, so each protected request made an extra network hop to auth-service. Auth issued no token, and the frontend BFF encrypted the email and password in its session cookie so it could reconstruct Basic headers. Authorization used the `ROLE_ADMIN`, `ROLE_INSTRUCTOR` and `ROLE_TRAINEE` values returned by `/me`, checked by course and order from gateway-injected headers and by the UI from the session user.

## Decision

- `POST /api/v1/auth/login` verifies the password with the existing BCrypt encoder and returns `{accessToken, tokenType, expiresIn, user}`.
- The token is an HS256 JWT valid for eight hours. Its subject is the user id; claims carry `email`, `name`, `roles` and `enabled`.
- Both auth-service and the gateway read the same `JWT_SECRET` from the environment and reject secrets shorter than 32 bytes at startup. No key material is committed.
- `GET /api/v1/auth/me` accepts a Bearer token through Spring Security's resource server and returns the current user. Missing and invalid tokens keep the uniform error body from ADR 0003 with `UNAUTHENTICATED` and `INVALID_CREDENTIALS`.
- The gateway verifies the token locally with no auth-service call. It strips client-supplied identity headers and injects `X-User-Id`, `X-User-Email` and `X-User-Roles` for non-auth routes. Basic credentials are no longer accepted; public paths are unchanged.
- Course and order keep their existing `ROLE_*` checks on the injected headers. The UI keeps its role gates and refreshes the user from `/me` on each session read, so role changes take effect without editing the token.
- The frontend BFF stores the JWT in the existing AES-GCM `httpOnly` cookie and forwards `Authorization: Bearer <token>`. The account screen shows the session expiry. Postman login requests save `accessToken` for subsequent Bearer requests.

## Consequences

Protected requests no longer depend on auth-service availability, and passwords are no longer kept in the browser session cookie. Tokens cannot be individually revoked before expiry because there is no revocation store or refresh flow; rotating the shared secret requires restarting both processes and invalidates all tokens. The gateway trusts role claims from a token it verified, while downstream services continue to trust only gateway headers. Direct service ports are still not an external authorization boundary.

## Alternatives considered

- **RSA keypair**: better separation between issuer and verifier, but needs key provisioning and rotation for a local development reactor. Symmetric keys keep the setup to one environment variable.
- **Keep Basic alongside Bearer**: preserves the old Postman workflow but leaves two authentication paths and doubles the security test matrix.
- **Validate JWT in every service**: removes the header trust boundary but adds a JWT library and secret to course and order, which currently have no token handling.
- **Store the JWT in browser local storage**: simpler for a pure SPA but exposes the token to any script; the existing BFF cookie already keeps it away from JavaScript.

## Verification

`.\mvnw.cmd -fae verify` passes for all eight modules with 55 tests and no failures or errors. `AuthApiIntegrationTest` covers token issuance and Bearer `/me`; `AuthHeadersGatewayFilterTest` covers token-derived identity headers and rejection of Basic credentials; `GatewayJwtEndToEndTest` drives real signed JWTs through the gateway into a stub downstream and asserts the role header a service receives, plus rejection of Basic, missing and expired tokens; `CourseApiIntegrationTest` and `OrderApiIntegrationTest` assert admin, instructor and trainee rules, including `403 FORBIDDEN` for the wrong role. Frontend `npm run build` passes; UI role gates are verified by inspection because the repository has no JS/TS test harness.
