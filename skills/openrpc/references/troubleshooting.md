# Troubleshooting

Read-only diagnosis first. Record exact commands, document path, validator
errors, tool versions, protocol, and environment. Do not delete/recreate
contracts to make errors disappear.

## OpenRPC validation failures

- Run `validate-openrpc.py`.
- Fix required root/info/method fields.
- Check duplicate keys and duplicate method/error codes.
- Check parameter descriptor `name`/`schema`.
- Check required-before-optional parameter ordering.
- Check result/notification semantics.
- Resolve local `$ref` pointers.
- Remove or justify unsupported/unknown fields.
- If schema semantics need validation, use official OpenRPC meta-schema/tooling.

## Runtime mismatch

- Compare contract document with deployed/generated client/server.
- Verify method names and parameter structure.
- Check content types and codec support.
- Check auth, error codes, and deadlines.
- Verify version pinning and generated-code synchronization.

## Protocol mismatch

- Do not automatically map one wire format to another.
- Check semantic properties: idempotency, deadline, streaming, errors,
  capabilities, and cancellation.
- Use explicit adapter and compatibility tests.
- Stop if a semantic guarantee cannot be preserved.

## Generated code drift

- Re-run the project's deterministic codegen command.
- Compare diffs against committed artifacts.
- Check tool version/config.
- Do not hand-edit generated files.
- Update schema/source and regenerate.

## Deadline/cancellation/retry failures

- Check propagated deadline and budget.
- Confirm retries only on safe/idempotent methods.
- Confirm backoff/jitter/max attempts.
- Check resource cleanup and cancellation handling.
- Verify rate limits/in-flight bounds.

## Auth/security failures

- Confirm method-level authorization before expensive work.
- Distinguish authentication vs authorization vs resource visibility.
- Check capability/binding permissions.
- Inspect safe error payloads, not raw internal exceptions.
- Do not expose stack traces/SQL/secrets/PII.

## Observability gaps

- Confirm per-method metrics/traces/logs exist.
- Verify labels are low cardinality and do not include secrets/PII.
- Confirm trace/correlation propagation across adapters.
- Check generated-client/server version availability.

## Failure evidence checklist

- [ ] Symptom, scope, and start time recorded.
- [ ] Contract/tool/config changes identified.
- [ ] Validator output and read-only commands captured.
- [ ] Hypothesis verified one assumption at a time.
- [ ] Root cause fixed without weakening checks.
- [ ] Regression tests and rollback documented.
