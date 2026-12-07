# OpenRPC 1.x

## Document shape

```json
{
  "openrpc": "1.4.0",
  "info": {
    "title": "Example Service",
    "version": "1.2.0",
    "description": "Service contract."
  },
  "methods": [],
  "components": {
    "schemas": {},
    "contentDescriptors": {},
    "errors": {},
    "tags": {}
  }
}
```

Root:

- `openrpc` required; OpenRPC 1.x semantic version.
- `info` required; `title` and `version` required.
- `methods` required; may be empty.
- `servers`, `externalDocs`, `components`, `$schema`, and `x-` extensions are optional.

Methods:

- `name` required and unique.
- `params` required, array.
- Parameter descriptor requires `name` and `schema`.
- Optional parameters follow required parameters.
- `result` optional. Absence means notification semantics.
- `errors` optional array.
- `paramStructure` optional: `by-name`, `by-position`, or `either`.

Content descriptors:

- `name` required.
- `schema` required; JSON Schema object or boolean.
- `required` and `deprecated` optional booleans.

Errors:

- `code` required integer.
- `message` required non-empty string.
- `data` optional unknown value.
- Reserved JSON-RPC error range is `[-32768, -32000]`.

## Local references

Use local JSON Pointer references such as:

```json
{ "$ref": "#/components/schemas/Invoice" }
```

The bundled validator resolves local pointers and flags unresolved ones.
External/HTTP references are accepted as reference syntax but not fetched.

## Duplicate keys

OpenRPC and JSON tooling may interpret duplicate object keys inconsistently.
The bundled validator rejects duplicate object keys rather than silently keeping
one.

## rpc.discover

If runtime discovery is used, expose a method named `rpc.discover` and document
its exposure/authorization. `rpc.` is reserved. Use `--require-discovery` only
when the contract is expected to support discovery.

## Validator limits

`scripts/validate-openrpc.py` performs offline structural checks, not:

- semantic JSON Schema constraint validation against all instances;
- remote/HTTP reference resolution;
- runtime endpoint testing;
- authentication/authorization proof;
- generated-code correctness.

Use OpenRPC tooling/meta-schema and contract tests for those.
