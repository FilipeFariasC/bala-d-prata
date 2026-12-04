# Teleport Roles

## Design

- Role per job function: `dev-read`, `dev-ops`, `db-read`, `k8s-admin-breakglass`.
- Use labels to scope access by env/team/service: `env:prod`, `team:payments`.
- Deny by default; explicit allow rules.

## Controls

- Short TTLs: `max_session_ttl`, `client_idle_timeout`.
- Require MFA for sensitive roles/actions.
- Access requests for elevated roles; approver workflow; justification; expiry.
- Separate duties: requester cannot self-approve for production.
- Kubernetes groups mapped to least-privilege K8s RBAC.
- Database roles limited to required DB/service/users.

## Review

- Regular access reviews; remove stale roles/mappings.
- Audit role changes and access request decisions.
- Test break-glass role quarterly; keep tightly controlled.
