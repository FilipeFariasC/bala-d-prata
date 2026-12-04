# Schema and Data Evolution

## Principle

Design for forward/backward compatibility where producers and consumers evolve independently. Default to additive, tolerant-reader approaches.

## Safe additive changes

- Add new optional field (nullable/optional with default).
- Add new table/column not required by old code paths.
- Add new enum/union case only if consumers ignore unknown values.
- Add new event type/version alongside old.

## Breaking changes

- Remove/rename field.
- Change field type or semantics.
- Make optional required.
- Change default behavior incompatibly.
- Tighten validation (reject previously accepted input).
- Reinterpret existing data without migration.

## Data migrations (expand/contract)

1. **Expand:** add new column/field/table; write to both old and new if needed.
2. **Migrate:** backfill; verify data; run dual-read logic.
3. **Contract:** remove old column/field/code path after safe window and verification.

Avoid long-lived dual writes; document and timebox.

## Events and message schemas

- Version schema explicitly (field, header, or schema registry).
- Use compatible evolution rules (e.g., Avro/Protobuf/JSON Schema compatibility modes).
- Consumers should tolerate unknown fields.
- Producers should not remove fields before consumers migrated.

## Testing

- Test old payloads against new consumer.
- Test new payloads against old consumer (when overlap expected).
- Contract/schema tests in CI.
- Validate migration idempotency and rollback behavior where applicable.

## Checklist

- [ ] Change classified as compatible/breaking.
- [ ] Expand/contract plan defined for breaking data changes.
- [ ] Consumer tolerance verified (unknown fields, defaults).
- [ ] Migration/backfill and rollback documented.
- [ ] Tests cover compatibility cases.