# CI OIDC for IaC

## Pattern

Use GitLab CI `id_tokens` to assume short-lived cloud role. No static AWS keys.

```yaml
plan:
  image: ghcr.io/opentofu/opentofu:1.8.0
  id_tokens:
    AWS_ID_TOKEN:
      aud: https://gitlab.com
  script:
    - export AWS_ROLE_ARN=$AWS_PLAN_ROLE_ARN
    - export AWS_WEB_IDENTITY_TOKEN_FILE=$CI_JOB_JWT_FILE  # or write token
    - tofu init -input=false
    - tofu plan -input=false
```

Implementation details vary by cloud/provider; validate exact GitLab/AWS OIDC setup.

## Trust policy

- Bind to GitLab issuer, project, namespace, branch/tag, environment.
- Separate plan role (read-only where possible) from apply role.
- Production apply role only usable by protected environment.

## Runner

- Non-root, ephemeral runner.
- Pin tool images by digest.
- No secrets in plan artifacts; treat plan output as sensitive.
