# AWS Compute and Containers

Pick the runtime that matches the workload's shape and the team's operational
model. Container orchestration is a platform commitment, not just a launch type.

## EC2 and Auto Scaling

- Build golden AMIs with EC2 Image Builder; patch by replacing instances, not
  by long-lived configuration drift.
- Require IMDSv2 (`HttpTokens: required`); set hop limit deliberately for
  containers; never rely on IMDS for application secrets.
- Prefer SSM Session Manager over SSH; if SSH is required, use a controlled
  bastion/VPN and short-lived credentials.
- Encrypt EBS by default; use gp3 and size IOPS/throughput from measurement.
- Auto Scaling: mixed instance types/families, capacity-optimized allocation,
  warm pools for latency-sensitive scale-out, lifecycle hooks for draining.
- Use Spot for interruptible/stateless work with diversified capacity and
  graceful interruption handling; keep critical capacity on On-Demand.
- Graviton often improves price/performance; validate architecture, agents, and
  native dependencies first.

## ECS

- **Task role** grants application AWS permissions; **execution role** pulls
  images, writes logs, and injects secrets. Do not merge them.
- Fargate for low-ops, predictable services; EC2 capacity providers for cost
  control, specialized instances, or daemon-style agents.
- Use `awsvpc` networking, ALB target groups, health checks, and deployment
  circuit breaker with rollback.
- Service Connect for service-to-service discovery/mesh-lite; keep security
  groups and IAM scoped per service.
- Store images in ECR with scanning, immutable tags, and lifecycle policies.
- Configure log driver, stop timeout, and graceful shutdown; handle SIGTERM.

## EKS

- Use EKS Pod Identity for new workloads, or IRSA where required; scope trust to
  namespace and service account. The node role should not carry application
  permissions.
- Managed node groups for baseline; Karpenter for flexible, cost-aware
  provisioning; Fargate profiles for isolation/small workloads.
- Enable control-plane logs (api, audit, authenticator, controller, scheduler)
  to CloudWatch; ship application logs/traces separately.
- Pin add-on versions (VPC CNI, CoreDNS, kube-proxy, EBS CSI); plan upgrades and
  version skew. Test in a non-production cluster first.
- Use network policy and security groups for pods where supported; restrict
  IMDS access from pods; run non-root, read-only filesystems, and resource
  requests/limits.
- Separate system and application node pools; use taints/tolerations and
  priority classes.
- Details: `kubernetes`, `containers`.

## AWS Batch

- Managed compute environments with instance families, Spot/On-Demand, and
  allocation strategy; job queues for priority/fairness.
- Array jobs for parallel work; retries with attempt duration; checkpoint to S3
  for long jobs.
- Use job definitions with immutable image tags and least-privilege job roles.
- Monitor queue depth, runnable vs running jobs, and Spot interruptions.

## Images and supply chain

- Minimal base images, non-root user, pinned digests, reproducible builds.
- Scan images (ECR/Inspector/Trivy) and sign/verify where required.
- Separate build and runtime identities; no long-lived registry credentials.
- Patch base images and language runtimes on a defined cadence; rebuild rather
  than mutate running hosts.

## Observability

- Host/container metrics: CPU, memory, disk, network, throttling, restarts.
- Application: structured logs, traces, error rate, latency percentiles,
  saturation, queue depth.
- Use CloudWatch Container Insights or managed Prometheus/Grafana where already
  standard; avoid duplicate agents and unbounded log ingestion.
- Alarm on deployment failure, unhealthy targets, OOM kills, and prolonged
  pending pods/tasks.

## Failure modes

| Symptom | Check |
|---|---|
| ECS task exits immediately | task definition command, secrets, IAM, image arch |
| ECS service unstable | health check, CPU/memory, ALB timeout, circuit breaker |
| EKS pod pending | node capacity, taints/tolerations, resource requests, subnet IPs |
| EKS pod cannot assume role | Pod Identity/IRSA trust, service account, OIDC provider |
| EC2 instance fails status checks | host/network, console output, EBS, AMI |
| intermittent 5xx during deploy | deregistration delay, readiness, connection draining |
| high cost, low utilization | instance family, bin-packing, over-requested resources |

## Anti-patterns

- SSH + pet instances with manual patching.
- Shared node/task role with broad account permissions.
- Mutable `latest` tags in production.
- Running stateful databases on Kubernetes without an operator and tested backup.
- One giant ECS service/cluster for unrelated workloads.
- Ignoring Spot interruption handling.
- No resource requests/limits, leading to noisy-neighbor eviction.

## Checklist

- [ ] Runtime choice matches workload and team operations.
- [ ] IMDSv2, SSM, encrypted volumes, minimal AMIs.
- [ ] Task/pod roles scoped; node roles not used for app access.
- [ ] Image scanning, signing, immutable tags, lifecycle.
- [ ] Health checks, draining, rollback, deployment alarms.
- [ ] Resource requests/limits and autoscaling policies set.
- [ ] Logs, metrics, traces, and ownership defined.
- [ ] Patch/upgrade cadence and version-skew plan documented.
