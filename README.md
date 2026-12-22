# Full House

[![Last commit](https://img.shields.io/github/last-commit/NicoVIII/full-house?style=flat-square)](https://github.com/NicoVIII/full-house/commits/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)

> **Paused since December 2026.** No further development is planned for now. See [why, and when it would be worth resuming](docs/vision.md#current-status).

Full House is intended to become an application for managing household groceries: track what you have at home, monitor best-before dates, and make restocking easy. See [docs/vision.md](docs/vision.md) for goals, direction, and current status.

## Contributing

Contributions are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for the ground rules and [docs/dev/development.md](docs/dev/development.md) for environment setup, running the project, and the quality gates.

## Deployment

Docker images are published to the GitHub Container Registry on every push to `main` and on version tags (`v*`).

### Quick start

Copy this example `docker-compose.yml` and adjust to your needs:

```yaml
services:
  app:
    image: ghcr.io/nicoviii/full-house:main
    ports:
      - "8000:80"
    volumes:
      - db_data:/data
    environment:
      DATABASE_PATH: /data/full_house.db
      SECRET_KEY_BASE: "replace-with-a-long-random-secret"
    restart: unless-stopped

volumes:
  db_data:
```

Then start it:

```sh
docker compose -f docker-compose.yml up -d
```

The application is then available at `http://localhost:8000`.

### Environment variables

| Variable          | Default                      | Description                                                  |
| ----------------- | ---------------------------- | ------------------------------------------------------------ |
| `DATABASE_PATH`   | `./db/data/full_house.db`    | Path to the SQLite database file                             |
| `PORT`            | `8000` (dev) / `80` (Docker) | Port the HTTP server listens on                              |
| `SECRET_KEY_BASE` | _(dev fallback)_             | Secret used for request signing — **set this in production** |
| `STATIC_DIR`      | `./static`                   | Directory from which the frontend assets are served          |

### Image tags

| Tag                           | When published                    |
| ----------------------------- | --------------------------------- |
| `main`                        | Every push to the `main` branch   |
| `1.2.3`, `1.2`, `1`, `latest` | When a `v1.2.3` git tag is pushed |
