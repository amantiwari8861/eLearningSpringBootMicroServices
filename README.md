# eLearning Microservices Project

A Spring Boot and Spring Cloud backend for an LMS and course storefront. The seven applications provide discovery, gateway routing, account access, a course catalog and authoring, enrollment, and lesson progress. Docker Compose can run the backend with the sibling Next.js frontend and the provisioned Prometheus and Grafana stack. The repository also contains a separate PostgreSQL design for planned workflows.

## Start locally

For a single command to run the backend, databases, and Next.js frontend,
follow the [Docker Compose setup](aidlc-docs/operations/docker.md).

Spring defaults to `dev` for IntelliJ and PowerShell runs. Docker Compose explicitly selects `prod`. To run without Docker, start PostgreSQL and MongoDB on your machine, then run these commands from the repository root in **separate terminals**.

```powershell
# Terminal 1
.\mvnw.cmd -pl eureka-server spring-boot:run
```

```powershell
# Terminal 2
.\mvnw.cmd -pl api-gateway spring-boot:run
```

Open the [local registry dashboard](http://localhost:8761/) and allow time for registration. The gateway listens on port 8080. Before starting auth, course, or order, configure disposable local databases. Keep the course MongoDB connection local during development and tests. The [development guide](aidlc-docs/operations/development.md) covers configuration, per-module startup, Unix commands, troubleshooting and tests.

## Repository map

| Path | Purpose |
| --- | --- |
| `pom.xml`, `.mvn/wrapper/`, `mvnw`, `mvnw.cmd` | Project versions, module list and repeatable Maven invocation |
| `eureka-server/`, `api-gateway/` | Service registration and HTTP routing |
| `auth-service/`, `course-service/`, `order-service/` | Account, catalog and learning APIs with PostgreSQL persistence |
| `ai-service/`, `notification-service/` | MVC application entry points and discovery clients |
| `<module>/src/main/`, `<module>/src/test/` | Application code, module configuration, and context, gateway or API tests |
| `compose.yaml`, `Dockerfile`, `docker/` | Local stack, Java image build, databases and monitoring |
| `aidlc-docs/` | AI-DLC state, audits, design, operations, decisions, diagrams and animations |
| `CHANGELOG.md` | Unreleased changes |

## Developer references

| For this task | Read |
| --- | --- |
| Working agreements, permissions and verification commands | [AGENTS.md](AGENTS.md) |
| AI-DLC lifecycle state, unit workflow and readiness | [AI-DLC state](aidlc-docs/aidlc-state.md) |
| Framework versions, dependency inventory, environment variables, running and testing | [Development guide](aidlc-docs/operations/development.md) |
| Module ports, architecture diagram, route matching and framework endpoints | [Architecture and HTTP surface](aidlc-docs/construction/architecture.md) |
| Interactive walkthroughs and static diagrams | [Visual guides](aidlc-docs/construction/visual-guides.md) · [Architecture animation](aidlc-docs/construction/animations/architecture-animation.html) · [Application flow animation](aidlc-docs/construction/animations/lms-app-flow.html) |
| Current review, approval decisions, and earlier test evidence | [Current audit](aidlc-docs/inception/audit.md) · [Historical audit and roadmap](aidlc-docs/inception/historical-audit.md) |
| Current persistence and proposed schema, relationships and constraints | [Database inventory](aidlc-docs/construction/database.md) · [Relational diagram](aidlc-docs/construction/diagrams/lms-course-platform-erd-77a21795.svg) · [Attribute guide](aidlc-docs/construction/attribute-guide.md) |
| Decisions and proposals | [Service data ownership](aidlc-docs/decisions/0001-service-data-ownership.md) · [Gateway routing](aidlc-docs/decisions/0002-explicit-gateway-routes.md) |
