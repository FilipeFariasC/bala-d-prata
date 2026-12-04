# Kubernetes Incident Triage

Read-only first. Avoid `delete`, `apply`, `patch`, `scale`, `drain`, `cordon`, `rollout restart`, `exec` (exec may mutate) without explicit authorization.

## Triage order

1. Scope: namespace, deployment/service, cluster, region.
2. `kubectl get events --sort-by=.lastTimestamp -n <ns>`
3. `kubectl get pods -n <ns> -o wide`
4. `kubectl describe pod/node/...`
5. `kubectl logs <pod> -c <c> --since=30m --previous`
6. `kubectl top pods/nodes` (if metrics-server available)

## Pod states

| State | Checks |
|---|---|
| Pending | scheduling, requests/limits, taints/tolerations, affinity, PVC, quota |
| ImagePullBackOff | image name/tag/digest, registry auth, DNS/network, pull secrets |
| CrashLoopBackOff | logs previous, exit code, command/args, env/config, probes, OOM |
| OOMKilled | memory limit/request, app heap, container cgroup, node pressure |
| NotReady/Unhealthy | readiness/liveness/startup probes, dependency health, timeout |
| Evicted | node pressure, ephemeral storage, priority |

## Node/control plane

- `kubectl get nodes`, `kubectl describe node`
- Conditions: Ready, MemoryPressure, DiskPressure, PIDPressure, NetworkUnavailable.
- Check kubelet/cloud provider/node pool events, autoscaler activity.

## Networking / service path

- Service/endpoints: `kubectl get svc,ep -n <ns>`
- DNS: CoreDNS logs/events, service name resolution.
- Ingress/Gateway/LB: controller logs, backend health, TLS/cert, 5xx.
- CNI/NetworkPolicy: dropped traffic, policy changes.

## Storage

- PVC/PV status, StorageClass, attach/mount errors, node affinity.
- Check CSI driver/controller events.