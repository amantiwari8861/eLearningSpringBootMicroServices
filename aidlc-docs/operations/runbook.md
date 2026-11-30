# Operations handoff

## Local operation

Use the [Docker guide](docker.md) for installation, environment bootstrap, startup, smoke checks, Grafana and Prometheus addresses, and stopping the stack. Use [local troubleshooting](development.md#operations-and-troubleshooting) for module-level diagnosis. Check Compose health, Prometheus scrape targets, and the affected HTTP workflow after a rollout. Keep credentials, tokens, and personal data out of incident excerpts.

## Release and rollback evidence

For a deployment-changing unit, record the intended environment, configuration changes, known-good application image or revision, data changes, backup or restore point, smoke checks, and rollback trigger in the unit. Verify recovery against a disposable environment when the change affects persistent data.

For a local application-only rollback, revert to the previous approved code or image and verify the stack with its existing named volumes. Check schema compatibility first. Where a change modifies data or schema, follow the approved restore or corrective migration procedure for that unit. Avoid removing volumes during incident recovery.

The current Compose stack is documented for local development. A production deployment, backup policy, and recovery procedure need separate approval and validation. See the [current readiness decisions](../inception/audit.md#approval-decisions).
