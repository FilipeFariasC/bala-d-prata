---
name: zero-trust-access
description: "Zero-trust access guidance with Teleport. Use when designing, reviewing, or operating Teleport access for SSH, Kubernetes, databases, applications, desktops, audit/session recording, roles, access requests, or machine identity."
---

# Zero Trust Access

Senior guidance for zero-trust access, with Teleport as the primary
implementation example. Apply `identity-auth-architect` for authentication,
authorization, and IAM concepts, `security` for control design, `devsecops`
for SDLC process, and `cloud-security`/`kubernetes` for target-environment
controls.

## Operating contract

1. **Identify access paths.** Humans, CI/CD, workloads, SSH nodes, Kubernetes,
   databases, internal apps, and privileged admin actions.
2. **Default to short-lived identity.** Certificates/tokens over long-lived SSH
   keys, API keys, or shared passwords. MFA and SSO where possible.
3. **Enforce least privilege.** Role-based access, access requests, session
   limits, label-based scoping, and separation of duties.
4. **Audit everything privileged.** Session recording, audit logs, command logs,
   Kubernetes audit, database query audit where supported.
5. **Harden agents and join.** Rootless/non-root where possible; secure join
   tokens, CA rotation, patching, and break-glass procedures.

## Teleport architecture

- **Control plane:** Auth Service, Proxy Service, and optional Teleport Cloud;
  protect with TLS, MFA, SSO, and restricted admin roles.
- **Agents:** SSH Service, Kubernetes Service, Database Service, Application
  Service, Desktop Service; register via secure join methods.
- **Clients:** `tsh`, `tctl`, Web UI, Machine ID `tbot`; use short-lived certs.
- **Identity:** map SSO groups to Teleport roles; avoid local shared users.
- **High availability:** backend state, certificates, audit storage, and proxy
  availability planned and tested. Details: `references/teleport-architecture.md`.

## Roles and access requests

- Design roles by job function; use labels for environment/app/team scoping.
- Separate read, operate, admin, and break-glass roles. No permanent admin for
  daily work.
- Use access requests for elevated roles; require justification, approver, and
  expiry.
- Enforce session TTL, max session duration, client idle timeout, and MFA for
  privileged actions.
- Kubernetes access: map roles to Kubernetes groups/users with least privilege
  RBAC; avoid cluster-admin.
- Database access: least privilege DB users, read/write separation, audit query
  events. Details: `references/roles.md`, `references/access.md`.

## Audit and session recording

- Enable session recording for SSH/Kubernetes/desktop where appropriate; define
  retention and access controls.
- Forward audit events to SIEM/log storage; alert on anomalous access, failed
  MFA, role changes, certificate issuance anomalies, and break-glass use.
- Protect audit logs from tampering; restrict deletion; encrypt at rest/in
  transit.
- Record access-request approvals/denials; periodically review access.
- Ensure recordings do not capture secrets unnecessarily; redact where supported.
  Details: `references/audit.md`.

## Machine identity

- Use Teleport Machine ID (`tbot`) for CI/CD and workloads needing short-lived
  certs/tokens.
- Prefer join methods with strong attestation (cloud IAM, Kubernetes, TPM, etc.)
  over long-lived static join tokens.
- Scope bot roles narrowly; separate bot identities per workload/environment.
- Rotate and revoke bot credentials; monitor bot-issued cert usage.
- Never store long-lived Teleport user credentials in CI. Details:
  `references/machine-identity.md`.

## Rootless and hardening

- Run Teleport agents as non-root where supported; use systemd hardening,
  read-only paths, and least privilege filesystem access.
- Host SSH access may require privileged components depending on deployment;
  document exception, restrict to audited break-glass paths, and prefer Teleport
  node service with minimal privileges.
- Protect CA keys and auth backend; restrict `tctl` admin access; use MFA.
- Patch Teleport regularly; pin versions; verify release signatures.
- Network: restrict auth/proxy ports; TLS everywhere; no public admin endpoints.

## FinOps guardrails

Teleport and zero-trust infrastructure can become expensive after deployment.
Apply `project-discipline` FinOps.

- **Estimate cost drivers:** Teleport Cloud/Enterprise seats, self-hosted HA
  compute, proxy/auth scaling, audit log ingestion/retention, session recording
  storage, data transfer, and managed database/storage backends.
- **Control retention:** define session recording/audit retention by policy;
  tier/archive old recordings; avoid unbounded storage growth.
- **Right-size:** scale proxies/auth/agents based on measured load; avoid
  over-provisioned HA in non-prod; clean up unused connectors, roles, bots, and
  stale nodes.
- **Budget/alerts:** monitor cloud spend for audit storage, SIEM ingestion,
  load balancers, and Kubernetes/control-plane resources.
- **Review tradeoffs:** document security retention/compliance requirements vs
  cost; never reduce required audit evidence silently.

## Review checklist

- [ ] SSO/MFA enabled; no shared accounts or long-lived SSH keys.
- [ ] Roles least privilege; access requests for elevation; TTLs set.
- [ ] Session recording and audit export enabled; alerts configured.
- [ ] Machine ID used for automation; no static CI credentials.
- [ ] Join tokens/CA/agents hardened; patching and rotation defined.
- [ ] Rootless/non-root agents where possible; exceptions documented.
- [ ] Break-glass path audited, tested, and tightly controlled.
- [ ] Cost drivers (seats, HA, audit/recording storage, SIEM ingestion) estimated, budgeted, and reviewed.
