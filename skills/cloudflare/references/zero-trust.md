# Zero Trust with Cloudflare

## Scope

Cloudflare One combines Access (identity-aware proxy), Gateway (device egress/DNS/network policy), WARP (client),
Tunnel (private connectivity), and supporting services (DLP, CASB, browser isolation, email security). It is not a
single product and not a full replacement for every access pattern.

## Access

- Access protects HTTP and infrastructure applications with SSO/IdP policies before traffic reaches the app.
- Configure an IdP (OIDC/SAML), map groups/claims to policies, and require MFA at the IdP for privileged apps.
- Policies: allow by identity/group/device posture, require service token/mTLS for machines, deny by default.
- Avoid `everyone` and `bypass` policies. If a bypass is unavoidable, document the reason, compensating controls,
  owner, and expiry.
- Session duration should match data sensitivity; shorter for admin, longer for low-risk read-only apps.
- Use separate applications/policies for admin, support, and production access; do not share one broad app.
- Protect previews, internal tools, and non-production environments too; they are common weak points.
- Test negative cases: unauthenticated, wrong group, expired session, revoked user, wrong device posture.

## IdP and identity

- Prefer a single trusted IdP per workforce where possible; avoid local passwords.
- Validate SAML/OIDC configuration: ACS/redirect URLs, signing certs, audience, attribute mapping, clock skew.
- Map groups to least-privilege policies; do not use email as an immutable identifier.
- Enable SCIM/provisioning where available; deprovision promptly on offboarding.
- Log IdP and Access authentication events; alert on failures, MFA changes, and policy edits.

## Service tokens and mTLS

- Use Access service tokens for machine-to-machine HTTP access; scope to one application, rotate, and store as secrets.
- Prefer mTLS with short-lived certificates where the client supports it; validate client certs at the origin/Access.
- Do not reuse a human session/token for automation.
- Bind tokens to specific Access apps and environments; separate CI, staging, and production.
- Monitor token usage and revoke on suspicion; a leaked service token bypasses interactive SSO.

## Gateway and WARP

- Gateway enforces DNS, HTTP, and network policies for devices enrolled in WARP. Without enrollment, it does not see
  the traffic.
- Start in log/audit mode, then enforce. Broad blocks can break updates, collaboration tools, and developer workflows.
- Policies: default deny or default allow with explicit blocks, by category, domain, IP, port, identity, device posture.
- WARP enrollment: device registration, SSO, posture checks, split tunnel, and local proxy behavior must be designed.
- Do not treat Gateway as a substitute for workload segmentation, security groups, or Kubernetes NetworkPolicy.
- Server workloads and CI runners need their own egress design; WARP is device-centric.

## Tunnel

- `cloudflared` creates outbound-only connections from a private network to Cloudflare; no inbound firewall holes.
- Run multiple connectors for HA, non-root, with hardened systemd (no new privileges, protected system/home, private
  tmp, restricted capabilities).
- Store tunnel credentials/tokens in a secret manager; rotate; do not commit them.
- Restrict connector egress to what it needs; compromise of a connector can expose private services.
- Publish only the required hostnames/services; avoid a blanket private-network route.
- Monitor connector health, reconnects, and origin latency; alert on disconnect.

## Device posture and sessions

- Posture checks (OS version, disk encryption, EDR, certificate) are policy inputs, not proof of a healthy device.
- Combine posture with patching, endpoint detection, least privilege, and user training.
- Session length and re-authentication are risk controls; shorter sessions for admin and sensitive data.
- WARP + Gateway can enforce egress, but local admin/root on a device can often bypass client-side controls.
- Define break-glass access with strong MFA, audit, time bounds, and a post-use review.

## Logging and operations

- Export Access/Gateway logs to SIEM or durable storage; include user, app, policy, decision, device, and Ray ID.
- Alert on policy changes, repeated denials, impossible travel, MFA failures, connector down, and service-token anomalies.
- Review access periodically; remove stale apps, groups, tokens, and connectors.
- Protect audit logs from tampering; define retention consistent with policy/compliance.
- Test IdP outage behavior and break-glass path; document degraded mode.

## Deployment sequence

1. Inventory apps, users, groups, devices, private networks, and current VPN/SSH access.
2. Configure IdP and test SSO with a low-risk app.
3. Pilot Access on one app with log/allow policies; verify negative cases.
4. Enroll a small WARP/Gateway group; start with DNS/HTTP logging.
5. Add Tunnel for private origins; remove inbound exposure after verification.
6. Enforce Gateway policies gradually; monitor breakage.
7. Migrate admin/SSH/database access with protocol-appropriate tools.
8. Decommission legacy VPN/public endpoints; keep a tested break-glass path.

## Cloudflare vs Teleport

| Concern | Cloudflare Access/Gateway/Tunnel | Teleport |
|---|---|---|
| Primary use | Edge SSO, device egress, private HTTP/network connectivity | Certificate-based access to SSH, Kubernetes, databases, apps |
| Identity | IdP + Access policies | IdP + short-lived certs + RBAC roles |
| Protocol awareness | HTTP-centric; infrastructure apps via connectors | SSH/K8s/DB protocol-aware |
| Session recording | Limited/none for SSH/DB | Strong audit/session recording |
| Machine access | Service tokens/mTLS | Machine ID/short-lived certs |
| Best fit | SaaS/internal web apps, device egress, Tunnel | Engineering privileged access, compliance recording |

They complement: expose Teleport behind Cloudflare Tunnel/Access, but do not claim Access replaces Teleport's
protocol-aware RBAC or session recording. See `zero-trust-access` for Teleport design.

## Review checklist

- [ ] App inventory, owners, sensitivity, and access groups defined.
- [ ] IdP SSO/MFA enforced; group mapping least privilege.
- [ ] No `everyone`/`bypass` without documented exception and expiry.
- [ ] Service tokens scoped/rotated; mTLS where possible.
- [ ] Gateway policies piloted, enforced, and monitored.
- [ ] WARP enrollment/posture/split tunnel designed.
- [ ] Tunnel HA, non-root, restricted egress, rotated tokens.
- [ ] Session length and break-glass path defined/tested.
- [ ] Logs exported; alerts on policy/auth/connector anomalies.
- [ ] Legacy VPN/public endpoints removed after migration.
- [ ] Teleport boundary understood where applicable.

## Anti-patterns

- `everyone` policy on an internal admin app.
- Bypass policy "temporarily" left for years.
- Access protecting the UI but leaving the origin publicly reachable.
- One service token shared by CI, staging, and production.
- WARP enforced without a pilot, breaking updates or developer tools.
- Tunnel connector run as root with broad network access.
- Assuming Access records SSH/database sessions like Teleport.
