# Development Guide

Everything needed to set up a working environment, run the service locally,
and pass the quality gates. This is the single source of truth for developer
workflow; README, CONTRIBUTING and AGENTS.md link here.

## Environment Setup

The repository ships a Dev Container; opening it in VS Code (or Codespaces)
gives a ready environment — dependencies install and skir code generates
automatically. For a manual setup you need
[Gleam](https://gleam.run/getting-started/installing/) + Erlang/OTP,
[Bun](https://bun.sh/), [just](https://just.systems/) and Python 3, then:

1. `just setup` — creates the dev database (migrations via dbmate, installed
   automatically), downloads server deps, installs client deps.
2. `just skir-gen` — generates the contract code for both sides (gitignored,
   required before anything compiles).
3. `lefthook install` — one-time; pre-commit then runs the check suite.

## Repository Layout

- `server/` — Gleam backend (Erlang target, Wisp/Mist HTTP, SQLite)
- `client-web/` — SolidJS/TypeScript web client (Vite, Bun)
- `skir-src/` — Skir contract source (code is generated for both sides)
- `container/` — container runtime assets
- `scripts/` — helper scripts backing just recipes
- `docs/` — vision, decision records (ADRs), this guide

For a visual overview, see the Mermaid treemaps in
[overview.md](overview.md).

## Task Runner

`just` with `::` module scoping. Run `just --list` for everything.

```sh
just dev              # run server + client together
just check            # all static checks (skir + server + client-web)
just test             # all tests
just skir-gen         # regenerate code from skir-src/
just fix-format       # apply formatters everywhere
```

## Quality Gates

`check` is static analysis only; tests are separate. Pre-commit and CI run
both.

- `just skir-check` — contract format + snapshot alignment
- `just server::check` — format ([skirout excluded](../decisions/0002-exclude-generated-skirout-from-formatting.md)), typecheck, architecture lint
- `just client-web::check` — format, typecheck, lint, dead-code check
- `just server::test` / `just client-web::test` — gleeunit / Vitest

## Database Schema Changes

dbmate migrations in `server/db/migrations/` are the source of truth;
`server/db/schema.sql` is generated output — never edit it by hand
([ADR 0003](../decisions/0003-dbmate-migrations-as-schema-source-of-truth.md)).

## Skir Version

Pinned exactly via `skir_version` in the root Justfile, mirrored by an ARG in
the Dockerfile — keep them in sync and re-run `just skir-snapshot` on bumps
([ADR 0001](../decisions/0001-exact-skir-pin-in-justfile.md)).

## Building the Container Image Locally

```sh
docker build -t full-house-local .
docker run -d -p 8080:80 -v fh-dev-data:/data full-house-local
```
