# Working in the LMS repository

Start with [README.md](README.md), the [AI-DLC state](aidlc-docs/aidlc-state.md), and the [current audit](aidlc-docs/inception/audit.md). This existing LMS supports account access, course discovery and authoring, enrollment, and lesson progress. The [standalone PostgreSQL design](aidlc-docs/construction/database.md#standalone-postgresql-design) describes additional commerce and learning workflows.

## Stack and boundaries

- The Maven reactor targets Java 17 and uses Spring Boot 4.2.0, Spring Cloud 2026.0.0, and Maven Wrapper 3.10.1. The [root POM](pom.xml) manages versions and shared dependencies. Verify compatibility before proposing a version change. Keep the existing stack unless a change is approved.
- `eureka-server` provides registration and discovery. `api-gateway` routes HTTP and verifies bearer tokens. `auth-service`, `course-service`, and `order-service` own their PostgreSQL data and expose account, catalog, and learning APIs. The course service also configures a MongoDB client. `ai-service` and `notification-service` are discovery clients with limited application behavior.
- Each Java module owns its `src/main` and `src/test`. The Next.js application lives in the sibling `iamandroid_lms_frontend` checkout. The root [Compose file](compose.yaml) and `docker/` contain local deployment and monitoring configuration.
- Follow existing Java package and class names. Keep HTTP validation and DTOs at the controller boundary, business rules and authorization in services or security policy, and data access in repositories. Reuse the uniform API error contract. Preserve API compatibility unless the approved scope changes it.

## Scope and permission

- For a question, design, or review, inspect the working tree and present the result. Get the user's permission before applying proposed changes. A request to create or update named files authorizes those edits.
- During a repository audit, preserve application behavior. Record proposed business features, configuration changes, dependency upgrades and infrastructure work in the roadmap for the user's decision.
- Check `git status --short --branch --untracked-files=all` first. Read the working POMs and untracked modules. The index can describe a different project from the one on disk. Preserve existing staged work, untracked designs, and unrelated user files.
- Obtain explicit approval before implementing a significant feature, architecture decision, new project, or critical security policy change. Present the requirements, proposed scope, assumptions, risks, acceptance criteria, and execution plan. Silence is not approval.

## AI-DLC workflow

- **Inception.** For significant work, identify the users, business rules, constraints, measurable acceptance criteria, and dependencies. Record the proposed scope and approval state before implementation.
- **Construction.** Use a unit of work with a stable ID, scope, acceptance criteria, plan, tasks, and validation evidence. Implement the smallest coherent increment. For consequential changes, record the decision and alternatives in `aidlc-docs/decisions/`.
- **Operations.** For changes that affect deployment, describe the rollout, health checks, observability, and rollback procedure. Follow the [operations guide](aidlc-docs/operations/runbook.md). Record the outcome and any remaining work in the [AI-DLC state](aidlc-docs/aidlc-state.md).
- Keep routine changes lightweight. Use the [unit template](aidlc-docs/units/template.md) when implementation or approval needs a durable record. Keep API, database, deployment, and decision details in the canonical documents linked from the state page.

## Find the source of a claim

- Read the [reactor POM](pom.xml), the affected module's POM, its `src/main/java` sources, its `src/main/resources/application.properties` and its tests. All seven applications inherit the reactor POM, including its Actuator and Micrometer Prometheus dependencies.
- Check both ends of an API change. The gateway defines explicit path predicates, and the receiving service must supply the handler. A route prefix alone establishes neither a business endpoint nor its response schema.
- Keep service code, packaged framework capabilities, and the [standalone database design](aidlc-docs/construction/database.md) distinct. Verify a dependency and a working endpoint before documenting a security or monitoring capability.
- The SQL in `aidlc-docs/construction/lms-platform.sql` provisions seven databases and cluster roles. Run it only for a requested provisioning task on the intended target. It is independent of normal Maven builds and application startup.

## Change and verify

- Use the root Maven wrapper. From PowerShell, `.\mvnw.cmd -pl api-gateway -am test` runs the gateway tests and reactor prerequisites. For a repository-wide change run `.\mvnw.cmd -fae verify`. On Unix use `sh ./mvnw`. Start a single service with `.\mvnw.cmd -f api-gateway/pom.xml spring-boot:run`.
- Configure local dependencies before starting applications or running the full suite. Auth, course and order use PostgreSQL with Hibernate schema updates and SQL initialization enabled. Point the datasource settings at disposable databases for tests. Keep `MONGODB_URI` local for course-service and verify any process-level override. See [local setup](aidlc-docs/operations/development.md).
- Keep credentials, provider URIs with user information, generated security passwords, and unrelated personal records out of documentation, commits, command output and examples.
- Validate external inputs and enforce authorization on protected resources in the backend. Use least-privilege access and redact tokens, cookies, OAuth codes, and secrets from logs and test evidence.
- Test through the entry point affected by the change. A passing `contextLoads` test demonstrates context initialization. Route changes also need an HTTP check with a registered upstream. Data changes need a test of the relevant constraint or migration.
- Report the command, environment overrides, actual result and any unverified dependency. For a failed reactor, distinguish failed modules from skipped or unexecuted modules.
- **Definition of done.** Meet the acceptance criteria, run the checks relevant to the change, review the diff for unintended changes, and update the canonical docs and AI-DLC state where applicable. Record checks you could not run. Never weaken tests to make a build pass.

## Keep the docs useful

- Update [architecture and API behavior](aidlc-docs/construction/architecture.md) when routes or controllers change, [development](aidlc-docs/operations/development.md) when setup changes, and [database inventory](aidlc-docs/construction/database.md) when application persistence changes.
- Keep observed facts and proposed work visibly separate. Date new audit baselines. Put consequential design choices in `aidlc-docs/decisions/`, with their status, evidence and trade-offs. Record historical rationale only when a source establishes it.
- For a fresh initialization audit, inventory tracked and untracked source, existing docs, module versions, configuration, tests, infrastructure and delivery tooling before writing. Summarize verified features, risks, build results, changed files and decisions requiring approval. Mark roadmap items Completed, In Progress, Planned or Blocked according to observed work.
