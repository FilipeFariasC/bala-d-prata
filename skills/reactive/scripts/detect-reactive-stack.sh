#!/bin/sh
# Detect reactive programming stack/signals. Read-only; no network; no installs.
# Usage: detect-reactive-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== reactive stack =="

# Ecosystems
[ -f package.json ] && echo "ecosystem: node"
[ -f pom.xml ] && echo "ecosystem: maven"
[ -f build.gradle ] || [ -f build.gradle.kts ] && echo "ecosystem: gradle"
[ -f pyproject.toml ] || [ -f requirements.txt ] && echo "ecosystem: python"
[ -f go.mod ] && echo "ecosystem: go"

if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['rxjs','@angular/core','@ngrx/store','@ngrx/effects','@ngrx/component-store','@nestjs/core','@nestjs/microservices','@nestjs/websockets','reactor-core','zen-observable','xstream','most','rxfire'];for(const k of pick){if(d[k]) console.log('dep: '+k+'@'+d[k]);}const s=p.scripts||{};for(const k of Object.keys(s)){if(/test|marble|jest|vitest/.test(k)) console.log('script: '+k+' -> '+s[k]);}" 2>/dev/null || true
fi

if [ -f pom.xml ]; then
  grep -E "spring-boot-starter-webflux|spring-webflux|reactor-core|reactor-test|spring-boot-starter-data-r2dbc|r2dbc|spring-cloud-stream|spring-kafka|rsocket|io.projectreactor" pom.xml 2>/dev/null | sed 's/^[[:space:]]*/maven: /' | head -n 60 || true
fi

if [ -f build.gradle ] || [ -f build.gradle.kts ]; then
  grep -E "spring-boot-starter-webflux|spring-webflux|reactor-core|reactor-test|spring-boot-starter-data-r2dbc|r2dbc|spring-cloud-stream|spring-kafka|rsocket|io.projectreactor" build.gradle build.gradle.kts 2>/dev/null | sed 's/^[[:space:]]*/gradle: /' | head -n 60 || true
fi

echo "== reactive signals =="
# Count common signals (best-effort, text only)
for pat in switchMap mergeMap concatMap exhaustMap shareReplay takeUntil takeUntilDestroyed catchError TestScheduler flatMap flatMapSequential publishOn subscribeOn onBackpressure StepVerifier TestPublisher 'Sinks\.' 'block\(' usingWhen doFinally timeout retryWhen 'Flux\.' 'Mono\.'; do
  label=$(printf '%s' "$pat" | sed 's/\\//g')
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=target --exclude-dir=.next --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $label=$count"
  fi
done

echo "== files =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=target --exclude-dir=.next --exclude-dir=vendor --exclude-dir=.venv -E "rxjs|Project Reactor|WebFlux|StepVerifier|switchMap|onBackpressure|publishOn|subscribeOn" . 2>/dev/null | head -n 60 || echo "no obvious reactive files found"

echo "== tests/docs =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=target "marble|StepVerifier|TestScheduler|TestPublisher|reactive" test tests spec e2e docs 2>/dev/null | head -n 40 || echo "no reactive test/doc files found"

echo "== done =="
