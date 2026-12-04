# Docker Swarm (Rootful Exception)

Docker Swarm is **rootful**. It does not satisfy the rootless default. Use it
only when explicitly required and document the exception.

## If Swarm is mandatory

- Isolate manager/worker nodes; patch OS and Docker Engine regularly.
- Use mTLS (Swarm default) and rotate certificates.
- Use Docker secrets/configs; never env vars in stack files for secrets.
- Least privilege service accounts; no privileged services; no socket mounts.
- Network segmentation: overlay networks per app tier; restrict ingress.
- Enable audit logging on nodes; monitor manager API access.
- Limit who can deploy/update stacks; protected CI runners.

## Preferred alternatives

| Need | Alternative |
|---|---|
| Orchestration + rootless workloads | Kubernetes with Pod Security `restricted` |
| Lightweight cluster | k3s (evaluate rootless/privilege needs) |
| Simple single-host services | Podman + Quadlet/systemd |
| Compose-like deployment | Podman Compose/kube play where compatible |

## Exception record

Document: business reason, why alternatives rejected, compensating controls,
node hardening, owner, review date, migration plan.
