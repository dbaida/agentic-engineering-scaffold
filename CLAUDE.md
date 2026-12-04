# CLAUDE.md

Project: a web app for managing an apartment building (apartments, residents,
billing, maintenance requests, announcements).

Stack: Go 1.22+ (chi router) · PostgreSQL 16 · Vue 3 + Vite (TypeScript) · Docker Compose.
Architecture: Layered. See `ARCHITECTURE.md` and `docs/adr/`.

## Layout

```
backend/
  cmd/api/                    # main.go: wiring only (config → repos → services → handlers)
  internal/config/            # env parsing
  internal/domain/            # entities, value objects, domain errors, repository interfaces
  internal/service/           # use cases / business rules
  internal/repository/postgres/  # repository implementations (SQL)
  internal/transport/http/    # chi router, handlers, middleware, DTOs
  migrations/                 # NNNN_name.up.sql / NNNN_name.down.sql
frontend/
  src/{api,components,views,router,stores}
docs/adr/                     # Architecture Decision Records
```

## Dependency rules (enforced in review)

Dependencies only point **inward/downward**:

```
transport/http  →  service  →  domain  ←  repository/postgres
```

1. `domain` imports nothing from this project, and nothing from the stdlib beyond basics (`time`, `errors`, `context`). No SQL, HTTP, or JSON tags.
2. `service` imports only `domain`. It talks to storage through interfaces defined in `domain`.
3. `repository/*` implements `domain` interfaces. It never imports `service` or `transport`.
4. `transport/http` imports `service` and `domain`, never `repository`.
5. Only `cmd/api` may import every layer (composition root).
6. Frontend: `views` → `stores` → `api`. Components never call `fetch` directly; all HTTP goes through `src/api`.

## Conventions

- Go: `gofmt`/`goimports`; errors wrapped with `fmt.Errorf("op: %w", err)`; `context.Context` is the first param on all I/O.
- Domain errors (`domain.ErrNotFound`, etc.) are mapped to HTTP status codes **only** in `transport/http`.
- Handlers use DTOs. Never serialize domain structs directly.
- Tests sit next to code (`*_test.go`); services are tested with fake repositories, repositories against a real Postgres.
- Migrations are append-only. Never edit a migration that has been merged.
- Config comes only from env vars (see `.env.example`). No secrets in code or git.
- Vue: Composition API + `<script setup lang="ts">`, Pinia for state.
- Commits: Conventional Commits (`feat:`, `fix:`, `chore:`, ...).

## Commands

```
make dev        # start full stack (db, api, web) via docker compose
make test       # backend + frontend tests
make migrate    # apply DB migrations (up)
make migrate-down  # roll back last migration
make lint       # go vet + frontend lint
make down       # stop the stack
```
