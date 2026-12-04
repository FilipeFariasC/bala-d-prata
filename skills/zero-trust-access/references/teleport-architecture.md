# Teleport Architecture

## Core components

- **Auth Service:** certificate authority, authentication, authorization, audit.
- **Proxy Service:** public entry point; routes client connections to resources.
- **Agents/Services:** SSH, Kubernetes, Database, App, Desktop services registered to cluster.
- **Clients:** `tsh` (user), `tctl` (admin), Web UI, `tbot` (Machine ID).

## Deployment notes

- High availability: redundant proxies/auth, durable backend, tested failover.
- TLS everywhere; restrict network access to auth/proxy ports.
- Use SSO connector (OIDC/SAML) and MFA; avoid local shared users.
- Separate staging/prod clusters or strong tenant boundaries.
- Patch Teleport regularly; pin and verify releases.

## FinOps

- Model cost before deployment: Teleport Cloud/Enterprise licensing, seats,
  self-hosted compute, load balancers, storage backend, audit/event export,
  session recording storage, and SIEM ingestion.
- Set retention/lifecycle for audit logs and session recordings; archive or
  expire per compliance policy.
- Right-size HA components; use non-prod sizing appropriate to load.
- Monitor storage growth and ingest volume; alert on anomalies.
- Clean up stale resources, unused agents/bots/tokens, and orphaned storage.

## Join methods

- Prefer short-lived/attested join tokens (cloud IAM, Kubernetes, TPM) over static tokens.
- Scope tokens to node type, labels, and expiry.
- Rotate/revoke tokens; audit join events.
