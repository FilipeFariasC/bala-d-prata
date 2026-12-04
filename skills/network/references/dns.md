# DNS

## Zone design

- Separate public and private zones.
- Split-horizon: same name resolves differently internally/externally when required.
- Delegate subzones clearly; document authoritative servers.

## Records

- Keep records minimal and owned.
- Avoid dangling CNAME/A to decommissioned targets (takeover risk).
- Use CNAME for aliases where appropriate; apex requires A/AAAA/ALIAS/ANAME per provider.
- TXT/SPF/DKIM/DMARC/CAA as required by domain policy.

## TTL strategy

- Stable records: higher TTL (cache efficiency).
- Before migration/cutover: lower TTL in advance, cut over, verify, then raise.
- Failover records: TTL aligned with health-check interval and RTO.

## DNSSEC

- Enable where supported; manage DS/key rollover.
- Monitor signature expiry/validation failures.

## Health-checked failover

- Health check endpoint must represent service readiness.
- Test failover and failback.
- Avoid flapping with sane thresholds.

## Troubleshooting

```sh
dig +short example.com A
dig +trace example.com
dig @resolver example.com AAAA
```

Check: delegation, NXDOMAIN/SERVFAIL, stale cache, split-horizon path, CNAME chain, resolver used.
