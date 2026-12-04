# Stable Tests

## Principles

- Test behavior users/systems observe, not implementation internals.
- One reason to fail: assertion should point to broken behavior.
- Deterministic setup and assertions.
- Independent execution: any order, parallel-safe.

## Locators (UI)

Prefer in order:
1. Role/name: `getByRole('button', {name: 'Save'})`
2. Label/placeholder/text visible to user
3. `data-testid` only when semantics are unavailable
4. Avoid CSS/XPath tied to layout or styling

## Assertions

- Web: web-first assertions (`toBeVisible`, `toHaveText`) that auto-wait.
- API: status, headers, body schema/fields, side effects, error envelope.
- DB: persisted state only when part of contract/AC.
- Avoid asserting exact timestamps/logs/internal counters unless required.

## Async

- Wait for condition, not time. No `sleep`, no fixed `wait(2000)`.
- Use framework auto-wait, polling assertions, or Awaitility-style utilities.
- Control clocks for time-dependent behavior.

## Determinism

- Fixed clock/time zone/locale where relevant.
- Seed randomness.
- Stub network/external dependencies.
- Disable or account for animations/transitions.
- Avoid depending on "today", machine timezone, or random IDs in assertions.