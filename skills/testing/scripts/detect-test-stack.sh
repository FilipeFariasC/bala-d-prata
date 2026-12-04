#!/bin/sh
# Detect test stack for the testing skill. Read-only; no network; no installs.
set -eu

root="${1:-.}"
cd "$root"

echo "== test stack =="

# Package managers / ecosystems
[ -f package.json ] && echo "ecosystem: node"
[ -f pyproject.toml ] || [ -f pytest.ini ] || [ -f setup.cfg ] || [ -f requirements.txt ] && echo "ecosystem: python"
[ -f Gemfile ] && echo "ecosystem: ruby"
[ -f pom.xml ] && echo "ecosystem: maven"
[ -f build.gradle ] || [ -f build.gradle.kts ] && echo "ecosystem: gradle"
[ -f go.mod ] && echo "ecosystem: go"

if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['@playwright/test','playwright','cypress','vitest','jest','@testing-library/react','@testing-library/vue','mocha','chai','ava','supertest','pactum','@pact-foundation/pact','msw'];for(const k of pick){if(d[k]) console.log('dep: '+k+'@'+d[k]);}const s=p.scripts||{};for(const k of Object.keys(s)){if(/test|e2e|playwright|cypress|vitest|jest/.test(k)) console.log('script: '+k+' -> '+s[k]);}" 2>/dev/null || true
fi

if [ -f pyproject.toml ]; then
  grep -E "pytest|playwright|hypothesis|coverage|tox|unittest" pyproject.toml | head -20 || true
fi
if [ -f Gemfile ]; then
  grep -E "rspec|capybara|minitest|factory_bot|webmock|vcr" Gemfile | head -20 || true
fi
if [ -f pom.xml ]; then
  grep -E "junit|mockito|testcontainers|spring-boot-starter-test|rest-assured|pact" pom.xml | head -20 || true
fi
if [ -f build.gradle ] || [ -f build.gradle.kts ]; then
  grep -E "junit|mockito|testcontainers|spring-boot-starter-test|rest-assured|pact" build.gradle build.gradle.kts 2>/dev/null | head -20 || true
fi

# Config files
[ -f playwright.config.ts ] || [ -f playwright.config.js ] && echo "config: playwright"
[ -f cypress.config.ts ] || [ -f cypress.config.js ] || [ -f cypress.json ] && echo "config: cypress"
[ -f pytest.ini ] || [ -f conftest.py ] && echo "config: pytest"
[ -f jest.config.js ] || [ -f jest.config.ts ] || [ -f jest.config.mjs ] && echo "config: jest"
[ -f vitest.config.ts ] || [ -f vitest.config.js ] && echo "config: vitest"
[ -f .rspec ] || [ -d spec ] && echo "config: rspec"

# Local services
[ -f docker-compose.yml ] || [ -f compose.yml ] || [ -f compose.yaml ] && echo "local: docker-compose"
[ -f .gitlab-ci.yml ] && echo "ci: gitlab-ci"
[ -d .github/workflows ] && echo "ci: github-actions"

# Tool availability (no installs)
for cmd in node npm pnpm yarn bun python3 pytest ruby bundle rspec java mvn gradle ./mvnw ./gradlew docker podman npx playwright cypress; do
  if command -v "$cmd" >/dev/null 2>&1; then echo "tool: $cmd=present"; else echo "tool: $cmd=missing"; fi
done

echo "== end =="