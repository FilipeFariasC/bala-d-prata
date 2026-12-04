# MiniStack (Local AWS Emulation)

MiniStack is a free, open-source AWS emulator useful for local/offline
integration tests and IaC wiring. It is **not** a security control and **not**
proof of AWS security parity.

## When to use

- Local SDK integration tests (AWS CLI, boto3, SDKs).
- OpenTofu/Terraform/CDK/Pulumi provider wiring and module contract tests.
- CI jobs that need ephemeral AWS-like APIs without cloud credentials.
- Offline development where real AWS is unavailable.

## When not to use

Do not use MiniStack to prove:
- IAM, SCP, permission boundary, or Access Analyzer effectiveness.
- KMS cryptographic guarantees or SSE-KMS enforcement.
- VPC routing, security group/NACL behavior, or real network isolation.
- WAF managed-rule efficacy or edge protections.
- CloudTrail durability, delivery, or tamper resistance.
- Production parity for validation strictness, DNS, or side effects.

Official limitations (1.5.46) include: SigV4 checked only under `AUTH=true` and
not for root keys; lenient validation; some services metadata-only; stored-but-
not-dispatched integrations; real VPC networking impossible locally.

## Hardened baseline

MiniStack 1.5.46 creates a `ministack` user but runs as **root by default**.
Always override with `--user`.

```yaml
services:
  ministack:
    image: ministackorg/ministack:1.5.46@sha256:<digest>
    user: "1000:1000"             # match state volume owner
    read_only: true
    tmpfs:
      - /tmp:rw,noexec,nosuid,size=256m
    cap_drop: [ALL]
    security_opt:
      - no-new-privileges:true
    ports:
      - "127.0.0.1:4566:4566"     # host loopback only
    environment:
      BIND_HOST: "0.0.0.0"        # inside container for Docker port forwarding
      MINISTACK_HOST: localhost
      SERVICES: s3,sqs,sns,dynamodb,iam,sts,secretsmanager,ssm,cloudwatch,logs
      AUTH: "true"                # optional; root keys still bypass
      PERSIST_STATE: "0"
      S3_PERSIST: "0"
      LAMBDA_EXECUTOR: local
      LOG_LEVEL: INFO
    pids_limit: 256
    mem_limit: 512m
    cpus: 1.0
    restart: "no"
    healthcheck:
      test: ["CMD", "python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:4566/_ministack/health')"]
      interval: 10s
      timeout: 3s
      retries: 3
```

### Why `BIND_HOST=0.0.0.0` with loopback publish

Docker port forwarding reaches the container interface. Binding MiniStack to
`127.0.0.1` inside the container makes published ports unreachable. Publish to
`127.0.0.1` on the host instead. Do not use host networking.

## Guardrails

- **Non-root always.** Pass `--user`; ensure writable dirs/volumes are owned by
  that UID. Keep root filesystem read-only.
- **No Docker socket by default.** Mounting `/var/run/docker.sock` is
  root-equivalent. Features that need it (RDS/ECS/EKS/ElastiCache/Lambda docker
  executor/CodeBuild execution) are off unless explicitly required.
- **If socket required:** use rootless Docker/Podman socket or restricted socket
  proxy, dedicated network, ephemeral CI VM, no `--privileged`, and document the
  exception. Never mount host rootful socket into CI jobs.
- **Loopback only.** Admin endpoints (`/_ministack/reset`, `/_ministack/config`,
  `/_ministack/ses/messages`, etc.) are unauthenticated. Never publish on
  `0.0.0.0`.
- **Fake credentials only.** `AWS_ACCESS_KEY_ID=test`, `AWS_SECRET_ACCESS_KEY=test`
  or 12-digit account IDs. No real AWS keys, tokens, or production data.
- **`AUTH=true` is not real IAM.** Useful for exercising code paths; root keys
  bypass and validation is lenient.
- **Pin and scan.** Pin by digest; prefer slim image; scan with Trivy/Grype;
  generate SBOM; avoid `latest`.
- **Persistence off in CI.** `PERSIST_STATE=0`, `S3_PERSIST=0`; reset between
  tests via `POST /_ministack/reset`.
- **Limit surface.** Set `SERVICES` allowlist; disable SFTP, IoT, OpenSearch
  dataplane, CodeBuild execution, Docker-backed Lambda unless needed.
- **Resource limits.** Set memory/CPU/PIDs; real sidecars can exhaust host.
- **TLS caution.** `USE_SSL=1` uses self-signed certs; pin CA locally. Avoid
  permanent `/etc/hosts` overrides for Cognito emulation.

## CI pattern

```yaml
integration:emulated:
  stage: test
  script:
    - ./skills/cloud-security/scripts/run-ministack.sh
    - ./skills/cloud-security/scripts/verify-ministack.sh
    - export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1
    - export AWS_ENDPOINT_URL=http://127.0.0.1:4566
    - ./gradlew integrationTest
  after_script:
    - podman rm -f ministack || docker rm -f ministack || true
  timeout: 15m
```

Rules:
- No cloud OIDC credentials in this job.
- Reset between tests: `curl -X POST http://127.0.0.1:4566/_ministack/reset`.
- Keep a separate scheduled/manual sandbox-AWS job for IAM/SCP/KMS/WAF/network
  verification.

## OpenTofu pattern

```hcl
provider "aws" {
  region                      = "us-east-1"
  access_key                  = "000000000000"
  secret_key                  = "test"
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    s3             = "http://localhost:4566"
    iam            = "http://localhost:4566"
    sts            = "http://localhost:4566"
    secretsmanager = "http://localhost:4566"
    # add only services used by the module
  }
}
```

A successful MiniStack apply validates wiring, not real cloud security posture.

## Security claims checklist

| Claim | MiniStack proves | Real AWS needed |
|---|---:|---:|
| SDK endpoint wiring | Yes | No |
| Basic resource CRUD flow | Mostly | For parity |
| IAM policy correctness | No | Yes |
| SCP/permission boundary | No | Yes |
| KMS encryption behavior | No | Yes |
| Network isolation/WAF | No | Yes |
| CloudTrail audit durability | No | Yes |
