#!/bin/sh
# Detect multi-tenant SaaS signals in a repository. Read-only; no network; no installs.
# Usage: detect-tenant-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== multitenant stack =="

# Ecosystems / frameworks
[ -f package.json ] && echo "ecosystem: node"
[ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ] && echo "ecosystem: python"
[ -f Gemfile ] && echo "ecosystem: ruby"
[ -f pom.xml ] && echo "ecosystem: maven"
[ -f build.gradle ] || [ -f build.gradle.kts ] && echo "ecosystem: gradle"
[ -f go.mod ] && echo "ecosystem: go"
[ -f composer.json ] && echo "ecosystem: php"
find . -maxdepth 2 \( -name '*.sln' -o -name '*.csproj' \) 2>/dev/null | head -n 1 | grep -q . && echo "ecosystem: dotnet" || true

if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['@nestjs/core','express','fastify','next','@prisma/client','prisma','typeorm','sequelize','drizzle-orm','knex','mongoose','@auth0/auth0-spa-js','@clerk/clerk-sdk-node','@clerk/nextjs','keycloak-js','next-auth','@aws-sdk/client-cognito-identity-provider','firebase-admin','stripe','bullmq','ioredis'];for(const k of pick){if(d[k]) console.log('dep: '+k+'@'+d[k]);}" 2>/dev/null || true
fi

if [ -f Gemfile ]; then
  grep -E "rails|apartment|acts_as_tenant|ros-apartment|devise|pundit|sidekiq" Gemfile 2>/dev/null | sed 's/^[[:space:]]*/gem: /' | head -n 40 || true
fi

if [ -f requirements.txt ]; then
  grep -Ei "django|fastapi|flask|sqlalchemy|django-tenants|tenant-schemas|celery" requirements.txt 2>/dev/null | sed 's/^/python: /' | head -n 40 || true
fi

if [ -f pyproject.toml ]; then
  grep -Ei "django|fastapi|flask|sqlalchemy|django-tenants|tenant-schemas|celery" pyproject.toml 2>/dev/null | sed 's/^/python: /' | head -n 40 || true
fi

if [ -f pom.xml ]; then
  grep -E "spring-boot|spring-security|hibernate|flyway|liquibase|jooq" pom.xml 2>/dev/null | sed 's/^[[:space:]]*/maven: /' | head -n 40 || true
fi

if [ -f build.gradle ] || [ -f build.gradle.kts ]; then
  grep -E "spring-boot|spring-security|hibernate|flyway|liquibase|jooq" build.gradle build.gradle.kts 2>/dev/null | sed 's/^[[:space:]]*/gradle: /' | head -n 40 || true
fi

# Data / infra signals
[ -f docker-compose.yml ] || [ -f compose.yml ] || [ -f docker-compose.yaml ] || [ -f compose.yaml ] && echo "infra: docker-compose"
[ -f Dockerfile ] && echo "infra: dockerfile"
[ -d k8s ] || [ -d kubernetes ] || [ -d deploy ] || grep -RIl --exclude-dir=node_modules --exclude-dir=.git "kind: Deployment" . 2>/dev/null | head -n 1 | grep -q . && echo "infra: kubernetes"
[ -f Chart.yaml ] || [ -d charts ] && echo "infra: helm"
[ -d terraform ] || ls *.tf >/dev/null 2>&1 && echo "infra: terraform"
[ -d pulumi ] && echo "infra: pulumi"

# Database / migration signals
[ -d prisma ] || [ -f prisma/schema.prisma ] && echo "db: prisma"
[ -d migrations ] && echo "db: migrations-dir"
[ -d db/migrate ] && echo "db: rails-migrations"
[ -f liquibase.properties ] || grep -RIl --exclude-dir=node_modules --exclude-dir=.git "liquibase" . 2>/dev/null | head -n 1 | grep -q . && echo "db: liquibase"
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build "flyway" . 2>/dev/null | head -n 1 | grep -q . && echo "db: flyway"

# Tenancy signals
echo "== tenancy signals =="
patterns='tenant_id|tenantId|organization_id|org_id|workspace_id|account_id|multi.tenant|multitenant|row.level.security|CREATE POLICY|ENABLE ROW LEVEL SECURITY|current_setting|app.current_tenant|SET LOCAL|tenant_schema|schema_per_tenant|database_per_tenant|acts_as_tenant|apartment|django-tenants|TenantMiddleware|X-Tenant|x-tenant-id'
grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=.next --exclude-dir=vendor --exclude-dir=.venv "$patterns" . 2>/dev/null | head -n 60 || echo "no obvious tenancy patterns found"

# Routing / domain signals
echo "== routing/domain signals =="
grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=.next --exclude-dir=vendor --exclude-dir=.venv "custom.domain|subdomain|tenant.*domain|Host header|x-forwarded-host|tenant.*slug" . 2>/dev/null | head -n 40 || true

# Tests / docs
echo "== tests/docs =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build "tenant" test tests spec e2e cypress playwright docs 2>/dev/null | head -n 40 || echo "no tenant-named tests/docs found"

echo "== done =="
