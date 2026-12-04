# Apartment Building Management: dev commands
# Requires: docker (with compose plugin), make. Go/Node are only needed for running tests on the host.

COMPOSE ?= docker compose
ENV_FILE ?= .env

ifneq (,$(wildcard $(ENV_FILE)))
include $(ENV_FILE)
export
endif

.PHONY: help dev down logs test test-backend test-frontend migrate migrate-down migrate-new lint

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-15s %s\n", $$1, $$2}'

dev: ## Start db, api and web with hot reload
	$(COMPOSE) up --build

down: ## Stop all services
	$(COMPOSE) down

logs: ## Tail service logs
	$(COMPOSE) logs -f

test: test-backend test-frontend ## Run all tests

test-backend: ## Run Go tests
	cd backend && go test ./... -race -count=1

test-frontend: ## Run frontend unit tests
	cd frontend && npm run test -- --run

migrate: ## Apply all pending migrations
	$(COMPOSE) run --rm migrate -path /migrations -database "$(DATABASE_URL)" up

migrate-down: ## Roll back the last migration
	$(COMPOSE) run --rm migrate -path /migrations -database "$(DATABASE_URL)" down 1

migrate-new: ## Create a new migration: make migrate-new name=create_apartments
	@test -n "$(name)" || (echo "usage: make migrate-new name=<snake_case_name>" && exit 1)
	$(COMPOSE) run --rm migrate create -ext sql -dir /migrations -seq $(name)

lint: ## Static checks
	cd backend && go vet ./...
	cd frontend && npm run lint
