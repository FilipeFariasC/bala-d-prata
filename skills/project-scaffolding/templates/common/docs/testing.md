# Testing

## Test levels

Document the project's unit, integration, contract, and end-to-end strategy.
Mark levels that are not applicable.

## Local commands

Run verification through the project's mise tasks:

```sh
mise run lint
mise run test
mise run build
mise run ci
```

## Isolation

Tests must be deterministic, offline by default, and use synthetic fixtures.
Never use production data or live external services in the default suite.
