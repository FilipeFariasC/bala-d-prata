# Compute: Droplets

Guidance for sizing, securing, and operating DigitalOcean Droplets and autoscale
pools. For managed containers, prefer `references/app-platform.md` or
`references/kubernetes-doks.md`.

## When to use Droplets

Use Droplets when you need host-level control, custom daemons, non-container
runtimes, special kernels or networking, GPU workloads, or a migration path from
another VM provider. Do not use them merely to avoid learning App Platform or
DOKS; self-managed hosts transfer patching, hardening, and availability work to
your team.

## Plan families

| Family | Characteristics | Good fit | Watch |
|---|---|---|---|
| Shared CPU | burstable vCPU, lower cost | small web/API, dev/test, batch | sustained CPU causes steal |
| Dedicated CPU | reserved vCPU | latency-sensitive APIs, workers | higher cost per core |
| General purpose | balanced CPU/RAM | typical services | verify headroom |
| Memory optimized | high RAM per vCPU | caches, in-memory analytics | cost, GC behavior |
| CPU optimized | high vCPU per RAM | compute-heavy batch | memory pressure |
| GPU | attached GPU | inference, training, rendering | quota, drivers, idle cost |

- Choose by measured CPU, memory, disk, and network needs, not by habit.
- Leave headroom for bursts, deploys, and failure of one instance.
- Prefer more small instances behind a load balancer over one large instance
  when the workload is stateless and the availability target is meaningful.
- Check regional availability and current plan catalog before committing; plan
  names and sizes change.

## Sizing method

1. Measure or estimate steady-state CPU, memory, disk IOPS, and bandwidth.
2. Add 30-50% headroom for normal peaks; more for deploy or batch spikes.
3. Model the loss of one instance: can the remainder carry traffic?
4. Validate with a load test that resembles production traffic.
5. Revisit after launch using monitoring data; resize deliberately.

Disk and bandwidth limits matter. A CPU-idle workload can still fail on disk
throughput, inode exhaustion, or network transfer.

## Images and bootstrap

- Prefer maintained base images and a reproducible build pipeline.
- Use cloud-init for first-boot configuration only: users, packages, SSH keys,
  and a call to your configuration management or image build.
- Never put long-lived secrets, private keys, or tokens in user data; user data
  is readable from the instance metadata service and may appear in logs.
- Bake golden images for slow, repeatable installs; patch them on a schedule.
- Pin package versions and verify checksums/signatures where the ecosystem
  supports it.
- Keep a break-glass access path that is audited and tested.

## Networking

- Place every Droplet in the intended VPC. Use private IPv4 addresses for
  service-to-service traffic; public IPv4 is for controlled ingress or egress.
- Attach Cloud Firewalls at creation. Default deny inbound; allow SSH only from
  a bastion, VPN, or explicit trusted CIDR.
- Use a NAT Gateway or controlled egress proxy for private workloads that need
  outbound internet; do not assign public IPs just to fetch packages.
- Use Reserved IPs for stable public addresses that survive Droplet
  replacement; do not build DNS on ephemeral public addresses.
- For private DNS, configure the VPC-local resolver or your own forwarding
  design; do not hardcode public resolvers.
- Document every listening port and its exposure.

## Storage

- Local disk is tied to the Droplet lifecycle. Do not store durable data there.
- Volumes are network block storage; attach for single-writer filesystems and
  snapshot before risky changes.
- Spaces is object storage, not a mounted filesystem. Use it for assets, backup
  artifacts, and shared content.
- NFS provides shared POSIX storage where supported; test latency and behavior
  when the mount disappears.
- Encrypt sensitive data at the application or volume layer in addition to
  platform encryption, and manage keys outside the host.

## Backups and recovery

- Enable Droplet backups for a platform-managed recovery point, and understand
  its schedule and retention before relying on it.
- Take snapshots before major upgrades and before replacing a host.
- Copy critical backups to a separate account, region, or bucket; a snapshot in
  the same account is not protection against account compromise.
