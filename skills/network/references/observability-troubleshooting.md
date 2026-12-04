# Observability and Troubleshooting

## Signals

- Flow logs: accepted/rejected traffic, bytes, ports, source/dest.
- DNS logs: query, response, resolver, NXDOMAIN/SERVFAIL.
- Load balancer logs: status, latency, upstream, TLS version, client IP.
- Firewall logs: rule hits/denies.
- Metrics: bandwidth, PPS, drops, latency, errors, NAT ports, conntrack.

## Structured troubleshooting

1. Define symptom and scope (who, where, when, % impacted).
2. Check recent changes (routes, SGs, DNS, certs, deploys).
3. Isolate layer: DNS -> connect/TLS -> route -> firewall -> LB -> app -> dependency.
4. Capture evidence on both sides.
5. Change one variable; verify.
6. Document root cause, fix, rollback, and monitoring.

## Useful commands (read-only)

```sh
ip addr; ip route; ip -6 route
ss -lntup
dig +short name
dig +trace name
curl -vk https://host/path
traceroute host
mtr -rw host
tcpdump -ni iface host X and port Y
```

Use `tcpdump` only with explicit scope and sensitive-data awareness.

## Common failures

| Symptom | Likely causes |
|---|---|
| DNS fails | bad record, delegation, resolver path, stale cache |
| Connect timeout | route/SG/NACL/firewall, no listener |
| TLS error | cert/SNI/chain/expiry/protocol mismatch |
| 502/503/504 | upstream unhealthy, timeout, bad proxy config |
| Asymmetric loss | return route mismatch, stateful firewall path |
| MTU issue | tunnel overhead, PMTUD blocked |
