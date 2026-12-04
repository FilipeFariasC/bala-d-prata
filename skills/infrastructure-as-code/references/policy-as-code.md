# Policy as Code for IaC

## Pipeline checks

```sh
# format/validate
tofu fmt -check
tofu validate

# lint
tflint --recursive

# security/misconfig
checkov -d .
trivy config .

# plan and policy on plan
tofu plan -out=tfplan
tofu show -json tfplan > plan.json
conftest test plan.json
```

## Policy examples

- Block public S3 buckets, open security groups, unencrypted storage.
- Require tags/owner/environment.
- Deny wildcard IAM actions/resources in production.
- Require KMS encryption, logging, backup settings.
- Detect risky destroys/replacements in plan.

## Governance

- Policies versioned in Git; tested with fixtures.
- Exceptions: owner, rationale, expiry, compensating control.
- Fail new critical/high findings; track baseline separately with expiry.
