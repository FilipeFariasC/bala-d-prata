# Audit Checklist and Report

Use this checklist for read-only architecture, security, reliability, and cost
reviews of DigitalOcean environments. It does not replace repository rules,
provider documentation, or a penetration test.

## How to use

1. Define scope: accounts, regions, services, environments, and repositories.
2. Gather evidence: IaC, plans, app specs, diagrams, metrics, policies, and
   screenshots of settings that are not in code.
3. Mark each item pass, fail, not applicable, or unknown. Unknown is not pass.
4. Assign severity by impact and likelihood, not by how easy the fix is.
5. Report evidence and assumptions; never invent a resource state.
6. Keep the review read-only unless implementation is explicitly requested.

## Scope and evidence

- [ ] Accounts, teams, regions, and environments are listed.
- [ ] Repositories, state files, and deploy pipelines are identified.
- [ ] Architecture diagram and data-flow/trust boundaries exist.
- [ ] Owners for application, data, network, and on-call are known.
- [ ] Evidence is dated and tied to a commit, plan, or resource ID.
- [ ] Out-of-scope areas and unverified claims are stated.

## Architecture

- [ ] Region/datacenter mapping is valid for every component.
- [ ] Availability claims match the actual topology (nodes, standby, multi-region).
- [ ] Environments are isolated by account/team, VPC, data, and credentials.
- [ ] Failure domains and RTO/RPO are documented.
- [ ] Data residency, retention, and deletion are defined.
- [ ] Significant decisions have alternatives and tradeoffs recorded.
- [ ] Preview features have an exit plan and risk acceptance.

## Network

- [ ] VPC CIDRs are documented, non-overlapping, and sized for growth.
- [ ] Resources are in the intended VPC/datacenter; private paths are used.
- [ ] Cloud Firewalls default deny; admin and database ports are restricted.
- [ ] No `0.0.0.0/0`/`::/0` on SSH, RDP, databases, or management.
- [ ] NAT Gateway is correctly routed, sized, and monitored.
- [ ] VPC-local DNS resolver or forwarding is configured and tested.
- [ ] Peering routes are present on both sides; non-transitivity is understood.
- [ ] Database trusted sources are specific; public access is disabled.
- [ ] App Platform VPC egress and bindable variables are configured.
- [ ] Preview subnets/routes are not treated as stable without an exit plan.

## Identity and secrets

- [ ] Humans have unique accounts, MFA, and least-privilege roles.
- [ ] Automation uses scoped, expiring, rotated tokens, not personal tokens.
- [ ] Secrets are in a manager and injected at runtime.
- [ ] No secrets in Git, IaC, state, app specs, user data, images, or logs.
- [ ] Database, registry, Spaces, and API credentials are rotated.
- [ ] Audit/activity logging is enabled, shipped, and alerted.
- [ ] Access reviews cover departed users, unused tokens, and production roles.

## Compute and containers

- [ ] Droplet images are minimal, patched, and reproducibly built.
- [ ] SSH keys only; no password root login; break-glass access is audited.
- [ ] Backups/snapshots exist and restores are tested.
- [ ] Autoscale pools are stateless, bounded, and drain on scale-in.
- [ ] App Platform local disk is not used for durable data.
- [ ] App Platform health checks, env scopes, and autoscaling are correct.
- [ ] DOKS RBAC, NetworkPolicies, PDBs, requests/limits, and admission controls exist.
- [ ] DOKS versions are supported; upgrade plan and surge capacity exist.
- [ ] Isolated workers have a default NAT Gateway and supported version.
- [ ] Image pull credentials are scoped; images are pinned and scanned.

## Data and storage

