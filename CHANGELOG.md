# Changelog

## Unreleased

### Added

- AI-DLC repository guidance, a current-source baseline, lifecycle state, and a template for tracking significant work.

### Changed

- Updated the developer entry point to reflect the current account, catalog, learning, and monitoring capabilities.
- Moved existing reference docs, decision records, diagrams, and animations into the AI-DLC structure and updated their links.
- Compose now forwards OAuth credentials, browser origins, and CORS overrides to the services that use them, advertises the Eureka hostname inside the Compose network, and pulls missing monitoring images by default.

### Fixed

- Removed checked-in OAuth client identifiers and secrets; all provider credentials now default to `missing` and are supplied only through the environment.
- Aligned the Docker build and runtime images with the Java 17 target declared by the Maven reactor.
- Unmapped MVC routes now return `404 RESOURCE_NOT_FOUND` through the uniform error contract instead of `500 INTERNAL_ERROR`.
