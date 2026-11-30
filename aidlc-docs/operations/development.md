# Local development

Run Maven commands from the repository root. The root POM coordinates seven independently launched Spring Boot applications. See the [architecture and routing reference](../construction/architecture.md) for request paths and the [audit](../inception/historical-audit.md) for the build and test results from initialization.

## Toolchain and dependency inventory

| Component | Repository evidence | Developer impact |
| --- | --- | --- |
| Java | `java.version` is `17` in the root and module POMs | Use a JDK and check which Java installation Maven actually uses. |
| Spring Boot | Parent `4.2.0`, Boot Maven plugin, application version `0.0.1-SNAPSHOT` | The Boot dependency management supplies versions for most starters, drivers and test libraries. |
| Spring Cloud | Imported `spring-cloud-dependencies` BOM `2026.0.0` | Controls the Cloud dependencies used by discovery and gateway. |
| Maven | Wrapper `3.3.4`, `only-script`, requests Apache Maven `3.10.1` | Root and module wrappers specify the same distribution. The first run needs the distribution and access to configured artifact repositories, or populated local caches. |
| Persistence and tests | PostgreSQL JDBC, Hibernate/JPA, Spring Data MongoDB and JUnit Jupiter via managed dependencies | The POMs specify client libraries. The repository does not pin PostgreSQL or MongoDB **server** versions. |

All seven modules inherit the root POM, including its Eureka client, Actuator, and Micrometer Prometheus registry dependencies. `api-gateway` also redeclares the Cloud BOM. The gateway uses reactive Spring Cloud Gateway and WebFlux. AI and notification add Web MVC. Auth adds Web MVC, JPA, PostgreSQL JDBC and Spring Security. Order adds Web MVC, JPA, PostgreSQL JDBC and validation. Course adds the order module's technology set plus MongoDB and Spring Data MongoDB starters. On JDK 23 and newer, the root POM uses explicit `annotationProcessorPaths` and `proc=full` for Lombok. [Root POM](../../pom.xml) · [Gateway POM](../../api-gateway/pom.xml) · [Eureka POM](../../eureka-server/pom.xml) · [Wrapper settings](../../.mvn/wrapper/maven-wrapper.properties)

The service JARs inspected in the audit contained Spring Framework 7.1.0, Cloud Gateway WebFlux / Netflix Eureka client / LoadBalancer 5.1.0, Spring Security 7.2.0 in auth, Hibernate 7.4.15.Final and PostgreSQL JDBC 42.7.14 in the three JPA modules, MongoDB sync driver 5.13.0 in course, and Logback 1.6.6. Eureka included Actuator 4.2.0 and Micrometer Core 1.18.0. Recheck effective versions after POM changes with `.\mvnw.cmd -pl <module> dependency:tree`.

## Prepare local data services

When launched directly on the host, auth, course and order expect PostgreSQL on `localhost:5432` with `auth_db`, `course_db` and `order_db` respectively. The AI properties also name `ai_db`, but the AI POM has no JDBC/JPA starter or PostgreSQL driver. Course additionally configures a MongoDB client. The [Docker Compose stack](docker.md) provisions both data services on its internal network.

For a fresh, disposable **local** PostgreSQL instance, connect to the `postgres` maintenance database as a local administrator using `psql -h localhost -p 5432 -U postgres -d postgres`. The following creates a development login and the three databases used by the JPA services. `\password` prompts for the password without putting it in the command. If you already have dedicated development databases, use their connection details instead. Keep the [reference bootstrap](../construction/lms-platform.sql) separate from this setup.

```sql
CREATE ROLE lms_local LOGIN;
\password lms_local
CREATE DATABASE auth_db OWNER lms_local;
CREATE DATABASE course_db OWNER lms_local;
CREATE DATABASE order_db OWNER lms_local;
```

For course, start a local MongoDB instance on port `27017`. For example, start `mongod --bind_ip 127.0.0.1 --port 27017 --dbpath <existing-local-data-directory>` with an empty directory reserved for development. The course properties now fall back to a local URI. Override `MONGODB_URI` when your MongoDB server uses authentication, a different address or a different database name.

## Configure each terminal

Spring Boot defaults to `dev` when no profile is active. Docker Compose
explicitly selects `prod` and supplies container addresses and credentials
from its configuration and `.env.docker`. The `dev` profile uses local
addresses for Eureka, PostgreSQL, MongoDB and direct service calls. Set
`POSTGRES_USER` and `POSTGRES_PASSWORD` to match your local database login.

If your IntelliJ terminal or run configuration already specifies an active
profile, remove that setting or set it to `dev`. Supply application secrets
in the terminal or run configuration environment. Run Next.js separately
with `npm.cmd run dev` and `LMS_GATEWAY_URL=http://localhost:8080`.

