# Compose Hardening

## Secure service baseline

```yaml
services:
  app:
    image: registry.example/app@sha256:...
    user: "10001:10001"
    read_only: true
    tmpfs:
      - /tmp:rw,noexec,nosuid,size=64m
    cap_drop: [ALL]
    security_opt:
      - no-new-privileges:true
    ports:
      - "127.0.0.1:8080:8080"
    environment:
      APP_ENV: production
    healthcheck:
      test: ["CMD", "wget", "-qO-", "http://localhost:8080/health"]
      interval: 30s
      timeout: 3s
      retries: 3
    deploy:
      resources:
        limits:
          cpus: "1.0"
          memory: 512M
```

## Rules

- No `privileged: true`, `network_mode: host`, `pid: host`, or Docker socket mounts.
- No secrets in `environment:` or committed `.env`; use secret files/manager.
- Pin images by digest; avoid `latest`.
- Use named networks; expose only required ports on loopback or internal network.
- Separate override files for dev/test; production defaults secure.
- Read-only root filesystem and explicit writable mounts.
- Set restart policy carefully; avoid hiding crash loops.

## Secrets

```yaml
secrets:
  db_password:
    file: ./secrets/db_password.txt  # not committed; CI injects
services:
  app:
    secrets: [db_password]
```

For real deployments, prefer external secret manager over local files.
