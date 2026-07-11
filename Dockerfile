ARG ERLANG_VERSION=27.3.4.11
ARG GLEAM_VERSION=v1.16.0
# SKIR_VERSION is also pinned in the root Justfile (skir_version); keep them in sync
ARG SKIR_VERSION=1.2.19

FROM oven/bun:1-alpine AS skir-gen
ARG SKIR_VERSION
WORKDIR /app
COPY skir.yml ./
COPY skir-src/ ./skir-src/
RUN bunx skir@${SKIR_VERSION} gen

FROM oven/bun:1-alpine AS frontend-builder
WORKDIR /app
COPY client-web/package.json client-web/bun.lock ./
RUN bun install --frozen-lockfile
COPY client-web/ .
COPY --from=skir-gen /app/client-web/src/skirout/ ./src/skirout/
RUN bun run build

# Gleam stage
FROM ghcr.io/gleam-lang/gleam:${GLEAM_VERSION}-scratch AS gleam

FROM erlang:${ERLANG_VERSION}-alpine AS server-builder
RUN apk add --no-cache build-base
COPY --from=gleam /bin/gleam /bin/gleam
WORKDIR /app
COPY server/ .
RUN gleam deps download
COPY --from=skir-gen /app/server/src/driver/skirout/ ./src/driver/skirout/
RUN gleam export erlang-shipment

FROM alpine AS dbmate-downloader
ARG TARGETARCH
RUN wget -q -O /dbmate "https://github.com/amacneil/dbmate/releases/latest/download/dbmate-linux-${TARGETARCH}" \
  && chmod +x /dbmate

FROM erlang:${ERLANG_VERSION}-alpine
COPY --from=dbmate-downloader /dbmate /usr/local/bin/dbmate
COPY container/start.sh /app/start.sh
RUN \
  chmod +x /app/start.sh \
  && addgroup --system webapp \
  && adduser --system webapp -g webapp \
  && mkdir -p /data \
  && chown webapp:webapp /data
USER webapp
HEALTHCHECK CMD wget --spider --quiet 'http://127.0.0.1:80'
COPY --from=server-builder /app/build/erlang-shipment /app/
COPY --from=frontend-builder /app/dist /app/static
COPY server/db/migrations /app/db/migrations

ENV STATIC_DIR=/app/static
ENV DATABASE_PATH=/data/full_house.db
ENV PORT=80
VOLUME ["/data"]
EXPOSE 80
WORKDIR /app
ENTRYPOINT ["./start.sh"]
CMD ["run"]
