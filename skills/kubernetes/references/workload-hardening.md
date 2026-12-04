# Workload Hardening

## Pod security baseline

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: app
spec:
  automountServiceAccountToken: false
  securityContext:
    runAsNonRoot: true
    seccompProfile: { type: RuntimeDefault }
  containers:
    - name: app
      image: registry.example/app@sha256:...
      securityContext:
        allowPrivilegeEscalation: false
        readOnlyRootFilesystem: true
        runAsUser: 10001
        runAsGroup: 10001
        capabilities: { drop: ["ALL"] }
      resources:
        requests: { cpu: 100m, memory: 128Mi }
        limits: { cpu: 500m, memory: 512Mi }
      volumeMounts:
        - name: tmp
          mountPath: /tmp
  volumes:
    - name: tmp
      emptyDir: {}
```

## Rules

- Pod Security Standards `restricted` by default.
- No privileged, hostNetwork/PID/IPC, hostPath, Docker socket.
- Probes: startup/readiness/liveness; graceful termination; `terminationGracePeriodSeconds`.
- Pin images by digest; pull from trusted registries; verify signatures in admission.
- Config in ConfigMaps/env; secrets via external secret manager/CSI.
- Set PodDisruptionBudget, anti-affinity/topology spread for critical apps.
- Avoid mutable tags, `latest`, and implicit default service account.
