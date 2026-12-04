# ADR 0001: Initial setup: layered architecture, Go + Vue, Docker Compose

- **Status:** Accepted
- **Date:** 2026-12-04

## Context

We are building a web app for managing one apartment building: apartments,
residents, charges and payments, maintenance requests, announcements. The
domain is mostly CRUD with a moderate amount of business rules (billing,
request lifecycle). The team is small, and the app has to be easy to run
locally, test, and hand over to new contributors (human or AI agents).

## Decision

1. **Layered architecture** in the backend: `transport/http → service → domain ← repository`,
   with repository interfaces defined in `domain` (dependency inversion).
2. **Go** with the lightweight **chi** router (stdlib `net/http`-compatible), and
   **PostgreSQL** with plain SQL migrations managed by **golang-migrate**.
3. **Vue 3 + Vite** (TypeScript, Pinia) SPA consuming a REST/JSON API.
4. **Docker Compose** for local dev and as the single entry point (`make dev`).

## Rationale

- **Layered over hexagonal/clean/DDD:** the domain is not complex enough to
  justify ports and adapters for every boundary, or bounded contexts. Layers
  give clear places to put code and keep it testable, at low ceremony.
  Putting repository interfaces in `domain` keeps the important benefit of
  clean architecture (services testable without a DB) at almost no cost.
- **Layered over "flat" handlers-with-SQL:** billing and request workflows
  will grow. Keeping business rules out of handlers stops them from being
  duplicated, and you can unit test them.
- **chi over Gin/Echo/Fiber:** it is built on `net/http` types, so there is no
  framework lock-in. It is small, has idiomatic middleware, and is widely used.
- **Plain SQL + migrations over an ORM:** the queries are explicit, there is no
  reflection magic, and the schema history is easy to review.
- **Vue + Vite:** a simple mental model, fast dev server, and good TypeScript support.
- **Docker Compose:** one command reproduces the full environment, and dev
  matches CI.

## Consequences

- ➕ Clear dependency rule that is easy to check in review (and later with `depguard`).
- ➕ Services can be unit tested with in-memory fakes, and repositories tested against real Postgres.
- ➖ Some boilerplate: DTO ↔ domain mapping, interface definitions.
- ➖ Layers can become "anemic" pass-throughs for trivial CRUD. That is acceptable, but keep services thin rather than skipping them.
- If the domain grows significantly (e.g. multi-building SaaS), revisit with a new ADR (modular monolith / hexagonal).

## Alternatives considered

- Hexagonal / Clean Architecture: more indirection than v1 needs.
- Microservices: operational overhead with no scaling need.
- Server-rendered Go templates + htmx: simpler, but a weaker fit for an interactive resident portal.
