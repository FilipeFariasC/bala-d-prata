# Configuration and secrets

## Rules

- Keep real values out of Git: `.env` is ignored and only `.env.example` is
  committed.
- `.env.example` lists names and placeholders, never values.
- Never put secrets in `mise.toml [env]`, task commands, logs, or error messages.
- Load configuration once at startup (baseline: `src/config/env.ts`) and fail
  fast on invalid values.
- In production, inject secrets from the platform's secret manager or protected
  CI/CD variables; do not ship `.env` files.

## Variables

| Name | Required | Default | Purpose |
|---|---|---|---|
| `NODE_ENV` | no | `development` | Runtime mode (`development`, `test`, `production`). |
| `HOST` | no | `127.0.0.1` | Listen address. |
| `PORT` | no | `3000` | Listen port. |
| `LOG_LEVEL` | no | `info` | Structured log level. |
