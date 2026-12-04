# Load Balancing

## L4 vs L7

| Layer | Use | Examples |
|---|---|---|
| L4 (TCP/UDP) | low latency, pass-through, non-HTTP protocols | NLB, HAProxy TCP, Envoy TCP |
| L7 (HTTP/gRPC) | routing by host/path/header, TLS termination, auth/WAF, retries | ALB, nginx, Envoy, Traefik |

## Core design

- **Algorithm:** round robin, least connections, EWMA/latency-aware, hash as needed.
- **Health checks:** active checks on meaningful endpoint; passive/outlier detection where supported.
- **Timeouts:** connect, read, write, idle, request header/body; set explicitly.
- **Draining:** remove from balancing, allow in-flight requests to complete.
- **Session affinity:** avoid unless required; prefer stateless services.
- **Capacity:** connection limits, autoscaling, cross-zone balancing.

## TLS

- Termination at edge for inspection/routing; re-encrypt to backend when required.
- Passthrough for end-to-end TLS where edge must not decrypt.
- mTLS for service/client identity.
- Automate cert issuance/rotation.

## Client identity

- Trust `X-Forwarded-For`/`X-Forwarded-Proto` only from trusted proxies.
- Use PROXY protocol where needed; configure both sides.
- Set/strip hop-by-hop headers safely.

## Reliability

- Retries only for safe/idempotent requests.
- Circuit breaking/outlier detection for unstable upstreams.
- Rate limits and body/header size limits.
- Separate health/readiness from liveness.
