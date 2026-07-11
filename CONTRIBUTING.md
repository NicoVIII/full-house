# Contributing to Full House

Thank you for your interest in contributing!

Environment setup, repository layout, running the project, and the quality
gates are documented in [docs/dev/development.md](docs/dev/development.md) —
that guide is the single source of truth for developer workflow. Architecture
decisions live in [docs/decisions/](docs/decisions/README.md); check there
before proposing a change to a settled design.

## Submitting Changes

1. Fork the repository and create a branch from `main`.
2. Make your changes and ensure `just check` and `just test` pass (the
   lefthook pre-commit hook runs both automatically).
3. Open a pull request against `main` with a clear description of what you
   changed and why.

There are no strict commit message conventions beyond writing clear,
descriptive summaries.

## License

By contributing you agree that your contributions will be licensed under the
[MIT License](LICENSE).
