#!/bin/sh
# Detect DigitalOcean architecture, IaC, SDK, service, and risk signals.
# Read-only: no network, no credentials, no installs, no file changes.
# Usage: detect-digitalocean-stack.sh [directory]

set -eu

usage() {
  printf 'Usage: %s [directory]\n' "$0" >&2
  printf 'Read-only inventory of on-disk DigitalOcean signals. Default directory: .\n' >&2
  exit 2
}

[ "$#" -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { printf 'Error: not a directory: %s\n' "$root" >&2; exit 2; }
cd "$root" || { printf 'Error: cannot enter: %s\n' "$root" >&2; exit 2; }

# Shared exclusions. Documentation is excluded so prose examples are not
# mistaken for deployed configuration. Secret values are never printed.
scan_files() {
  pattern=$1
  grep -RInE \
    --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=vendor \
    --exclude-dir=dist --exclude-dir=build --exclude-dir=.venv \
    --exclude-dir=.terraform --exclude-dir=coverage --exclude-dir=.idea \
    --exclude='*.md' --exclude='*.rst' --exclude='README*' \
    --exclude='*.example' --exclude='*.sample' --exclude='*.template' \
    -- "$pattern" . 2>/dev/null || true
}

count_matches() {
  scan_files "$1" | wc -l | tr -d '[:space:]'
}

report_signal() {
  label=$1
  count=$(count_matches "$2")
  if [ "$count" -ne 0 ]; then
    printf 'signal: %s=%s\n' "$label" "$count"
    DO_SIGNAL=1
  fi
}

report_risk() {
  label=$1
  count=$(count_matches "$2")
  if [ "$count" -ne 0 ]; then
    printf 'risk_signal: %s=%s\n' "$label" "$count"
  fi
}

report_secret() {
  label=$1
  pattern=$2
  files=$(grep -RIlE \
    --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=vendor \
    --exclude-dir=dist --exclude-dir=build --exclude-dir=.venv \
    --exclude-dir=.terraform --exclude-dir=coverage --exclude-dir=.idea \
    --exclude='*.md' --exclude='*.rst' --exclude='README*' \
    --exclude='*.example' --exclude='*.sample' --exclude='*.template' \
    -- "$pattern" . 2>/dev/null || true)
  count=$(printf '%s\n' "$files" | grep -c . 2>/dev/null || true)
  if [ "$count" -gt 0 ]; then
    printf 'secret_signal: %s files=%s\n' "$label" "$count"
    printf '%s\n' "$files" | grep . | head -n 5 | sed 's/^/  file: /'
  fi
}

DO_SIGNAL=0

printf '== digitalocean stack ==\n'

printf '== project ==\n'
[ -f package.json ] && printf 'ecosystem: node\n'
[ -f go.mod ] && printf 'ecosystem: go\n'
if [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ]; then
  printf 'ecosystem: python\n'
fi
[ -f Gemfile ] && printf 'ecosystem: ruby\n'
[ -f composer.json ] && printf 'ecosystem: php\n'
[ -f pom.xml ] || [ -f build.gradle ] && printf 'ecosystem: java\n'
if [ -f Dockerfile ] || [ -f Containerfile ]; then
  printf 'container: dockerfile\n'
fi
if [ -f docker-compose.yml ] || [ -f docker-compose.yaml ] || [ -f compose.yaml ]; then
  printf 'container: compose\n'
fi
[ -d .github/workflows ] && printf 'ci: github-actions\n'
[ -f .gitlab-ci.yml ] && printf 'ci: gitlab\n'
[ -f Jenkinsfile ] && printf 'ci: jenkins\n'

printf '== iac ==\n'
if [ -f .terraform.lock.hcl ]; then
  printf 'iac: terraform-lock\n'
fi
if find . -maxdepth 2 -type f -name '*.tf' ! -path './.terraform/*' 2>/dev/null | grep -q .; then
  printf 'iac: terraform\n'
fi
[ -d terraform ] && printf 'iac: terraform-dir\n'
[ -f terragrunt.hcl ] && printf 'iac: terragrunt\n'
[ -f Pulumi.yaml ] && printf 'iac: pulumi\n'
if [ -f Chart.yaml ] || [ -d charts ] || [ -d helm ]; then
  printf 'iac: helm\n'
fi
if [ -d k8s ] || [ -d kubernetes ] || [ -d manifests ]; then
  printf 'iac: kubernetes-manifests\n'
fi

report_signal "iac:digitalocean-provider" 'digitalocean/digitalocean|provider[[:space:]]+"digitalocean"'
report_signal "resource:droplet" 'digitalocean_droplet'
report_signal "resource:droplet-autoscale" 'digitalocean_droplet_autoscale'
report_signal "resource:kubernetes-cluster" 'digitalocean_kubernetes_cluster'
report_signal "resource:kubernetes-node-pool" 'digitalocean_kubernetes_node_pool'
report_signal "resource:app" 'digitalocean_app'
report_signal "resource:database-cluster" 'digitalocean_database_cluster'
report_signal "resource:database-pool" 'digitalocean_database_connection_pool'
report_signal "resource:spaces-bucket" 'digitalocean_spaces_bucket'
report_signal "resource:vpc" 'digitalocean_vpc'
report_signal "resource:firewall" 'digitalocean_firewall'
report_signal "resource:load-balancer" 'digitalocean_loadbalancer'
report_signal "resource:domain-record" 'digitalocean_domain|digitalocean_record'
report_signal "resource:container-registry" 'digitalocean_container_registry'
report_signal "resource:volume" 'digitalocean_volume'
report_signal "resource:reserved-ip" 'digitalocean_reserved_ip'

printf '== app platform ==\n'
app_files=$(find . -maxdepth 4 -type f \
  \( -name 'app.yaml' -o -name 'app.yml' -o -name '*app-spec*.yaml' -o -name '*app-spec*.yml' \) \
  ! -path '*/node_modules/*' ! -path '*/.git/*' ! -path '*/vendor/*' 2>/dev/null || true)
if [ -n "$app_files" ]; then
  printf 'inventory: app_spec_files=%s\n' "$(printf '%s\n' "$app_files" | grep -c .)"
  printf '%s\n' "$app_files" | head -n 5 | sed 's/^/  file: /'
fi
report_signal "app-platform:static-site" 'static_sites:'
report_signal "app-platform:worker" 'workers:'
report_signal "app-platform:job" 'jobs:'
report_signal "app-platform:function" 'functions:'
report_signal "app-platform:health-check" 'health_check:'
report_signal "app-platform:autoscaling" 'autoscaling:'
report_signal "app-platform:vpc" '^[[:space:]]*vpc:'
report_signal "app-platform:env-scope" 'RUN_AND_BUILD_TIME|BUILD_TIME|RUN_TIME'
report_signal "app-platform:dedicated-egress" 'dedicated_egress|egress_ips'

printf '== kubernetes ==\n'
report_signal "k8s:deployment" 'kind:[[:space:]]*Deployment'
report_signal "k8s:statefulset" 'kind:[[:space:]]*StatefulSet'
report_signal "k8s:daemonset" 'kind:[[:space:]]*DaemonSet'
report_signal "k8s:ingress" 'kind:[[:space:]]*Ingress'
report_signal "k8s:network-policy" 'kind:[[:space:]]*NetworkPolicy'
report_signal "k8s:load-balancer-service" 'type:[[:space:]]*LoadBalancer'
report_signal "doks:load-balancer-annotation" 'do-loadbalancer'
report_signal "doks:isolated-workers" 'isolated_workers'
report_signal "doks:nfs-csi" 'nfs[.]csi|nfs-server|nfsStorageClass'
report_signal "doks:secrets-store" 'secrets-store|SecretProviderClass'

printf '== digitalocean services and sdks ==\n'
report_signal "sdk:godo" 'github[.]com/digitalocean/godo'
report_signal "sdk:pydo" 'pydo|python-digitalocean'
report_signal "cli:doctl" 'doctl'
report_signal "api:digitalocean" 'api[.]digitalocean[.]com'
report_signal "registry:digitalocean" 'registry[.]digitalocean[.]com'
report_signal "spaces:endpoint" 'digitaloceanspaces[.]com'
report_signal "spaces:config" 'SPACES_ACCESS_KEY_ID|SPACES_SECRET_ACCESS_KEY|SPACES_ENDPOINT|SPACES_REGION'
report_signal "database:endpoint" 'db[.]ondigitalocean[.]com'
report_signal "kubernetes:endpoint" 'k8s[.]ondigitalocean[.]com'
report_signal "token:environment" 'DIGITALOCEAN_TOKEN|DIGITALOCEAN_ACCESS_TOKEN'
report_signal "nat:gateway" 'nat_gateway|nat-gateway|NAT Gateway'
report_signal "database:pgbouncer" 'pgbouncer|connection_pool|connection pool'

printf '== risk signals ==\n'
report_risk "broad-cidr" '0[.]0[.]0[.]0/0|::/0'
report_risk "tls-verification-disabled" 'sslmode=disable|rejectUnauthorized:[[:space:]]*false|InsecureSkipVerify:[[:space:]]*true|verify[[:space:]]*=[[:space:]]*False|verify_ssl[[:space:]]*=[[:space:]]*[Ff]alse'
report_risk "privileged-container" 'privileged:[[:space:]]*true|hostNetwork:[[:space:]]*true|hostPath:'
report_risk "public-bucket-policy" 'public-read|public-read-write|Principal["'"'"']?[[:space:]]*:[[:space:]]*["'"'"']\*'
report_risk "mutable-image-tag" 'image:[[:space:]]*[^[:space:]]*:latest'
report_risk "force-destroy" 'force_destroy[[:space:]]*=[[:space:]]*true'
report_risk "database-public" 'publicly_accessible[[:space:]]*=[[:space:]]*true'

report_secret "private-key" '\-\-\-\-\-BEGIN[[:space:]]+(RSA[[:space:]]+|EC[[:space:]]+|OPENSSH[[:space:]]+)?PRIVATE KEY\-\-\-\-\-'
report_secret "digitalocean-token" 'dop_v1_[A-Za-z0-9]{32,}'
report_secret "aws-access-key" 'AKIA[0-9A-Z]{16}'
report_secret "github-or-gitlab-token" 'ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|glpat-[A-Za-z0-9_-]{20,}'
report_secret "credential-assignment" '(DIGITALOCEAN_TOKEN|DIGITALOCEAN_ACCESS_TOKEN|SPACES_SECRET_ACCESS_KEY|SPACES_ACCESS_KEY_ID|PGPASSWORD|DATABASE_URL)[[:space:]]*=[[:space:]]*[^$<{[:space:]]'

if find . -maxdepth 3 -type f -name '*.tfstate' ! -path '*/.terraform/*' 2>/dev/null | grep -q .; then
  printf 'risk_signal: terraform-state-file-present\n'
fi
if find . -maxdepth 3 -type f -name '.env' ! -path '*/node_modules/*' 2>/dev/null | grep -q .; then
  printf 'risk_signal: env-file-present\n'
fi
if find . -maxdepth 3 -type f -name '*.pem' ! -path '*/node_modules/*' 2>/dev/null | grep -q .; then
  printf 'risk_signal: pem-file-present\n'
fi

printf '== tests ==\n'
test_files=$(find . -type f \
  \( -path '*/test/*' -o -path '*/tests/*' -o -path '*/spec/*' -o -path '*/e2e/*' \) \
  ! -path '*/node_modules/*' ! -path '*/.git/*' ! -path '*/vendor/*' \
  ! -path '*/dist/*' ! -path '*/build/*' 2>/dev/null | wc -l | tr -d '[:space:]')
printf 'inventory: test_files=%s\n' "$test_files"
do_test_files=$(grep -RIlE \
  --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=vendor \
  --exclude-dir=dist --exclude-dir=build --exclude-dir=.venv \
  --exclude-dir=.terraform --exclude-dir=coverage \
  --exclude='*.md' --exclude='*.rst' --exclude='README*' \
  -- 'digitalocean|digitaloceanspaces|doks|vpc|pgbouncer|nat_gateway|spaces_bucket' \
  test tests spec e2e 2>/dev/null | wc -l | tr -d '[:space:]')
printf 'inventory: digitalocean_related_test_files=%s\n' "$do_test_files"

printf '== inventory ==\n'
tf_files=$(find . -type f -name '*.tf' ! -path '*/.terraform/*' ! -path '*/node_modules/*' 2>/dev/null | wc -l | tr -d '[:space:]')
k8s_files=$(grep -RIlE --include='*.yaml' --include='*.yml' \
  --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=vendor \
  --exclude-dir=dist --exclude-dir=build --exclude-dir=.venv \
  -- '^kind:[[:space:]]' . 2>/dev/null | wc -l | tr -d '[:space:]')
workflow_files=$(find .github/workflows -type f 2>/dev/null | wc -l | tr -d '[:space:]')
printf 'inventory: terraform_files=%s\n' "$tf_files"
printf 'inventory: kubernetes_yaml_files=%s\n' "$k8s_files"
printf 'inventory: workflow_files=%s\n' "$workflow_files"

printf '== review notes ==\n'
if [ "$DO_SIGNAL" -eq 0 ]; then
  printf 'review_note: no DigitalOcean signals detected; confirm the scope or point the detector at the IaC/app directory.\n'
fi
if [ "$tf_files" -gt 0 ]; then
  if ! grep -RIlE --include='*.tf' 'backend[[:space:]]+"(s3|remote|cloud)"|cloud[[:space:]]*\{' . >/dev/null 2>&1; then
    printf 'review_note: Terraform found without a remote backend signal; verify encrypted remote state, locking, and access control.\n'
  fi
fi
if [ "$(count_matches '0[.]0[.]0[.]0/0|::/0')" -gt 0 ]; then
  printf 'review_note: broad CIDR found; verify it is not used for SSH, database, or management ingress.\n'
fi
if [ "$(count_matches 'sslmode=disable|InsecureSkipVerify:[[:space:]]*true|verify[[:space:]]*=[[:space:]]*False')" -gt 0 ]; then
  printf 'review_note: TLS verification bypass found; replace with a verified CA chain.\n'
fi
if [ "$(count_matches 'digitalocean_database_cluster')" -gt 0 ] && [ "$(count_matches 'digitalocean_database_connection_pool|pgbouncer')" -eq 0 ]; then
  printf 'review_note: database cluster without a pool signal; review PgBouncer mode, size, and client pooling.\n'
fi
if [ -n "$app_files" ] && [ "$(count_matches 'health_check:')" -eq 0 ]; then
  printf 'review_note: App Platform spec without health_check; review readiness and drain behavior.\n'
fi
if [ "$(count_matches 'kind:[[:space:]]*Deployment|kind:[[:space:]]*StatefulSet')" -gt 0 ] && [ "$(count_matches 'kind:[[:space:]]*NetworkPolicy')" -eq 0 ]; then
  printf 'review_note: Kubernetes workloads without NetworkPolicy signal; review default-deny segmentation.\n'
fi
if [ "$(count_matches 'isolated_workers')" -gt 0 ]; then
  printf 'review_note: isolated workers require a VPC NAT Gateway default route and Kubernetes 1.36 or later.\n'
fi
if [ "$(count_matches 'digitalocean_spaces_bucket')" -gt 0 ]; then
  if [ "$(count_matches 'lifecycle|versioning|replication')" -eq 0 ]; then
    printf 'review_note: Spaces bucket without lifecycle/versioning/replication signals; review retention and backups.\n'
  fi
fi
if [ "$(count_matches 'dop_v1_[A-Za-z0-9]{32,}|BEGIN[[:space:]]+(RSA|EC|OPENSSH)?[[:space:]]*PRIVATE KEY')" -gt 0 ]; then
  printf 'review_note: potential credential material found; revoke/rotate first, then remove it from history. Values were not printed.\n'
fi
if [ "$test_files" -eq 0 ] && [ "$DO_SIGNAL" -gt 0 ]; then
  printf 'review_note: no test files found; add offline unit/policy tests and sandbox validation for provider behavior.\n'
fi
printf 'review_note: Terraform plan/apply and real DigitalOcean validation require a sandbox account; no offline emulator is assumed.\n'

printf '== done ==\n'
exit 0
