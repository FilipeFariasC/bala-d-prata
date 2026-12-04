# Networking

## Layers

Check from client to server: DNS -> TCP/TLS -> HTTP/app -> upstream dependencies.

## DNS

- `dig +short name`, `dig name`, `resolvectl status`/`cat /etc/resolv.conf`
- Check NXDOMAIN, stale records, TTL, wrong resolver, split-horizon, Route53/Cloud DNS health.

## Connectivity / routing

- `ip a`, `ip r`, `ss -lntup`, `ss -s`
- `curl -v`, `nc -vz host port` (if available), `traceroute`/`mtr`
- Check firewall/security groups/NACLs, NAT, route tables, MTU, asymmetric routing.

## TCP/TLS/HTTP

- `curl -vk https://host` (careful with secrets), `openssl s_client -connect host:443 -servername host`
- Check cert expiry, SNI, cipher/protocol mismatch, TLS handshake timeout.
- HTTP: status codes, latency, resets, 502/503/504 from LB/upstream.

## Load balancers / proxies

- Check target health, connection limits, timeouts, 5xx rates, TLS policy, backend registration.
- Correlate LB logs with app logs.

## Packet capture

- `tcpdump` can capture sensitive data and add load. Scope by host/port/interface, limit duration/size, get authorization, redact.

## Common causes

- DNS change/expiry, cert expiry, security group rule change, conntrack exhaustion, port exhaustion, MTU/PMTUD issue, dependency timeout, retry storm.