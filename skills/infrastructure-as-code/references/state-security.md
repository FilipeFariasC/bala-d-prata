# State Security

## Rules

- Remote backend only for shared environments; no local state in Git.
- Encryption at rest and in transit; enable bucket/object versioning.
- Locking enabled (DynamoDB/S3 lock/object lock/backend-native as supported).
- Least privilege access: CI apply role separate from read-only plan role where possible.
- Separate state per environment/account; reduce blast radius.

## Sensitivity

State may contain secrets, private endpoints, cert material, and resource IDs.
Treat plan/state artifacts as sensitive:
- no public artifacts;
- mask/scrub logs;
- restrict artifact retention.

## OpenTofu state encryption

OpenTofu 1.7+ supports client-side state/plan encryption. Use KMS or key provider
configured outside committed plaintext; document key rotation and recovery.
Test decrypt/recovery path before rollout.

## Backup/recovery

- Versioning + backup for state backend.
- Test restore in isolated environment.
- Never hand-edit state without backup and peer review; prefer `import`/`moved`.
