# Rootless Matrix

Rootless is the default. Rootful execution is an exception that requires
documented justification, compensating controls, owner, and expiry.

## Decision rule

1. Can the task run rootless with supported tooling? Use it.
2. If not, can it run in an isolated ephemeral VM/sandbox instead of host root?
3. If host/rootful is unavoidable, minimize scope, isolate, audit, and plan
   migration/removal.

## Matrix

| Tool/Area | Rootless default | Rootful needed? | Notes | Compensating controls |
|---|---|---|---|---|
| Podman | Yes, default | Rare | Best default for local/CI container builds/runs | SELinux/AppArmor, userns, no socket mount |
| Docker Engine | Yes, rootless mode | Sometimes | Rootless mode has networking/port/driver limits | cgroup v2, userns, no `docker.sock`, scan/sign |
| Docker Compose | Yes with rootless Docker | Depends on features | Validate privileged/host-network service needs | Avoid privileged, host network, socket mounts |
| Docker Swarm | No | Yes | Swarm manager/worker operations are rootful | Isolate nodes, mTLS, secrets, patching, prefer K8s/k3s |
| Kubernetes workloads | Mostly yes | Some system components | Pod Security `restricted`; non-root UID, drop caps | Admission, RBAC, NetworkPolicy, audit, runtime detection |
| Kubernetes nodes/k3s rootless | Partial | Often | CNI/CSI/ingress/storage may need privileges | Harden nodes, separate system namespaces, audit |
| OpenTofu/Terraform | Yes | No for CLI | State/backend credentials are the real risk | OIDC, encrypted remote state, least privilege |
| GitLab Runner | Yes | Sometimes legacy executors | Prefer rootless BuildKit/Kaniko/Buildah | Ephemeral runner, protected tags, no socket, no privileged |
| SAST/SCA/secret scanners | Yes | Rare | Run in container/job as non-root | Pin tool image digest, read-only FS, no secrets in logs |
| DAST scanners | Yes | Rare | Needs network reachability to target | Isolated staging target, rate limits, auth scope |
| Teleport agents | Often yes | Host SSH/bootstrap cases | Prefer non-root agent/service accounts | MFA, short TTL certs, audit, restricted sudo, break-glass |
| MiniStack | Yes | No for normal use | Can run as `--user`; image defaults to root unless set | Non-root, no socket, loopback bind, read-only FS |

## Exception record

For every rootful exception record:
- reason and affected component;
- why rootless was not possible;
- compensating controls;
- owner and approver;
- expiry/review date;
- migration/removal plan.
