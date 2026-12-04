# Audit and Session Recording

## What to capture

- Auth events: login, MFA, failures, certificate issuance.
- Access: SSH sessions, Kubernetes API/exec, DB queries (supported), app requests.
- Admin: role changes, token creation, connector changes, config changes.
- Access requests: created, approved, denied, expired.

## Controls

- Forward audit events to SIEM/object storage; immutable retention for critical logs.
- Encrypt at rest/in transit; restrict who can read/delete recordings.
- Alert on anomalous patterns: failed logins, unusual geo/time, role escalation, break-glass use.
- Session recording modes per sensitivity; redact secrets where supported.

## Operations

- Test log delivery and alerting.
- Define retention and legal/privacy requirements.
- Review access logs periodically; include in incident response.
