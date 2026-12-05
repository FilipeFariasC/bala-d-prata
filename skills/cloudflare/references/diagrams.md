# Cloudflare Diagrams

## Principles
- Show request path, trust boundaries, cache behavior, and data consistency boundaries.
- Label what runs at edge vs origin vs browser.
- Keep diagrams versioned (Mermaid/D2) and aligned with Wrangler/Terraform.

## Required views

### 1. Edge request path
```mermaid
flowchart LR
  U[User] --> DNS[Cloudflare DNS]
  DNS --> WAF[WAF/Bot/Rate Limit]
  WAF --> C[Cache]
  C -->|HIT| U
  C -->|MISS| WK[Worker/Pages Function]
  WK --> D1[(D1)]
  WK --> R2[(R2)]
  WK --> KV[(KV)]
  WK --> O[Origin]
```

### 2. Data/state map
- Show KV/R2/D1/DO/Queues ownership and consistency expectations.
- Mark which component is source of truth.
- Mark retries/idempotency/DLQ for async flows.

### 3. Zero Trust access
- User/device -> WARP/Access -> Tunnel -> private app/origin.
- IdP, MFA/device posture, service tokens, policy evaluation points.

### 4. Deployment flow
- Git/CI -> Wrangler/Terraform plan -> staged deploy -> versions/gradual rollout -> rollback.

## Review checklist
- [ ] DNS/proxy status and origin exposure shown.
- [ ] Cache HIT/MISS and bypass conditions labeled.
- [ ] Bindings/data stores labeled with consistency model.
- [ ] Auth/secrets boundaries shown.
- [ ] Failure paths and fallbacks shown.
- [ ] Rollback path documented.

## Anti-patterns
- Diagram hides origin dependency.
- No distinction between KV eventual reads and DO strong consistency.
- Authenticated endpoints drawn through shared cache without key/Bypass rules.
- Zero Trust diagram without IdP/policy/audit points.