| Variable | Applies to | Effect |
| --- | --- | --- |
| `SERVER_PORT` | All seven modules | Explicit placeholder overriding that module's HTTP port. Set individually when changing ports. |
| `EUREKA_HOSTNAME` | Eureka server | Explicit placeholder. Defaults to `localhost` and contributes to the server's advertised registry URL. Compose sets it to `eureka-server` for the internal network. |
| `EUREKA_SERVER_URL` | Six clients, including gateway | Explicit placeholder. Defaults to `http://localhost:8761/eureka/`. Update clients when the registry address changes. |
| `LMS_CORS_ALLOWED_ORIGINS` | Gateway | Comma-separated browser origins allowed for `/api/v1/**`. Defaults to loopback ports `3000` and `5173`; keep explicit origins when credentials are used. Compose forwards it to the gateway and defaults to the configured frontend origin. |
| `JWT_SECRET` | Auth, gateway | Shared HS256 signing secret of at least 32 bytes. Required by both processes; generate a fresh local value and keep it out of the repository. |
| `LMS_APP_ORIGIN`, `OAUTH_REDIRECT_BASE_URL` | Auth | Browser origin for post-login redirects (default frontend `http://localhost:5173`) and the gateway origin used as the OAuth redirect base (default `http://localhost:8080`). Compose defaults them from `LMS_FRONTEND_PORT` and `LMS_PUBLIC_GATEWAY_URL`/`LMS_GATEWAY_PORT` and allows direct overrides. |
| `LMS_PUBLIC_GATEWAY_URL` | Next.js frontend | Gateway origin for browser sign-in. For standalone development it defaults to `LMS_GATEWAY_URL`, then `http://localhost:8080`. Compose sets it to the published gateway origin and passes the same value to auth as `OAUTH_REDIRECT_BASE_URL`. |
| `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GITHUB_CLIENT_ID`, `GITHUB_CLIENT_SECRET`, `FACEBOOK_CLIENT_ID`, `FACEBOOK_CLIENT_SECRET` | Auth | OAuth2 client credentials. All checked-in defaults are the non-working placeholder `missing`; Compose forwards these variables to auth-service. Supply real values through the environment and register the matching callback URL with each provider. |
| `LMS_GATEWAY_URL`, `LMS_SESSION_SECRET` | Frontend BFF | Gateway origin used by the OAuth redirect route (default `http://127.0.0.1:8080`) and a secret of at least 32 bytes for encrypting the httpOnly session cookie (required in production). |
| `MONGODB_URI` | Course | Explicit placeholder for `spring.mongodb.uri`. Use a local URI matching your MongoDB authentication settings; supply hosted provider URIs through the environment, not project files. |
| `POSTGRES_USER`, `POSTGRES_PASSWORD` | Auth, course, order, AI | Placeholders used by the datasource properties. The checked-in values are development fallbacks only; override them in the terminal for any shared environment. Standard Spring datasource overrides continue to work. |
| `SPRING_DATASOURCE_URL` | Auth, course, order | Standard Spring override for the JDBC URL. Scope to **one service** when overriding. Leaving it unset preserves distinct database names during a reactor test. |

Example for the disposable databases above, in PowerShell. Set these values in the terminal that will start a service or run tests. On systems with authenticated MongoDB, supply its URI through your local secret configuration.

```powershell
$env:POSTGRES_USER = 'lms_local'
$env:POSTGRES_PASSWORD = [System.Net.NetworkCredential]::new('', (Read-Host 'Local PostgreSQL password' -AsSecureString)).Password
$env:MONGODB_URI = 'mongodb://127.0.0.1:27017/course_db'
```

Set `JWT_SECRET` to the same locally generated random value in every terminal that starts auth-service or the gateway. Both applications refuse to start when it is missing or shorter than 32 bytes. Tests supply their own generated value, so no secret is needed to run Maven.

For social sign-in, register `http://localhost:8080/login/oauth2/code/{provider}` as the callback URL for each provider you enable, then set that provider's client id and secret through the environment. The frontend links to `/api/session/oauth/{provider}`, which redirects through the gateway; after the provider callback, `/auth/callback` exchanges the one-time code for the normal encrypted BFF session. Keep provider secrets out of files, documentation and commits.

Use the following commands in Bash.

```bash
export POSTGRES_USER=lms_local
read -rs -p 'Local PostgreSQL password: ' POSTGRES_PASSWORD
echo
export POSTGRES_PASSWORD
export MONGODB_URI='mongodb://127.0.0.1:27017/course_db'
```

## Build and test

When running tests with host-native databases, use the default `dev` profile.

| Task | Windows PowerShell | Unix shell |
| --- | --- | --- |
| Check Maven and its JDK | `.\mvnw.cmd -version` | `sh ./mvnw -version` |
| Run the reactor tests | `.\mvnw.cmd test` | `sh ./mvnw test` |
| Test one module and required reactor projects | `.\mvnw.cmd -pl course-service -am test` | `sh ./mvnw -pl course-service -am test` |
| Package and test the applications | `.\mvnw.cmd package` | `sh ./mvnw package` |

