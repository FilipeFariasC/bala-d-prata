# Nginx Design

## When to use

- Reverse proxy for HTTP/HTTPS services.
- L7 routing by host/path/header.
- TLS termination or passthrough (stream).
- Static asset serving/caching.
- Rate limiting and connection limiting.
- gRPC, WebSocket, SSE proxying.

Prefer a managed LB/ingress when operations, HA, or WAF/DDoS features are already provided.

## Config structure

```text
/etc/nginx/
  nginx.conf          # main/events/http, includes only
  conf.d/*.conf       # shared snippets (tls, headers, logging)
  sites-enabled/*.conf # server blocks
```

Rules:
- Keep `nginx.conf` minimal; compose with `include`.
- One upstream/server concern per file.
- Version-control config; template env-specific values.
- Validate before reload: `nginx -t` (do not run in production changes without explicit scope).

## Base settings

```nginx
worker_processes auto;
events { worker_connections 1024; }

http {
  sendfile on;
  tcp_nopush on;
  tcp_nodelay on;
  keepalive_timeout 65s;
  server_tokens off;
  client_max_body_size 10m;
  include /etc/nginx/conf.d/*.conf;
  include /etc/nginx/sites-enabled/*.conf;
}
```

## Reverse proxy

```nginx
upstream app {
  least_conn;
  server app1.internal:8080 max_fails=3 fail_timeout=10s;
  server app2.internal:8080 max_fails=3 fail_timeout=10s;
  keepalive 32;
}

server {
  listen 443 ssl http2;
  server_name api.example.com;

  ssl_certificate     /etc/nginx/certs/fullchain.pem;
  ssl_certificate_key /etc/nginx/certs/privkey.pem;

  location / {
    proxy_pass http://app;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_connect_timeout 5s;
    proxy_send_timeout 60s;
    proxy_read_timeout 60s;
  }
}
```

Notes:
- `proxy_pass` with URI replaces path; without URI preserves request URI. Be explicit.
- Set forwarding headers only at trusted edge.
- Use `keepalive` with `proxy_http_version 1.1` and `Connection ""` for upstream reuse.

## TLS

- Allow TLS 1.2/1.3 as policy requires; disable legacy protocols.
- Use strong cipher policy managed by platform/security baseline.
- Redirect HTTP to HTTPS.
- HSTS only when all subdomains/paths are ready (or scoped carefully).
- mTLS: `ssl_verify_client on;` + trusted CA; handle CRL/rotation.
- Protect key files (permissions, no secrets in repo).

## WebSocket / SSE / gRPC

WebSocket:
```nginx
location /ws {
  proxy_pass http://app;
  proxy_http_version 1.1;
  proxy_set_header Upgrade $http_upgrade;
  proxy_set_header Connection "upgrade";
  proxy_read_timeout 3600s;
}
```

SSE/streaming:
```nginx
location /events {
  proxy_pass http://app;
  proxy_buffering off;
  proxy_cache off;
  proxy_read_timeout 3600s;
}
```

gRPC:
```nginx
location /mypackage.Service/ {
  grpc_pass grpcs://grpc_backend;
  grpc_read_timeout 30s;
  grpc_send_timeout 30s;
}
```

## Caching

```nginx
proxy_cache_path /var/cache/nginx levels=1:2 keys_zone=app_cache:10m max_size=1g inactive=60m use_temp_path=off;
```

- Cache only safe/idempotent responses.
- Key must include relevant variance (`$scheme$host$request_uri` or more).
- Use `proxy_cache_valid`, `proxy_cache_bypass`, `proxy_no_cache`.
- Consider `stale-while-revalidate`/`stale-if-error` for resilience.
- Never cache personalized or sensitive responses without explicit controls.

## Rate limiting and connection limits

```nginx
limit_req_zone $binary_remote_addr zone=api_rps:10m rate=10r/s;
limit_conn_zone $binary_remote_addr zone=addr_conn:10m;

server {
  location /api/ {
    limit_req zone=api_rps burst=20 nodelay;
    limit_conn addr_conn 20;
  }
}
```

- Size zones for expected key cardinality.
- Return 429/503 as appropriate; log limit events.
- For multi-tenant, key by trusted tenant identity when available.

## Security

- `server_tokens off;`
- Restrict methods where appropriate.
- Set body/header/time limits.
- Add security headers at the right layer (avoid duplicates with app).
- Avoid `if` for security controls when `map`/`try_files`/dedicated locations are safer.
- Protect internal locations (`internal;`, allow/deny, auth).
- Do not expose status endpoints publicly.

## Observability

- Access log with request time, upstream time/status, upstream addr, cache status.
- Error log level appropriate (not debug in prod).
- Expose `stub_status` only on protected internal endpoint.
- Export metrics via nginx exporter/agent where used.

Example log fields: `$request_time $upstream_response_time $upstream_status $upstream_addr $upstream_cache_status`.

## Operations

- Test config: `nginx -t`.
- Reload gracefully: `nginx -s reload`.
- Drain upstreams before removing.
- Blue/green/canary via upstream weighting or traffic split (careful with state).
- Keep rollback config and certs available.

## Review checklist

- [ ] `nginx -t` passes in safe environment.
- [ ] Timeouts/body limits set.
- [ ] Forwarded headers set correctly at trusted edge.
- [ ] TLS modern and certs managed.
- [ ] Health checks/upstream failover configured.
- [ ] WebSocket/SSE/gRPC buffering/timeouts correct.
- [ ] Rate limits sized and tested.
- [ ] Logs include upstream timing/status.
- [ ] No secrets in config; status endpoint protected.
