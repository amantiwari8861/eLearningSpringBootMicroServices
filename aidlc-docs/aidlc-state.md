# AI-DLC state

**Baseline date** 2026-11-29  
**Project** Existing LMS backend with a sibling Next.js frontend  
**Lifecycle position** Verification fixes implemented; remaining work is recorded in the audit roadmap  
**Active implementation unit** None; the 2026-11-30 verification fixes are recorded below

## Documentation by phase

| Phase | References |
| --- | --- |
| Inception | [Current-source audit](inception/audit.md) · [Historical audit and roadmap](inception/historical-audit.md) · [LMS use cases](inception/diagrams/lms-use-case.svg) |
| Construction | [Runtime architecture and APIs](construction/architecture.md) · [Database inventory](construction/database.md) · [Visual guides](construction/visual-guides.md) |
| Operations | [Development and testing](operations/development.md) · [Docker and monitoring](operations/docker.md) · [Operations runbook](operations/runbook.md) |
| Decisions | [ADR directory](decisions/) |
| Units of work | [Unit template](units/template.md) |

## Lifecycle handoff

| Stage | Status | Evidence or next decision |
| --- | --- | --- |
| Repository onboarding | Completed | Established the workflow and recorded the current-source baseline. |
| Verification remediation | Completed | Fixed the 2026-11-30 deployment and error-contract findings; evidence is recorded below. |
| Inception for the next feature | Planned | Record the feature, acceptance criteria, scope, and approval when a feature is selected. |
| Construction for the next feature | Planned | Implement an approved unit and attach relevant validation evidence. |
| Production release readiness | Blocked | The local stack uses development seed data and schema updates. The repository has no verified production deployment or rollback procedure. See the [readiness decisions](inception/audit.md#approval-decisions). |

Update this page when a unit begins, changes phase, is blocked, or closes. Keep feature details in the unit and architecture decisions in the ADR directory.

## Verification remediation on 2026-11-30

The deployment and error-contract findings from the local verification pass are
fixed and rechecked.

- `docker compose --env-file .env.docker config --quiet` passed.
- `.\mvnw.cmd -fae verify` passed for all eight modules: 64 tests, no failures,
  errors, or skips. The frontend `npm run build` passed, including the `/login`,
  `/register`, `/auth/callback`, and BFF OAuth routes.
- `docker compose --env-file .env.docker up --build --detach --wait` rebuilt all
  images with Java 17 and reported 12/12 services healthy. Internal Actuator
  health was UP for 7/7 Spring services, Eureka listed six registered clients,
  Prometheus reported 8/8 targets up, and Grafana had one provisioned data
  source and two dashboards.
- API smoke checks passed without printing tokens or credentials: catalog reads
  returned 200; an unmapped course route returned `404 RESOURCE_NOT_FOUND` with
  the requested path; unauthenticated `auth/me` returned 401; a disposable
  registration returned 201 with `ROLE_TRAINEE`; login and authenticated
  `auth/me` returned 200; Google, GitHub, and Facebook initiation returned 302
  to their respective provider hosts.
- Frontend pages `/`, `/login`, and `/register` returned 200, the BFF catalog
  returned 200, and a bogus OAuth exchange returned 400.

Successful provider consent and session creation remain unverified because no
real client credentials or registered callback URLs were available. The
one-time OAuth code store is still in memory, so multiple auth-service replicas
would need a shared store or sticky routing. Production migrations, ingress,
backups, rollback, and credential rotation remain [blocked decisions](inception/audit.md#approval-decisions).
The [frontend audit](inception/frontend-audit.md) records the broader working-tree
review and proposed fixes awaiting approval. See the [Compose setup](operations/docker.md).

## Stale frontend session on 2026-11-30

The frontend rechecks a signed-in session when the tab regains focus or an LMS
API returns 401. When the server confirms the session ended, the header clears
the account controls and asks the user to sign in again. The course page shows
the service message and a retry for a service outage.

TypeScript passed with `--noEmit --incremental false`. Compose built the
frontend and reported it healthy after recreation with `.env.docker`.
Browser checks used temporary loopback fixtures for 401 and 503 responses.
The 401 case cleared the account controls and opened sign-in from the course.
The 503 case showed a retry while keeping the session signed in.

## Spring profiles on 2026-11-30

All seven Spring services default to `dev` for host-native runs, and Compose
explicitly selects `prod` with its existing container configuration. The Maven
reactor packaged both profile files. After the default was changed to `dev`,
`mvnw.cmd -pl eureka-server -am test` passed and reported the `dev` fallback.
Compose configuration confirmed `prod` for each service. Earlier verification
with explicit `dev` passed all 31 tests for Eureka, gateway, AI and notification.
Database-backed suites and a live Compose rollout remain unverified.
See the [IntelliJ startup steps](operations/development.md#configure-each-terminal).
