# Configuration and secrets

## Rules

- Keep real values out of Git: `.env` is ignored and only `.env.example` is
  committed.
- `.env.example` lists names and placeholders, never values.
- Vite exposes only `VITE_`-prefixed variables to the browser. Treat every
  `VITE_` value as public: never put secrets, tokens, or private endpoints there.
- In production, inject secrets from the platform's secret manager or protected
  CI/CD variables; do not ship `.env` files.

## Variables

| Name | Required | Default | Purpose |
|---|---|---|---|
| `VITE_APP_TITLE` | no | project title | Browser-visible application title. |
