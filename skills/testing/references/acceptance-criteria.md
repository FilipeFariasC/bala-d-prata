# Acceptance Criteria to Tests

## Workflow

1. Read the AC/spec/user story. Identify actor, precondition, trigger, action, and observable outcome.
2. Normalize ambiguous language into testable statements; record assumptions/questions.
3. Map each AC to one or more test cases. Assign IDs: `AC-1 -> TC-1.1, TC-1.2`.
4. Select test level per case (see `test-levels.md`).
5. Implement, run locally, and record evidence.

## Traceability matrix

| AC | Behavior | Level | Test | Status | Notes |
|---|---|---|---|---|---|
| AC-1 | User can submit valid form | E2E | `checkout.spec.ts::submits valid order` | pass | |
| AC-2 | Invalid email rejected | integration | `signup.test.ts::rejects invalid email` | pass | |

Every relevant AC must be covered or explicitly marked as gap with reason and risk.

## Case design

- **Happy path:** expected success.
- **Negative:** invalid input, unauthorized, missing data, dependency failure.
- **Boundary:** min/max, empty, null/absent, large payload, pagination edge.
- **State/permission:** roles, ownership, idempotency, concurrency where relevant.
- **Regression:** bug-specific case that fails before fix and passes after.

## Given/When/Then mapping

```text
AC: Given an authenticated user, when they submit a valid order,
    then the order is created and confirmation is shown.

TC: Arrange authenticated session + valid cart
    Act POST /orders or submit UI
    Assert 201/order record + confirmation visible
```

Keep assertions observable. Do not assert private state unless the contract requires it.

## Gaps

A gap is acceptable only when justified: not automatable locally, low risk, covered by manual check, or blocked. Record owner and follow-up. Never silently omit.