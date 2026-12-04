#!/bin/sh
# Detect backend stack for web-backend skill. Read-only; no network.
set -eu
root="${1:-.}"
cd "$root"

echo "== backend stack =="
if [ -f pnpm-lock.yaml ]; then echo "package_manager: pnpm"
elif [ -f yarn.lock ]; then echo "package_manager: yarn"
elif [ -f bun.lockb ] || [ -f bun.lock ]; then echo "package_manager: bun"
elif [ -f package-lock.json ]; then echo "package_manager: npm"
elif [ -f Gemfile.lock ] || [ -f Gemfile ]; then echo "package_manager: bundler"
else echo "package_manager: unknown"; fi

if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['express','@nestjs/core','fastify','koa','hapi','typescript','zod','class-validator','prisma','typeorm','sequelize','mongoose','pg','mysql2','redis','ioredis','bullmq','@playwright/test','jest','vitest','supertest','eslint','prettier'];for(const k of pick){if(d[k]) console.log(k+': '+d[k]);}console.log('scripts: '+Object.keys(p.scripts||{}).slice(0,20).join(','))" 2>/dev/null || true
fi

if [ -f Gemfile ]; then
  echo "ruby: $(ruby -v 2>/dev/null || echo unknown)"
  grep -E "^\s*gem ['\"](rails|puma|sidekiq|solid_queue|devise|rspec|rubocop|brakeman|pg|mysql2|sqlite3)['\"]" Gemfile | head -20 || true
  [ -f config/application.rb ] && echo "framework: rails"
fi

[ -f nest-cli.json ] && echo "config: nestjs"
[ -f tsconfig.json ] && echo "typescript: tsconfig.json"
[ -f prisma/schema.prisma ] && echo "orm: prisma"
[ -f docker-compose.yml ] || [ -f compose.yml ] && echo "container: compose"
[ -d .github/workflows ] && echo "ci: github-actions"
[ -f .gitlab-ci.yml ] && echo "ci: gitlab-ci"
echo "== end =="