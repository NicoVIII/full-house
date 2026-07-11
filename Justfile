mod server
mod client-web

# pinned exactly: a floating patch can change snapshot computation and cause
# spurious drift; bump deliberately + re-snapshot (also pinned in Dockerfile)
skir_version := "1.2.19"

default:
  @just --list

[private]
skir *args:
  if command -v bunx >/dev/null 2>&1; then \
    bunx skir@{{skir_version}} {{args}}; \
  else \
    npx skir@{{skir_version}} {{args}}; \
  fi

[group('skir')]
skir-gen:
  just skir gen

[group('skir')]
skir-format:
  just skir format

[group('skir')]
skir-snapshot:
  just skir snapshot

[group('skir')]
[group('check')]
skir-check:
  just skir format --ci
  just skir snapshot --ci

[group('check')]
devcontainer-shellcheck:
  find .devcontainer container -type f -name '*.sh' -print0 | xargs -0r shellcheck

setup:
  python3 scripts/setup_dev_db.py
  just server::setup
  just client-web::install

dev:
  #!/usr/bin/env bash
  trap 'kill 0' EXIT
  just server::run &
  just client-web::dev &
  wait

[group('check')]
check: devcontainer-shellcheck skir-check server::check client-web::check

test: server::test client-web::test

fix-format:
  just skir-format
  just server::format
  just client-web::format

fix-all: fix-format
  just client-web::lint-fix
