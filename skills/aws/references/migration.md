# AWS Migration

## Principles
- Migrate business capability, not just servers. Start with inventory, dependencies, and outcomes.
- Use the 6 Rs: rehost, replatform, refactor/re-architect, repurchase, retain, retire.
- No big-bang cutover without rollback. Prefer waves.
- Validate security, data integrity, performance, and cost before and after cutover.

## Discovery and planning
- Inventory apps, owners, dependencies, data stores, SLAs, compliance, and connectivity.
- Classify by criticality, coupling, migration difficulty, and business value.
- Define target account/landing zone, network, identity, observability, and IaC model first.
- Choose wave order: low-risk/stateless first, tightly coupled/core systems later.

## 6 Rs selection
| Strategy | Use when | AWS tools/patterns | Risk |
|---|---|---|---|
| Rehost | fast lift-and-shift | MGN, EC2, EBS snapshots | carries legacy debt |
| Replatform | small managed-service gains | RDS, ECS/Fargate, ALB | config drift if manual |
| Refactor | need scale/velocity/cost change | Lambda, ECS/EKS, managed DBs | highest delivery risk |
| Repurchase | SaaS replaces custom app | Marketplace/SaaS integration | data migration/integration |
| Retain | not ready or no value | document owner/review date | hidden ongoing cost |
| Retire | unused | decommission plan | missed dependency |

## Data migration
- **Databases:** DMS/SCT for homogeneous/heterogeneous migrations; validate schema, types, constraints, performance.
- **Files/objects:** DataSync, S3 Transfer Family, Storage Gateway, Snowball for large/offline.
- **Cutover:** snapshot/CDC where possible; freeze writes or use dual-write only with reconciliation plan.
- **Integrity:** row counts/checksums/sample queries/business invariants; test rollback.

## Network and identity
- Establish landing zone, VPC, hybrid connectivity (VPN/DX), DNS, and routing before app moves.
- Map on-prem identities to IAM Identity Center/SAML/OIDC; avoid long-lived keys.
- Keep private connectivity for data replication where possible.

## Cutover and rollback
- Define RTO/RPO, maintenance window, go/no-go checklist, and owner.
- Run rehearsal cutover in non-prod or shadow environment.
- Keep source system recoverable until validation passes.
- Rollback triggers: data mismatch, auth failure, unacceptable latency, error rate, missing logs.

## Validation
- Functional smoke tests and critical user journeys.
- Performance baseline vs target.
- Security checks: IAM, encryption, logging, exposure.
- Cost baseline after migration.
- Runbooks and on-call ownership updated.

## Anti-patterns
- Migrating without landing zone/IAM/network guardrails.
- Big-bang cutover for coupled systems.
- No data reconciliation.
- Keeping dual-write forever.
- Ignoring egress/transfer costs and licensing.
