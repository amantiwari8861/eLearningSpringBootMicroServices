# Run the LMS with Docker Compose

Keep the backend and Next.js repositories side by side. The default frontend
build context is `../iamandroid_lms_frontend`. Set `LMS_FRONTEND_DIR` in
`.env.docker` if the checkout is elsewhere.

## Start the stack

From the backend repository, start Docker Desktop or a Docker Engine with
Compose v2. Create `.env.docker` once. This PowerShell 7 example writes
separate random values and preserves an existing file.

```powershell
if (-not (Test-Path .env.docker)) {
    $names = 'POSTGRES_PASSWORD', 'LMS_DB_PASSWORD', 'MONGO_PASSWORD', 'JWT_SECRET', 'LMS_SESSION_SECRET', 'GRAFANA_ADMIN_PASSWORD'
    $names | ForEach-Object {
        $value = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
        "$_=$value"
    } | Set-Content -LiteralPath .env.docker -Encoding utf8NoBOM
}
if (-not (Select-String -LiteralPath .env.docker -Pattern '^GRAFANA_ADMIN_PASSWORD=' -Quiet)) {
    $grafanaPassword = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
    Add-Content -LiteralPath .env.docker -Value "GRAFANA_ADMIN_PASSWORD=$grafanaPassword"
}
docker compose --env-file .env.docker up --build --detach --wait
```

On other shells, create `.env.docker` with `POSTGRES_PASSWORD`,
`LMS_DB_PASSWORD`, `MONGO_PASSWORD`, `JWT_SECRET`, `LMS_SESSION_SECRET`, and
`GRAFANA_ADMIN_PASSWORD`, each set to an independent random value. Keep that
file out of the repository. Use a hexadecimal MongoDB password so it can be
included in the MongoDB URI. The JWT secret is shared by auth-service and the
gateway. The Next.js session key is separate.
If you created the file earlier and left `GRAFANA_ADMIN_PASSWORD` blank,
fill it in before starting Compose.

| Entry point | Address |
| --- | --- |
| LMS UI and same-origin API | [http://localhost:5173](http://localhost:5173) |
| Spring API gateway for direct API calls | [http://localhost:8080/api/v1/courses](http://localhost:8080/api/v1/courses) |
| Grafana | [http://localhost:3001](http://localhost:3001) |
| Prometheus scrape targets | [http://localhost:9091/targets](http://localhost:9091/targets) |

Use `localhost` for the UI to match its configured request origin. If needed,
set `LMS_FRONTEND_PORT`, `LMS_GATEWAY_PORT`, `LMS_GRAFANA_PORT`, or
`LMS_PROMETHEUS_PORT` in `.env.docker` to choose different host ports.
The defaults let existing Grafana and Prometheus containers keep ports 3000
and 9090.

For social sign-in, open the UI on `localhost`. The frontend uses
`LMS_GATEWAY_URL=http://api-gateway:8080` for its own API requests. For browser
redirects, Compose gives the frontend and auth service the same public gateway
origin, which defaults to `http://localhost:${LMS_GATEWAY_PORT:-8080}`.
Set `LMS_PUBLIC_GATEWAY_URL` in `.env.docker` if the browser reaches the
gateway at another origin. Compose also forwards `LMS_APP_ORIGIN` to the
frontend and auth service and `LMS_CORS_ALLOWED_ORIGINS` to the gateway; set
them when the browser uses a different frontend origin or custom ports.
Register the public gateway origin followed by `/login/oauth2/code/github`,
`/login/oauth2/code/google`, or `/login/oauth2/code/facebook` as the matching
provider's callback URL.

Provider credentials are not required to start the stack. Set
`GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GITHUB_CLIENT_ID`,
`GITHUB_CLIENT_SECRET`, `FACEBOOK_CLIENT_ID`, and `FACEBOOK_CLIENT_SECRET` in
`.env.docker` to enable a provider. Compose forwards them to auth-service;
without them, the non-working `missing` placeholder leaves that provider flow
unusable. Keep real credentials out of the repository.

## What starts

Compose builds all seven Spring services from the current Maven reactor and the
Next.js application from the sibling checkout. The Docker build packages the
applications. Run the Maven tests separately as described in the
[development guide](development.md).

Compose runs all seven Spring services with the `prod` profile. For host-native
runs in IntelliJ or PowerShell, select `dev` in the
[development guide](development.md#configure-each-terminal).

PostgreSQL creates `auth_db`, `course_db`, and `order_db` on first startup.
The applications connect with an application login and initialize their
mapped tables and existing seed data. MongoDB backs the course-service
connection configuration. Eureka advertises itself as `eureka-server` on the
Compose network; standalone runs still use the `localhost` default. The
reference SQL design in `aidlc-docs/construction/lms-platform.sql` is
independent of this stack.

The frontend, gateway, Prometheus, and Grafana publish host ports on loopback.
Eureka, the remaining Spring services, and the databases communicate through
the Compose network. Database files persist in named volumes. This default is
a local development setup because the applications enable automatic schema
updates and load development seed data.

## Monitoring

Prometheus scrapes Actuator on port 9100 inside the Compose network every
15 seconds. The management listener exposes health and Prometheus metrics.
Prometheus retains up to 15 days of samples with a 2 GB retention threshold
for stored blocks. Grafana automatically provisions the Prometheus data source
and two dashboards in the **LMS** folder. Sign in as `admin` using
`GRAFANA_ADMIN_PASSWORD` for a fresh Grafana volume.

- [LMS Service Overview](http://localhost:3001/d/lms-service-overview) shows
  scrape health, request latency, errors, JVM health, and connection pools.
- [LMS Courses & Enrollments](http://localhost:3001/d/lms-learning-commerce)
  shows catalog traffic, courses and lessons created, enrollments, lesson
  progress writes, registrations, and sign-ins. Activity panels count HTTP
  responses from the owning services. Counts estimate activity in the selected
  time range, so make requests and allow time for at least two scrapes. The order
  service handles enrollments and progress. Sales and revenue require checkout
  or payment data.

Grafana loads dashboard files from the mounted directory. If a new dashboard
does not appear in a running stack, run
`docker compose --env-file .env.docker restart grafana`.
First startup can take a few minutes while Grafana initializes its database.

Compose uses `prom/prometheus:latest` and `grafana/grafana:latest` by default.
It reuses a local image when present and pulls a missing one. Set
`LMS_MONITORING_PULL_POLICY` in `.env.docker` to `always`, `never`, or `build`
to change that behavior; for repeatable deployments, also set
`LMS_PROMETHEUS_IMAGE` and `LMS_GRAFANA_IMAGE` to tags or digests that you
have pulled. The two monitoring services keep their data in named volumes.
Changing the bootstrap password in `.env.docker` does not reset an existing
Grafana admin account.

## Verify and stop

```powershell
docker compose --env-file .env.docker ps
docker compose --env-file .env.docker logs --tail 100 api-gateway course-service
Invoke-RestMethod http://localhost:5173/api/lms/courses
Invoke-RestMethod http://localhost:9091/-/ready
Invoke-RestMethod http://localhost:3001/api/health
docker compose --env-file .env.docker down
```

`down` retains the named volumes. Keep your `.env.docker` with the matching
volume credentials. Changing passwords in the file does not reset credentials
inside an existing PostgreSQL or MongoDB volume.
