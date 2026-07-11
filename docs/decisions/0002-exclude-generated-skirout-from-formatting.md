# 0002 — Exclude generated skirout code from formatting

- Status: accepted
- Date: 2026-07-11

## Context

Skir generates Gleam code into `server/src/driver/skirout/` that is not
`gleam format`-clean as emitted. Previously `skir.sh` reformatted the whole
server after every generation and `gleam format --check` covered generated
files, coupling formatting to generation: a fresh checkout that ran `skir gen`
without the wrapper failed the format check.

## Considered options

- Format after every gen — keeps the tree uniformly formatted, but requires a
  post-processing step welded to generation and makes format-check depend on
  how the code was generated; lost.
- Exclude `skirout/` from format and format-check — generated output is never
  post-processed and can never fail a format gate; still type-checked and
  linted like handwritten code; won.

## Decision

`just server::format` and `just server::format-check` skip `*/skirout/*`.
Generated code is never edited or reformatted by hand; changes go through
`skir-src/` and `just skir-gen`.

## Consequences

- Generation is a single deterministic step with no post-processing.
- Generated files may look unformatted when opened; that is expected and
  irrelevant since they are read-only artifacts (and gitignored).
- The format recipes use a `find`-based file list instead of plain
  `gleam format`, which must be kept in sync with the generator's output path
  (`skir.yml`).
