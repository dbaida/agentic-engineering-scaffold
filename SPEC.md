# SPEC: Apartment Building Management

## Goals
1. Admins can manage apartments and residents (who lives where, contacts, ownership/tenancy).
2. Residents can see their monthly charges and payment status, and submit and track maintenance requests.
3. Management can publish announcements to all residents.

## Non-goals
1. Online payment processing (we only record payments, with no payment gateway in v1).
2. Multi-building / multi-tenant SaaS (a single building per deployment).
3. Native mobile apps (a responsive web app only).

## Technical decisions
1. Go backend with the `chi` router, layered architecture, PostgreSQL with plain SQL migrations (`golang-migrate`).
2. Vue 3 + Vite SPA (TypeScript, Pinia), talking to a JSON REST API under `/api/v1`.
3. Everything runs through Docker Compose, configured only through environment variables.

## Acceptance criteria
1. `make dev` starts db + api + web from a clean checkout; `GET /api/v1/health` returns `200`.
2. `make test` runs backend and frontend tests and exits non-zero on failure.
3. `make migrate` applies all migrations to an empty database idempotently, and every migration has a working `down`.
