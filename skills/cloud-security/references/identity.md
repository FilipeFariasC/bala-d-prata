# Cloud Identity

## Principles

- Least privilege, deny by default, short-lived credentials.
- Humans: SSO + MFA; no shared accounts.
- Workloads: roles/service accounts/workload identity; no static keys.
- CI: OIDC federation with environment/branch-bound trust.

## Controls

- Separate admin/read/deploy roles.
- Permission boundaries/SCPs/organization policies where available.
- Access reviews; remove unused identities/keys.
- Break-glass accounts: MFA, tightly controlled, audited, no daily use.
- Log and alert on identity changes, key creation, privilege escalation.
