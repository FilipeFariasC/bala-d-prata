# GCP Diagrams

Diagrams are review artifacts, not decoration. Keep them versioned with the
architecture decision, render them in pull requests/docs, and update them when
the topology or data flow changes. One diagram should answer one question.

## Conventions

- Label projects, folders, regions/zones, environments, and ownership.
- Draw trust boundaries explicitly (internet, corporate, VPC, perimeter,
  tenant) and mark data classification.
- Show direction of flows and protocols (HTTPS, gRPC, SQL, Pub/Sub, private
  peering/PSC); distinguish control plane from data plane.
- Show failure domains (zone/region) and replication/failover paths.
- Use a legend for icons/colors; do not rely on color alone.
- Keep prod and non-prod in separate diagrams or clearly separated groups.
- Mark preview/beta components and external dependencies.
- Avoid secret values, public IPs, customer names, or account IDs in diagrams.

## Diagram types

| Question | Type |
|---|---|
| Who can access what, through which boundary? | flow / trust-boundary diagram |
| What talks to what, and in what order? | sequence diagram |
| How is data modeled/stored? | ER diagram |
| What happens during failover? | flow + state/sequence |
| How does delivery work? | pipeline/sequence diagram |
| What is the resource hierarchy? | tree/flow diagram |

## Resource hierarchy

```mermaid
flowchart TB
  Org["Organization"] --> Folders["Folders: environment / business"]
  Folders --> Projects["Projects: prod / non-prod / shared"]
  Projects --> Resources["Resources: VPC, GKE, Cloud Run, BigQuery"]
  Billing["Billing account"] --> Projects
  Logs["Central log bucket"] --> Projects
  Policies["Org policies / IAM"] --> Folders
```

## Web application topology

```mermaid
flowchart LR
  Users["Users"] --> DNS["Cloud DNS"]
  DNS --> Edge["Global external ALB + Cloud Armor + CDN"]
  Edge --> App["Cloud Run / GKE"]
  App --> SQL["Cloud SQL / AlloyDB"]
  App --> Cache["Memorystore"]
  App --> PubSub["Pub/Sub"]
  PubSub --> Workers["Workers / Cloud Run jobs"]
  Workers --> Lake["Cloud Storage"]
  Workers --> BQ["BigQuery"]
  App --> Secrets["Secret Manager"]
  App --> KMS["Cloud KMS"]
  App --> Obs["Cloud Logging / Monitoring / Trace"]
```

## GKE platform

```mermaid
flowchart TB
  CICD["CI/CD with OIDC"] --> AR["Artifact Registry"]
  AR --> GKE["Regional private GKE cluster"]
  GKE --> WIF["Workload Identity Federation for GKE"]
  WIF --> GSA["IAM service accounts"]
  GKE --> BA["Binary Authorization"]
  GKE --> Net["Dataplane V2 / NetworkPolicy"]
  GKE --> Obs["Cloud Logging / Monitoring"]
  GKE --> Backup["Backup for GKE"]
  GKE --> Egress["Cloud NAT / Private Service Connect"]
```

## Data pipeline

```mermaid
flowchart LR
  Sources["Apps / CDC / files"] --> Ingest["Pub/Sub / Datastream"]
  Ingest --> Process["Dataflow / Dataproc"]
  Process --> Raw["Cloud Storage raw"]
  Raw --> Curated["BigQuery curated"]
  Process --> Curated
  Curated --> Transform["Dataform / dbt"]
  Transform --> Serve["BI / Vertex AI"]
  Curated --> Govern["Dataplex catalog / lineage / quality"]
  Ingest --> DLQ["Dead-letter topic"]
```

## CI/CD identity flow

```mermaid
sequenceDiagram
  participant Dev as Developer
  participant Git as Git repository
  participant CI as CI pipeline
  participant WIF as Workload Identity Federation
  participant GCP as GCP project
  Dev->>Git: push / pull request
  Git->>CI: trigger
  CI->>WIF: OIDC token
  WIF-->>CI: short-lived credentials
  CI->>GCP: plan (read-only)
  CI->>GCP: apply (approved environment)
```

## Shared VPC and private access

```mermaid
flowchart TB
  OnPrem["On-prem / partner"] --> Hybrid["HA VPN / Interconnect"]
  Hybrid --> Host["Shared VPC host project"]
  Host --> AppSubnet["Subnet: application"]
  Host --> DataSubnet["Subnet: data"]
  AppSubnet --> SvcA["Service project A: Cloud Run / GKE"]
  DataSubnet --> SvcB["Service project B: Cloud SQL"]
  SvcA --> PSC["Private Service Connect / Private Google Access"]
  SvcB --> KMS["Cloud KMS / CMEK"]
```

## Maintenance rules

- Store Mermaid source in the repo; do not embed only screenshots.
- Update the diagram in the same change as the architecture/IaC change.
- Validate Mermaid rendering in CI/docs preview; keep syntax simple.
- Link the diagram to the ADR/runbook and mark its last-reviewed date/owner.
- Remove stale diagrams or mark them superseded; do not leave contradictory
  sources of truth.

## Anti-patterns

- Stale diagrams that no longer match IaC.
- Mixing prod/non-prod and multiple trust levels without boundaries.
- Vendor icon soup with no legend or flow direction.
- Showing only the happy path; omitting async/retry/DR paths.
- Putting secrets, public IPs, customer data, or account IDs in diagrams.
- Using a diagram as the only documentation for IAM/network rules.

## Review checklist

- [ ] Diagram answers a specific architecture question.
- [ ] Projects, regions/zones, environments, and ownership labeled.
- [ ] Trust boundaries and data classification visible.
- [ ] Control/data flows and protocols directional and labeled.
- [ ] Failure domains, replication, and failover paths shown.
- [ ] Preview/beta/external dependencies marked.
- [ ] Source is versioned and matches IaC/current state.
- [ ] No secrets/PII; legend and last-reviewed date present.