Every module has a JUnit Jupiter `@SpringBootTest` context check. Auth, gateway, course and order also have HTTP integration tests for registration/login, identity-header handling and CORS preflight, catalogue reads/writes, and enrolment/progress flows. Each servlet service also checks that an unmapped route returns `404 RESOURCE_NOT_FOUND`. Course tests assert that startup has made at least 50 published catalogue items, 168 modules and 504 lessons available, and that a seeded course exposes its lesson content and free preview. There are no test-specific datastore profiles in module sources, so set the local datasource and MongoDB overrides before running the full suite. Surefire writes per-module results to `<module>/target/surefire-reports/`. A package produced with `-DskipTests` does not validate startup.

Starting course-service runs `spring.sql.init` from `init.sql` after Hibernate schema update. It seeds the original dummy fixture, 50 catalogue items, 16 catalogue categories, 192 tags, 168 modules and 504 lessons; fixed UUIDs and conflict keys make restarts safe. `Lesson.content` is a `text` column, and the script converts legacy `oid` values on startup. `CatalogDataLoader` then fills any catalogue rows whose slug is missing from `catalog/learning-data.json`. Use a disposable `course_db` when trying new catalogue data because existing slugs are left unchanged.

## Postman collection

[`postman/LMS-Local.postman_collection.json`](../../postman/LMS-Local.postman_collection.json) and [`postman/LMS-Local.postman_environment.json`](../../postman/LMS-Local.postman_environment.json) exercise the implemented HTTP API through the gateway. Import both files, start the services listed below, and set `basicPassword` plus `newUserPassword` in the local environment; the checked-in values are empty so no credentials are stored in the repository. Run a Login request first: its test script stores the returned JWT in `accessToken`, and protected requests send that value as Bearer. Requests are grouped by service and entity. The create requests write returned IDs back into environment variables, so run category → course → module → lesson before the progress requests. The AI and notification folders contain descriptions only because those modules have no application handlers. See the [architecture reference](../construction/architecture.md) for authorization rules and the exact HTTP contract.

## Start and stop

Start Eureka first. Run each service in its own terminal, with the appropriate environment from above. Use `-pl` to select **one** application for the `spring-boot:run` goal. The root project itself has `pom` packaging.

| Step | Module | Default port |
| --- | --- | ---: |
| Start the registry | `eureka-server` | 8761 |
| Start the backends you need | `ai-service`, `auth-service`, `course-service`, `notification-service`, `order-service` | 8081, 8082, 8083, 8084, 8085 respectively |
| Start the gateway | `api-gateway` | 8080 |

```powershell
.\mvnw.cmd -pl eureka-server spring-boot:run
```

```sh
sh ./mvnw -pl eureka-server spring-boot:run
```

Repeat the command in a new terminal with the desired module name. After packaging, the equivalent standalone registry command is `java -jar eureka-server/target/eureka-server-0.0.1-SNAPSHOT.jar`. Open `http://localhost:8761/` to inspect registered instances. Allow time for client registration and gateway discovery refresh. Stop each foreground process with `Ctrl+C`.

## Operations and troubleshooting

| Symptom | What to check |
| --- | --- |
| Maven cannot resolve the wrapper, parent or BOM | Inspect the first failing artifact URL, local Maven cache, mirror/proxy settings and the JDK shown by `-version`. A download failure precedes compilation and tests. |
| A JPA context fails to start | Check that the correct database exists and the development login can connect. The current JPA configuration requests `ddl-auto=update`, so use isolated development databases. |
| Course logs MongoDB connection or DNS errors | Verify `MONGODB_URI` is set in this process, the host/port is reachable, and MongoDB credentials match the URI. MongoDB is not used by the JPA catalogue seed. |
| Browser preflight receives `403` or no CORS headers | Confirm the request uses an allowed `Origin` and is under `/api/v1/**`, and check `LMS_CORS_ALLOWED_ORIGINS`. Tests must use an absolute request URI because Spring 7.1 validates same-origin against the actual request URI. |
| Service registration fails or a gateway route has no healthy instance | Check `EUREKA_SERVER_URL`, server port and actual service name in Eureka. The [architecture reference](../construction/architecture.md) distinguishes gateway forwarding rules from implemented endpoints. |
| A process cannot bind its port | Check for another instance. Stop the intended local process or change its `SERVER_PORT` in that terminal. |
| An expected metric or health endpoint is missing | Local application properties expose `health,info,metrics`. Compose exposes `health,prometheus` on its internal management port 9100. Check the active environment and [Prometheus targets](docker.md#monitoring). |

Use the application console for startup exceptions, registry activity and shutdown messages. The JPA configurations enable SQL output, formatting and highlighting. Protect logs that contain application data or development credentials. No repository-defined file logging, centralized log shipping, or deployment runbook was found. Configuration sources include the [course properties](../../course-service/src/main/resources/application.properties), [gateway properties](../../api-gateway/src/main/resources/application.properties) and [registry properties](../../eureka-server/src/main/resources/application.properties).
