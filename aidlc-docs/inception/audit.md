# AI-DLC current-source baseline

**Date** 2026-11-29  
**Scope** Backend working tree, including untracked source and local deployment configuration. The sibling frontend was considered at the integration boundary.

## Observations

| Area | What the working tree shows |
| --- | --- |
| Build | Java release 17, Spring Boot 4.2.0, Spring Cloud 2026.0.0, Maven Wrapper 3.10.1 and seven applications. [Reactor](../../pom.xml) · [Wrapper settings](../../.mvn/wrapper/maven-wrapper.properties) |
| HTTP | Auth controllers cover registration, JWT login, current-user lookup and one-time OAuth code exchange. Course controllers cover catalog and curriculum authoring. Order controllers cover enrollments and progress. Eureka and the gateway support discovery and routing. [HTTP surface](../construction/architecture.md) · [OAuth flow](../decisions/0005-social-oauth-sign-in.md) |
| Persistence | Auth, course, and order use PostgreSQL with Hibernate schema updates and startup SQL. Course also configures MongoDB with a local fallback. The standalone SQL design has its own provisioning process. [Database inventory](../construction/database.md) |
| Delivery | Root Compose defines the Java services, PostgreSQL, MongoDB, sibling frontend, Prometheus and Grafana. The inventory did not identify a checked-in CI/CD pipeline or production deployment manifest. [Compose](../../compose.yaml) · [Local deployment](../operations/docker.md) |
| Tests | Module tests cover context startup, with additional gateway, auth, course, and order tests. Source presence establishes coverage intent. Runtime behavior needs results from the corresponding test or smoke run. [Test instructions](../operations/development.md#build-and-test) |
| Documentation | Existing architecture, API, database, development, and Docker references remain canonical. The historical audit contains earlier snapshots and is dated. [README](../../README.md) · [Historical audit](historical-audit.md) |

## Approval decisions

| Priority | Status | Decision |
| --- | --- | --- |
| P1 | Planned | Define public catalog fields, lesson entitlement policy, and instructor ownership rules before offering restricted courses. |
| P1 | Completed | Removed the source OAuth client-secret fallbacks; all provider credentials now default to `missing` and are supplied through the environment or Compose. Compose forwards all six provider variables. |
| P1 | Completed | Aligned the backend Docker build and runtime images with the Java 17 reactor target, set the Compose Eureka hostname to `eureka-server`, and made monitoring images pull when missing. |
| P1 | Completed | Added uniform `404 RESOURCE_NOT_FOUND` handling for unmapped MVC routes in all five servlet services, with regression tests in the affected modules. |
| P1 | Blocked | Enable real Google, GitHub and Facebook consent and session creation after credential owners provide client values and register callbacks. Rotating any previously exposed credentials remains Blocked until the credential owner acts. |
| P2 | Planned | Define how downstream services verify caller identity and how Eureka accepts only authorized registrations. |
| P2 | Planned | Choose migration ownership, separate database roles, and a production account provisioning process before deploying with real data. |
| P2 | Planned | Define the production ingress, image version policy, backups, rollback and release checks. |

## Baseline validation

This onboarding pass checked the working tree, source inventory, POMs, HTTP entry points, test inventory, Compose configuration, and existing documentation. It did not run Maven or start services. No measured runtime result is claimed for this pass. Use the historical evidence and the OAuth ADR as dated results and rerun applicable checks before a release.

### Remediation validation on 2026-11-30

The deployment and error-contract fixes were validated separately. The Compose
configuration passed with `--env-file .env.docker`; the Maven reactor passed all
eight modules with 64 tests and no failures, errors, or skips; and the frontend
production build passed. A rebuilt Compose stack reported 12/12 healthy
services, 7/7 internal Actuator health checks UP, six Eureka registrations, 8/8
Prometheus targets up, and Grafana's provisioned data source and two dashboards.
HTTP smoke checks covered catalog reads, uniform `404 RESOURCE_NOT_FOUND` for an
unmapped route, registration/login/current-user behavior, protected 401s,
OAuth redirects, and the frontend pages and BFF. Live provider consent,
production deployment, and credential rotation were not exercised; see the
[AI-DLC state](../aidlc-state.md#verification-remediation-on-2026-11-30).
