# Security and Identity

Guidance for DigitalOcean identity, access, secrets, network exposure, and
audit. Pair with `cloud-security`, `devsecops`, and
`references/networking-vpc.md`.

## Identity model

- Use DigitalOcean Teams for shared ownership. Every human has their own
  identity; do not share accounts or credentials.
- Assign the least-privilege team role that allows the person to do their job.
  Review roles when people change teams or leave.
- Require MFA for every human account, especially owners and billing.
- Use SSO where available and enforce it for production access.
- Separate production, staging, and development by team/project and credentials.
  A single owner account for everything concentrates risk.
- Keep an inventory of who can access production and why. Review it on a
  schedule.

## API tokens

- Prefer scoped, expiring tokens over full-access personal tokens.
- Give each automation its own token; do not reuse a human token in CI.
- Store tokens in a secret manager or CI secret store. Never commit them, print
  them, or place them in URLs.
- Rotate tokens on a schedule and immediately after exposure, role change, or a
  suspicious audit event.
- Audit token creation and deletion. An unused token with broad scope is a latent
  breach.
- Revoke tokens for departed team members and retired pipelines.
- Do not put tokens in Terraform variables committed to Git, app specs, user
  data, or container images.

## Secrets management

- Use DigitalOcean Secrets Manager for platform-integrated secrets where
  supported, or an external secret manager for broader needs.
- Secrets are regional resources; keep them in the same region as consumers and
  plan replication for disaster recovery.
- Grant access by application identity, not by copying secret values into many
  places.
- Inject secrets at runtime. Do not bake them into images, AMIs, snapshots, or
  build artifacts.
- Separate secret scopes: build-time secrets are visible to the build system;
  run-time secrets are visible to the running application.
- Rotate database passwords, API tokens, registry credentials, and Spaces keys
  independently. Record the rotation owner and procedure.
- Never log secrets, tokens, connection strings, or personal data. Redact at the
  logging boundary.

## Network and host controls

- Use Cloud Firewalls with default-deny inbound. Restrict SSH/RDP and database
  ports to bastion, VPN, or explicit trusted sources.
- Prefer private VPC paths for service-to-service and database traffic.
- Use trusted sources on managed databases; avoid public access and broad CIDRs.
- Harden Droplets: minimal image, patching, SSH keys only, no password root
  login, host firewall, and endpoint monitoring.
- Keep DOKS control plane access restricted and audit kubeconfig distribution.
- Use NetworkPolicies and admission controls for pod segmentation.
- Restrict egress where feasible; a compromised workload should not have
  unrestricted outbound access.
- Enable DDoS protections available at the edge and load balancer; do not rely
  on them as the only control.

## Data protection

- Classify data before storing it: public, internal, confidential, restricted.
- Encrypt in transit with verified TLS; encrypt at rest using platform features
  and application-level encryption for sensitive fields.
- Do not put production data in development/test. Use synthetic or properly
  anonymized data.
- Define retention and deletion for databases, Spaces objects, volumes,
  snapshots, logs, and backups.
- Protect backups with separate credentials and access controls; test restore.
- Limit who can export or copy data; exfiltration is an identity and egress
  problem as much as a storage problem.
- Comply with residency requirements when choosing regions and CDN behavior.

## Audit and monitoring

- Enable activity/audit logging and ship it to a durable, access-controlled
  destination.
- Alert on high-risk events: token creation, role changes, firewall changes,
  database public exposure, bucket policy changes, registry credential changes,
  and destructive deletions.
- Monitor authentication failures and unusual API usage.
- Keep audit logs long enough to investigate incidents and meet compliance.
- Review logs for secrets/PII and fix leakage at the source.
- Correlate cloud audit events with CI/CD deploy events and application logs.

## Supply chain

- Pin dependencies and base images; verify checksums/signatures.
- Scan images and dependencies in CI; generate SBOMs.
- Restrict who can push production images and deploy to production.
- Use separate registries or repositories for production and experimental
  builds.
- Review third-party actions, modules, and providers before use; pin versions.
- Treat a compromised CI token as a production incident.

## Incident response

1. Contain: revoke tokens/keys, disable compromised users, restrict network
   access, isolate resources.
2. Preserve: snapshot logs, audit events, and affected resource state before
   cleanup.
3. Assess: determine data access, persistence, and blast radius.
4. Eradicate: remove backdoors, rotate all potentially exposed credentials,
   patch the entry point.
5. Recover: restore from trusted backups, verify integrity, monitor closely.
6. Learn: document timeline, root cause, and preventive actions.

Do not delete evidence or rotate only one credential when the scope is unknown.

## Anti-patterns

- Shared human accounts or one owner token for all automation.
- MFA optional for production or billing.
- Full-access tokens in CI, app specs, user data, or Git.
- Secrets in environment variables printed by debug endpoints or logs.
- Public databases, SSH, or admin ports open to the internet.
- Production data copied to development for convenience.
- Audit logging disabled or never reviewed.
- Backups accessible with the same credentials as production.
- Broad egress and no containment plan.
- Security review limited to network controls, ignoring identity and secrets.

## Review checklist

- [ ] Humans have unique identities, MFA, and least-privilege roles.
- [ ] Automation uses scoped, expiring, rotated tokens.
- [ ] Secrets are in a manager, injected at runtime, and never in code/images.
- [ ] Firewalls default deny; admin and data ports are private.
- [ ] Databases use trusted sources and private access.
- [ ] Data is classified, encrypted, retained, and deleted per policy.
- [ ] Audit logging is enabled, shipped, and alerted.
- [ ] Supply chain is pinned, scanned, and access-controlled.
- [ ] Incident response covers revocation, evidence, and recovery.
- [ ] Access reviews and token inventories are current.

## Related guidance

- `cloud-security/references/digitalocean.md` for the provider baseline.
- `devsecops` for threat modeling, supply chain, and incident practice.
- `references/networking-vpc.md` for firewalls and private access.
- `references/managed-databases.md` for database security.
- `references/container-registry.md` for image credentials.
