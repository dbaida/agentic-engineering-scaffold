# Architecture

## Pattern: Layered architecture

The backend is split into four layers. Each layer has one responsibility and
may depend only on the layers below it.

```
 ┌──────────────────────────────────────────┐
 │ transport/http   (chi handlers, DTOs,    │  ← talks HTTP/JSON
 │                   middleware, routing)   │
 └───────────────────┬──────────────────────┘
                     ▼
 ┌──────────────────────────────────────────┐
 │ service          (use cases, business    │  ← "what the app does"
 │                   rules, transactions)   │
 └───────────────────┬──────────────────────┘
                     ▼
 ┌──────────────────────────────────────────┐
 │ domain           (entities, value objs,  │  ← "what things are"
 │                   errors, repo interfaces│
 └───────────────────▲──────────────────────┘
                     │ implements
 ┌───────────────────┴──────────────────────┐
 │ repository/postgres (SQL, row mapping)   │  ← talks to the DB
 └──────────────────────────────────────────┘

 cmd/api: composition root; builds and wires all layers
```

| Layer | Responsibility | May import |
|---|---|---|
| `domain` | Entities (Apartment, Resident, Charge, Payment, MaintenanceRequest, Announcement), invariants, repository interfaces, domain errors | stdlib only |
| `service` | Use cases ("register resident", "close request", "generate monthly charges"); orchestrates repositories | `domain` |
| `repository/postgres` | Persists and loads domain objects | `domain`, DB driver |
| `transport/http` | Parse/validate requests, call services, map results and errors to HTTP | `service`, `domain` |
| `cmd/api` | Read config, open DB, construct and wire everything, start server | all |

## The dependency rule

**Source code dependencies point only toward `domain`.** No layer knows about
the layers above it.

- Repository *interfaces* live in `domain`; *implementations* live in
  `repository/postgres`. That is dependency inversion: `service` depends on
  an abstraction, so you can test it with an in-memory fake and swap the DB
  without touching business logic.
- `transport` never reaches into `repository`. All data access goes through a service.
- Errors flow upward as domain errors (`ErrNotFound`, `ErrConflict`,
  `ErrValidation`). Only `transport/http` turns them into status codes.

To check for violations, an import of `internal/repository` or
`internal/transport` anywhere outside `cmd/api` is a bug. A linter rule
(`depguard`) can enforce this later.

## Request flow

`HTTP request → middleware (auth, logging) → handler (DTO decode/validate) →
service (business rules) → repository (SQL) → domain object → service →
handler (DTO encode) → HTTP response`

## Frontend

Vue 3 SPA with a parallel layering: `views` (pages) → `stores` (Pinia, state
and orchestration) → `api` (typed HTTP client). Components are presentational.

## Runtime

Docker Compose runs three services: `db` (Postgres), `api` (Go), `web` (Vite
dev server, or static build behind nginx in production). A one-off `migrate`
service applies SQL migrations from `backend/migrations`.
