# Hybrid Connectivity

## Options

| Option | Use | Tradeoffs |
|---|---|---|
| Site-to-site VPN | fast setup, encrypted over internet | variable latency, bandwidth limits |
| Dedicated interconnect | stable latency/bandwidth, private path | cost, lead time, still needs routing/security design |
| SD-WAN overlay | multi-link management | vendor complexity, underlay still matters |

## Design

- Dual tunnels/links across failure domains.
- Dynamic routing (BGP) for failover where possible.
- Clear active/active or active/passive intent.
- Document failover, failback, and maintenance behavior.

## BGP over hybrid

- Filter prefixes in/out.
- Set local preference/AS-path for path selection.
- Max-prefix and route monitoring.
- Separate underlay and overlay reachability troubleshooting.

## MTU/MSS

- VPN/overlay overhead reduces effective MTU.
- Symptoms: large packets fail, small packets succeed, PMTUD blackholes.
- Fix: correct path MTU, MSS clamping (`TCPMSS`/proxy settings) where appropriate.

## Security

- Encrypt in transit (IPsec/MACsec/TLS as applicable).
- Restrict on-prem to cloud reachable prefixes.
- Log tunnel state, BGP state, and accepted routes.

## Checklist

- [ ] Redundant links/tunnels.
- [ ] BGP filters and max-prefix.
- [ ] MTU/MSS validated.
- [ ] Failover tested.
- [ ] Monitoring/alerts for tunnel/BGP down.
