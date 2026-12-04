#!/bin/sh
# Detect frontend stack for web-frontend skill. Read-only; no network.
set -eu
root="${1:-.}"
cd "$root"

echo "== frontend stack =="
if [ -f pnpm-lock.yaml ]; then echo "package_manager: pnpm"
elif [ -f yarn.lock ]; then echo "package_manager: yarn"
elif [ -f bun.lockb ] || [ -f bun.lock ]; then echo "package_manager: bun"
elif [ -f package-lock.json ]; then echo "package_manager: npm"
elif [ -f package.json ]; then echo "package_manager: unknown(node)"
else echo "package_manager: none"; fi

if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['@angular/core','vue','nuxt','svelte','@sveltejs/kit','react','next','tailwindcss','typescript','vite','webpack','playwright','@playwright/test','vitest','jest','eslint','prettier','@angular/ssr','@nuxtjs/i18n','vue-i18n'];for(const k of pick){if(d[k]) console.log(k+': '+d[k]);}console.log('scripts: '+Object.keys(p.scripts||{}).slice(0,20).join(','))" 2>/dev/null || grep -E '"(angular|vue|svelte|tailwindcss|typescript|playwright|vitest|jest|eslint|prettier)"' package.json | head -20 || true
fi

[ -f angular.json ] && echo "config: angular.json"
[ -f vite.config.ts ] || [ -f vite.config.js ] && echo "config: vite"
[ -f nuxt.config.ts ] || [ -f nuxt.config.js ] && echo "config: nuxt"
[ -f svelte.config.js ] && echo "config: svelte"
[ -f tailwind.config.js ] || [ -f tailwind.config.ts ] || [ -f tailwind.config.cjs ] && echo "config: tailwind"
[ -f tsconfig.json ] && echo "typescript: tsconfig.json"
[ -f playwright.config.ts ] || [ -f playwright.config.js ] && echo "test: playwright"
[ -f vitest.config.ts ] || [ -f vitest.config.js ] && echo "test: vitest"
[ -f .eslintrc ] || [ -f .eslintrc.js ] || [ -f .eslintrc.json ] || [ -f eslint.config.js ] || [ -f eslint.config.mjs ] && echo "lint: eslint"
[ -d .github/workflows ] && echo "ci: github-actions"
[ -f .gitlab-ci.yml ] && echo "ci: gitlab-ci"
echo "== end =="