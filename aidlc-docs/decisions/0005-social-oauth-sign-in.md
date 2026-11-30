# ADR 0005 — Social sign-in with Google, GitHub and Facebook

**Status** Accepted on 2026-11-29 for the current LMS increment.

## Context

The UI had a sign-in/up modal but no dedicated `/login` or `/register` page. Auth-service used `spring-boot-starter-oauth2-resource-server` only to validate its own HS256 tokens; it had no OAuth2 client, so no Google, GitHub or Facebook login was possible. The gateway routes only `/api/v1/auth/**`, and no provider credentials exist in the repository. The chosen behavior is to link by verified email: an existing enabled account keeps its roles, and a new provider identity creates a `ROLE_TRAINEE` account.

## Decision

- Auth-service adds `spring-boot-starter-oauth2-client` with `google`, `github` and `facebook` registrations. Client ids and secrets come only from environment variables; the checked-in defaults are the non-working value `missing`. Compose forwards all six variables to auth-service and also passes the frontend and public gateway origins used for redirects.
- The gateway forwards `/oauth2/**` and `/login/oauth2/**` to auth-service as public browser navigations, and the identity filter treats those paths plus `POST /api/v1/auth/oauth/exchange` as public. The exchange endpoint uses the uniform error contract with `INVALID_OAUTH_CODE` for a bad, expired or reused code.
- The success handler accepts a verified email: Google's `email_verified` claim, a GitHub verified email (including the `/user/emails` fallback), or the Facebook profile email. It rejects a missing email and a disabled local account. An existing enabled account is reused with its current roles; a new account is created with an unusable random password hash and `ROLE_TRAINEE`.
- The callback redirects to the frontend with a 120-second, single-use code. `POST /api/v1/auth/oauth/exchange` converts that code to the same `{accessToken, tokenType, expiresIn, user}` response as password login. The frontend BFF then creates the existing encrypted, `httpOnly` session cookie.
- The frontend adds `/login` and `/register` pages with provider buttons, an `/auth/callback` page that completes the session, and BFF redirect/exchange routes. Email/password sign-in and the modal remain available.

## Consequences

Provider credentials must be supplied locally and each callback URL registered with the provider before a flow can succeed; no live provider flow was exercised in this increment. The one-time code is held in an in-memory store, so multiple auth-service replicas would need a shared store or sticky routing. Social login cannot grant instructor or admin roles: new identities are trainees, and provider email matching never changes an existing account's roles. Tokens still expire after eight hours because no refresh token was added.

## Alternatives considered

- **UI buttons only**: quickest visual prototype, but no real authentication or account creation.
- **Always create a new account**: avoids linking to a password account, but produces duplicate-email failures for users who already registered.
- **Provider SDK in the browser**: removes the BFF exchange, but puts tokens in JavaScript and bypasses the existing encrypted cookie boundary.
- **Implicit flow with a long-lived code**: simpler callback handling, but a replayable credential in browser history and referrers. The short-lived single-use code limits that exposure.

## Verification

`.\mvnw.cmd -fae verify` passes for all eight modules with 64 tests and no failures or errors. `AuthApiIntegrationTest` covers one-time code consumption and rejection plus the uniform `404` response for unmapped auth routes; `AuthHeadersGatewayFilterTest` covers the public OAuth browser paths. Frontend `npm run build` passes and generates `/login`, `/register`, `/auth/callback` and the two BFF OAuth routes. Real provider redirects require registered credentials and were not exercised.