- Test restore into an isolated VPC and record the time to recover.
- Define RTO/RPO; a backup schedule that cannot meet them is theater.
- Back up application configuration and secrets through their own controlled
  processes, not by imaging a running host.

## Autoscale pools

Droplet autoscale pools manage a group of identical Droplets behind a load
balancer.

- Use only for stateless, horizontally scalable workloads with external state.
- Set minimum and maximum sizes deliberately; the maximum is a cost and
  dependency-protection control.
- Choose scaling metrics that reflect the bottleneck (CPU or memory as
  supported), and tune cooldowns to avoid flapping.
- Ensure new instances can bootstrap without manual steps and can serve traffic
  before health checks pass.
- Drain connections on scale-in; do not terminate instances with in-flight
  requests.
- Monitor pool size, scaling events, and failed boots. A pool stuck at maximum
  is an incident.

## Hardening checklist

- [ ] Minimal image, current patches, and an automated patch schedule.
- [ ] SSH keys only; no password root login; no shared human accounts.
- [ ] Cloud Firewall default deny; only required ports and sources.
- [ ] No public admin ports; management through bastion, VPN, or private path.
- [ ] Host intrusion detection, file integrity, and log shipping enabled.
- [ ] Time synchronization and DNS configuration verified.
- [ ] Unused services and packages removed.
- [ ] Disk, memory, and process alerts configured.
- [ ] Secrets delivered at runtime, not baked into images or user data.
- [ ] Backup and restore tested; snapshot retention documented.

## GPU Droplets

- Confirm GPU model, driver/CUDA compatibility, and regional availability.
- Automate driver and container toolkit installation; pin versions.
- Track utilization and idle time; GPUs are expensive when unused.
- Isolate workloads and restrict network access; GPU hosts often hold sensitive
  models and data.
- Use queueing and autoscaling only if startup time and cost models support it.

## Terraform/OpenTofu resources

Typical resources: `digitalocean_droplet`, `digitalocean_volume`,
`digitalocean_volume_attachment`, `digitalocean_reserved_ip`,
`digitalocean_reserved_ip_assignment`, `digitalocean_firewall`,
`digitalocean_droplet_autoscale`, and `digitalocean_tag`.

- Pin the provider and keep state remote.
- Use `lifecycle` protections for stateful hosts where replacement is dangerous.
- Do not embed secrets in `user_data`; reference a secret manager or bootstrap
  identity.
- Review plans for unexpected replacement and public IP changes.

## Anti-patterns

- Pet hosts configured by hand with no reproducible build.
- Public SSH or database ports open to the world.
- Durable data on local disk with no backup.
- One large Droplet described as highly available.
- Autoscaling stateful workloads without shared state or draining.
- Public IPs on every host because private networking was skipped.
- Secrets in cloud-init, images, or environment files committed to Git.
- Snapshots as the only backup, never restored.
- Ignoring disk and network limits when sizing.

## Review checklist

- [ ] Workload fits a Droplet and the family/size is justified by measurement.
- [ ] VPC placement, private DNS, and egress path are correct.
- [ ] Firewall is default deny and management access is restricted.
- [ ] Patching, image builds, and break-glass access are documented.
- [ ] Durable data is on Volumes, NFS, Spaces, or a managed database.
- [ ] Backups, snapshots, off-account copies, and restore tests exist.
- [ ] Autoscale pool is stateless, bounded, and drains on scale-in.
- [ ] Monitoring covers CPU, memory, disk, network, and process health.
- [ ] State and bootstrap do not contain secrets.
- [ ] Cost includes idle capacity and orphaned volumes/snapshots.

## Related guidance

- `references/networking-vpc.md` for VPC, firewalls, and NAT.
- `references/volumes-nfs.md` for block and shared storage.
- `references/observability.md` for host and service signals.
- `cloud-security` and `containers` for hardening and image practice.
