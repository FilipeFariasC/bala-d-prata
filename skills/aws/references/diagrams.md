# AWS Diagrams

## Principles
- Diagrams are decision records, not decoration. Every boundary, arrow, and label must have a reason.
- Show trust boundaries, data classification, failure domains, and ownership.
- Use one diagram per question: context, network, data flow, deployment, DR.
- Prefer official AWS Architecture Icons when producing polished diagrams; Mermaid/D2 for versioned docs.

## Required views

### 1. System context
- Actors (users, admins, external systems, CI/CD).
- AWS accounts/org boundary.
- Main services and data stores.
- External dependencies and trust boundaries.

### 2. Network topology
- VPCs, AZs, subnets (public/private/data).
- Route tables, IGW/NAT, endpoints/PrivateLink, TGW/VPN/DX.
- Security groups/NACL/firewall boundaries.
- Load balancers, DNS, CDN/WAF.

### 3. Data flow
- Request path and auth points.
- Sync vs async flows (SQS/SNS/EventBridge/Kinesis).
- Data stores, encryption, backups, replication.
- PII/sensitive data labeling and retention points.

### 4. Deployment / CI/CD
- Source, build, artifact, deploy stages.
- OIDC roles, environments, approvals.
- IaC plan/apply path and state backend.

### 5. Failure / DR
- Multi-AZ components, health checks, failover.
- RTO/RPO, backup/restore, replication.
- Degraded mode and dependency failure behavior.

## Mermaid example
```mermaid
flowchart LR
  U[User] --> CF[CloudFront + WAF]
  CF --> ALB[ALB]
  ALB --> APP[ECS/EKS/Lambda]
  APP --> DB[(RDS/Aurora)]
  APP --> Q[SQS]
  Q --> W[Worker]
  APP --> S3[(S3)]
  CI[CI OIDC Role] --> ECR[ECR]
  CI --> IaC[Terraform/CDK]
```

## Review checklist
- [ ] Account/region/AZ boundaries shown.
- [ ] Public vs private subnets clear.
- [ ] Data stores and encryption noted.
- [ ] AuthN/AuthZ points shown.
- [ ] Failure domains and health checks visible.
- [ ] Async flows have DLQ/retry noted.
- [ ] Diagram matches IaC and actual inventory.
- [ ] Owners and environments labeled.

## Anti-patterns
- One giant diagram with no legend or scope.
- Missing trust boundaries.
- Arrows without protocol/data classification.
- Diagrams that omit managed control planes but imply they don't exist.
- "Future state" presented as current state.
