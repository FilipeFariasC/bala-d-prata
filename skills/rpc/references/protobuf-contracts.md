# Protobuf Contracts

## Style

- `syntax = "proto3";`
- Package: `company.product.v1`.
- File name matches main message/service (`invoice_service.proto`).
- Use consistent naming: `PascalCase` messages/enums, `snake_case` fields, `UPPER_SNAKE` enum values.

## Fields

- Field numbers 1-15 are 1-byte tags: use for frequent fields.
- Never reuse numbers or names; add `reserved 3, 7; reserved "old_name";`.
- Use `optional` only when presence matters in proto3 semantics.
- Prefer messages over many primitive args.

## Types

- `google.protobuf.Timestamp` for instants, `Duration` for spans.
- `google.protobuf.FieldMask` for partial updates.
- `google.protobuf.Empty` only when truly empty and unlikely to evolve.
- Avoid `Any` unless extension is required; document allowed types.
- Enums: first value `FOO_UNSPECIFIED = 0`.

## Evolution

- Safe: add fields, add enum values (clients handle unknown), add methods.
- Breaking: reuse/remove field number, change type incompatibly, change meaning, rename JSON name without care, move fields into/out of oneof incompatibly.
- Keep backward and forward compatibility across rolling deploys.

## JSON/transcoding

- Know JSON mapping (field names, enums, 64-bit ints, timestamps).
- Set `json_name` only with reason.
- Do not rely on undocumented JSON quirks.
