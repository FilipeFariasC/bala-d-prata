# Kubernetes Runtime Security

## Signals

- API server audit logs: auth failures, RBAC changes, secret reads, exec/attach.
- Workload logs: app errors, authz failures, suspicious inputs.
- Runtime events: Falco/Tetragon/eBPF alerts for shell in container, privilege escalation, crypto mining, unexpected outbound connections.
- Network: flow logs, DNS logs, service mesh telemetry.

## Controls

- Runtime detection agent as DaemonSet with least privilege and tested performance.
- Immutable workloads: read-only root FS, no package managers in runtime image.
- Alert routing: severity-based, actionable, deduplicated.
- Incident playbooks: isolate pod (NetworkPolicy/quarantine label), capture logs, cordon node if needed, rotate secrets.

## Patching

- Regular node OS and Kubernetes patching.
- Rebuild images on base CVEs; rescan registry.
- Track vulnerable workloads by image digest/SBOM.