- [ ] Database engine/edition/version/plan match the requirement.
- [ ] TLS is verified; no `sslmode=disable` or disabled verification.
- [ ] Pool mode, pool size, client pool, and timeouts align with capacity.
- [ ] Standby/read topology is supported; staleness is handled.
- [ ] Backups, PITR, retention, off-account copies, and restore tests exist.
- [ ] `pg_dump`/migrations bypass transaction pools where required.
- [ ] Spaces keys/policies are least privilege; public access is intentional.
- [ ] CORS, CDN cache, lifecycle, versioning, and cold storage are correct.
- [ ] Volumes/NFS access modes, snapshots, and reclaim policies are safe.
- [ ] Critical object data is replicated; Spaces is not treated as a backup.

## IaC and delivery

- [ ] Provider and modules are pinned; lock file is committed.
- [ ] State is remote, encrypted, access-controlled, backed up, and serialized.
- [ ] State is split by environment and blast radius.
- [ ] Plans are reviewed for replacement, deletion, exposure, secrets, and cost.
- [ ] Stateful resources have `prevent_destroy` or equivalent.
- [ ] CI separates plan/apply identities; production requires approval.
- [ ] Drift detection and import/move procedures exist.
- [ ] Destructive changes were tested in a disposable environment.

## Observability and reliability

- [ ] SLIs/SLOs and user-path dashboards exist.
- [ ] Alerts are actionable, owned, and linked to runbooks.
- [ ] Database, NAT, DNS, registry, certificate, and backup signals are monitored.
- [ ] Logs are structured, shipped, retained, and redacted.
- [ ] Tracing covers services and async boundaries.
- [ ] Failover, restore, and alerting have been tested.
- [ ] Capacity trends and autoscaling bounds are reviewed.
- [ ] Incident response covers revocation, evidence, and recovery.

## Cost

- [ ] Resources are tagged by owner, environment, service, and cost center.
- [ ] Budgets/alerts exist; spend is reviewed against projections.
- [ ] Largest and fastest-growing drivers are understood.
- [ ] Autoscaling maximums and non-production schedules are set.
- [ ] Lifecycle/retention covers snapshots, images, logs, and objects.
- [ ] Orphaned volumes, IPs, load balancers, NAT gateways, and registries are removed.
- [ ] Unit economics are tracked; reliability spend matches objectives.

## Severity

| Severity | Meaning | Examples |
|---|---|---|
| Critical | active exposure or likely data loss | public database, leaked token, no backups |
| High | likely breach/outage or major cost | default-allow admin, single-AZ HA claim |
| Medium | degraded resilience/security/cost | missing alerts, stale snapshots, broad CIDR |
| Low | hygiene or defense-in-depth | naming, unused resources, docs |

Adjust severity with data classification, exposure, and blast radius. State the
reasoning.

## Report template

```markdown
# DigitalOcean Review: <scope>

## Summary
Scope, dates, overall risk, and top 3 actions.

## Findings
### [Severity] <title>
- Evidence: resource/file/metric with date.
- Impact: what fails, leaks, or costs.
- Recommendation: concrete change and tradeoff.
- Verification: command, plan, or test that proves the fix.

## Assumptions and unknowns
What could change the conclusion.

## Validation performed
Commands, plans, tests, and environments. Read-only vs applied.

## Residual risk
Accepted risks, owner, review date.

## Appendix
Evidence index, resource IDs, diagram links.
```

## Local-first exception

- Offline checks: detector, formatting, validation, policy tests, unit tests with
  fakes.
- Provider-dependent plans/applies: dedicated non-production account, synthetic
  data, isolated credentials, documented teardown.
- No comprehensive DigitalOcean emulator exists; do not claim full local
  integration coverage.
- Real staging validation belongs to the sandbox team and is outside the default
  local test run.
- Never use production data or tokens in local tests, fixtures, or CI.

## Sign-off

- [ ] Findings reviewed with the owner.
- [ ] Critical/high items have an owner and due date.
- [ ] Residual risk documented and accepted by the accountable person.
- [ ] Re-review date set for accepted risks.
- [ ] Evidence retained according to policy.

## Related guidance

- `references/architecture.md` through `references/reliability-cost.md` for
  domain detail.
- `cloud-security` for security control expectations.
- `quality-assurance` for review and evidence standards.
- `local-first` for the offline testing boundary.
