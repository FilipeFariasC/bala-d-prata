# DNS

Guidance for authoritative DNS on DigitalOcean, record design, cutovers, and
troubleshooting. For load balancer listeners, see
`references/load-balancers-dns.md`.

## Zones and delegation

- A domain added to DigitalOcean uses DigitalOcean nameservers. Delegation at the
  registrar must match the nameservers shown in the control panel.
- Keep the registrar account, DNS account, and billing ownership documented. A
  domain is production infrastructure even when it costs little.
- Decide whether DigitalOcean is authoritative for the whole zone or only a
  subdomain delegated from another provider. Mixed authority is a common source
  of "propagation" confusion.
- Do not run the same zone authoritatively in two providers unless you have a
  deliberate, tested split-horizon or migration design.
- Record the zone owner, environment, and purpose. Avoid personal accounts for
  shared domains.

## Supported records

DigitalOcean DNS supports common record types including A, AAAA, CAA, CNAME, MX,
NS, PTR, TXT, and SRV.

- **A/AAAA:** host to IPv4/IPv6. Use reserved IPs or load balancer addresses, not
  ephemeral Droplet public IPs.
- **CNAME:** alias to another name. Do not use at the apex unless the provider's
  flattening/alias behavior is verified.
- **MX:** mail routing with priority. Keep SPF, DKIM, and DMARC TXT records
  consistent with the mail provider.
- **TXT:** verification, SPF, DKIM, DMARC, and other tokens. Watch the 255-character
  string limit and provider-specific chunking.
- **CAA:** restrict which certificate authorities may issue certificates. A
  missing or wrong CAA record can block managed certificate issuance.
- **SRV:** service discovery for protocols that require it.
- **PTR:** reverse DNS is generally managed by the IP owner; do not assume you
  can set it for arbitrary addresses.

## TTL and caching

- TTL is a tradeoff: low values enable faster cutovers but increase query volume
  and resolver load; high values reduce load but slow changes.
- Lower TTLs at least one old-TTL period before a planned cutover. Changing the
  TTL and the record at the same time does not bypass caches.
- Respect negative caching (NXDOMAIN/NODATA). A missing record can be cached for
  the SOA negative TTL.
- Do not use extremely low TTLs permanently without a reason; they do not make
  an unstable architecture stable.
- After a cutover, verify resolution from multiple networks and resolvers before
  restoring the normal TTL.

## Naming and record hygiene

- Use descriptive names and consistent environment prefixes.
- Avoid wildcard records unless you understand the blast radius; a wildcard can
  silently route forgotten subdomains.
- Remove dangling CNAMEs and records pointing at deleted resources. They are a
  subdomain-takeover risk.
- Keep one source of truth. If records are managed in Terraform/OpenTofu, do not
  edit them manually in the console.
- Document records that are intentionally unmanaged (for example, provider
  verification records) and who owns them.
- Review records periodically for stale hosts, old vendors, and abandoned
  environments.

## Cutovers and migrations

1. Inventory current records, TTLs, and consumers.
2. Lower TTLs before the change window.
3. Prepare the target and verify it independently (TLS, health, data).
4. Change records in one controlled apply.
5. Verify from multiple resolvers and networks.
6. Monitor errors and latency through at least one old-TTL period.
7. Restore normal TTLs and document the new state.
8. Keep the old target available for rollback until the window closes.

For mail, coordinate MX and SPF/DKIM/DMARC changes with the mail provider; a
partial change can route mail incorrectly or cause rejection.

## TLS and certificate DNS

- Managed certificates often use DNS validation. The validation record must be
  present and resolvable from the public internet.
- CAA records must allow the issuing CA. If you restrict CAA, include every CA
  you actually use, including the one behind managed certificates.
- Wildcard certificates require DNS-01 validation and a DNS provider that
  supports the required record. A wildcard does not cover multiple label levels.
- A certificate stuck in "pending" is usually a delegation, CAA, or validation
  record problem, not a load balancer problem.

## Troubleshooting

- Use `dig`/`drill` against the authoritative nameserver and a public resolver.
  Compare answers; do not rely on browser cache.
- Check delegation with `dig NS <zone>` and `dig +trace` where available.
- Check the exact record name and trailing dot behavior; `www` and `www.` differ
  in some tools.
- Verify the record type and value, including quoted TXT strings.
- Check TTL and the time since the last change; cached answers may be expected.
- For private names, test from the actual VPC workload and the VPC-local
  resolver, not from your laptop.
- For mail, check MX priority, SPF lookup limits, DKIM selector, and DMARC policy.
- Record the resolver, timestamp, and answer in the incident notes.

## IaC and drift

- Manage zones and records with `digitalocean_domain` and
  `digitalocean_record` or the equivalent current resources.
- Pin the provider, keep state remote, and avoid sharing a zone between
  independent state files without a clear ownership split.
- Review plans for record deletion, TTL changes, and replacement.
- Import existing records before managing them; a careless apply can delete
  verification or mail records.
- Do not store private keys or sensitive tokens in TXT records.
- Alert on unexpected record changes if the provider/API supports audit
  integration.

## Anti-patterns

- Apex CNAME without verified flattening/alias support.
- Pointing DNS at ephemeral Droplet IPs instead of a reserved IP or load balancer.
- Changing TTL and target simultaneously during a cutover.
- Dangling records to deleted resources.
- Wildcards used to avoid naming discipline.
- CAA records that block the managed certificate authority.
- Editing production DNS in the console while IaC owns the zone.
- Assuming private VPC names resolve from the public internet (or vice versa).
- No record ownership or periodic review.

## Review checklist

- [ ] Registrar delegation matches DigitalOcean nameservers.
- [ ] Zone ownership and source of truth are documented.
- [ ] Records point at stable targets (reserved IP, load balancer, managed host).
- [ ] TTLs match change frequency and cutover plans.
- [ ] CAA, MX, SPF, DKIM, and DMARC are consistent with providers.
- [ ] No dangling records or unnecessary wildcards.
- [ ] Managed certificate validation records are present and resolvable.
- [ ] Private DNS resolution is tested from the actual VPC workload.
- [ ] Cutover and rollback steps are documented and rehearsed.
- [ ] IaC owns the records; drift is detected.

## Related guidance

- `references/load-balancers-dns.md` for load balancer and certificate paths.
- `references/networking-vpc.md` for private DNS and resolver configuration.
- `network/references/dns.md` for provider-neutral DNS design.
- `references/troubleshooting.md` for systematic connectivity diagnosis.
