# 0001 — Pin skir to an exact version, defined once in the Justfile

- Status: accepted
- Date: 2026-07-11

## Context

The Skir CLI was invoked as floating `skir@1.2` from two independent places
(the Justfile and a `skir.sh` wrapper). A floating patch version can change
how the contract snapshot is computed, so an upstream patch release makes
`skir snapshot --ci` fail without any change in this repository (observed in
tcg-card-collector as spurious snapshot drift, issue #31 there). Two
definition sites also meant the version could drift between them.

## Considered options

- Float on the minor (`skir@1.2`) — picks up patches automatically, but CI
  can break overnight through no local change; lost.
- Exact pin in every consumer — no wrapper needed, but versions drift apart
  silently; lost.
- Exact pin in one Justfile variable, everything delegates to a single
  `[private] skir` recipe — one definition site for all local/CI use; won.

## Decision

`skir_version` in the root Justfile is the single definition of the Skir
version; all recipes go through the private `skir` recipe. The Dockerfile
cannot call just, so it carries its own `ARG SKIR_VERSION` with a comment
requiring it to stay in sync with the Justfile.

## Consequences

- Upstream patches no longer break checks; bumps are deliberate commits that
  re-run `just skir-snapshot`.
- The Dockerfile pin must be updated together with the Justfile — a manual
  sync obligation flagged by comments on both sides.
