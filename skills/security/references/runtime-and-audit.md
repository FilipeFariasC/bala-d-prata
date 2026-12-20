# Runtime Defense and Tamper-Evident Audit

## Least privilege at runtime

- Non-root users, read-only root filesystems, dropped capabilities, no
  privileged containers, no Docker socket mounts.
- Network policies default-deny; egress allowlists for services that call
  out; DNS and NTP explicit.
- Service identities are distinct per workload; shared identities are
  findings.
- Filesystem and permission boundaries documented; writes limited to
  declared paths.

## Detection

Alert (with owner and runbook) on:

- Authentication failure spikes, lockouts, MFA anomalies.
- Privilege changes: role/permission/policy modifications, new admins.
- Secrets access anomalies: unusual volumes, off-hours reads, new
  principals.
- Egress anomalies: unexpected destinations, volumes, protocols.
- Integrity events: unexpected binary/config changes, admission denials,
  audit-log gaps.

## Tamper-evident audit

- Security-relevant events logged: authentication (success/failure), MFA,
  authorization denials, admin/support actions, privilege changes, secret
  access, data exports, trust-boundary crossings, config changes.
- Logs are append-only; forward to a store the actors cannot modify;
  integrity via immutability settings, hashing/chaining, or WORM storage.
- Structured events with actor, action, object, tenant, time, source,
  outcome, and correlation ID; no secrets, no PII beyond what the event
  requires (coordinate with `privacy`).
- Clock discipline (NTP) and time-zone normalization; audit timelines must
  correlate across services.

## Incident security actions

- Contain: revoke credentials/sessions/keys, isolate workloads, block
  indicators, disable compromised identities.
- Preserve: export audit evidence before rotation or cleanup destroys it;
  record hashes of collected evidence.
- Eradicate/verify: patch root cause, rotate everything plausibly exposed,
  verify controls with tests.
- Operational response (on-call flow, comms, RCA, postmortem) belongs to
  `incident`; this skill owns the security-specific actions above.
- Breach-notification assessment is coordinated with `privacy` and counsel;
  it is a legal decision, not an engineering one.

## Verification

- Test that denials happen: unauthorized role, revoked credential, expired
  token, tampered artifact.
- Test audit coverage: every event class in the inventory appears in
  sampled traffic.
- Verify tamper resistance: attempt to modify/delete an audit event and
  confirm the control holds.
