#!/bin/sh
# Detect Spring stack signals. Read-only; no network; no installs.
# Usage: detect-spring-stack.sh [directory]

set -eu

root=${1:-.}
[ $# -le 1 ] || { echo "Usage: $0 [directory]" >&2; exit 2; }
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== spring stack =="
for f in pom.xml build.gradle build.gradle.kts settings.gradle settings.gradle.kts gradle.properties mvnw gradlew application.properties application.yml application.yaml bootstrap.yml bootstrap.yaml; do
  [ -e "$f" ] && echo "found: $f"
done

echo "== versions and modules =="
if [ -f pom.xml ]; then
  grep -nE 'spring-boot|spring-framework|spring-security|spring-data|spring-cloud|spring-batch|spring-kafka|spring-rabbit|spring-integration|jakarta|javax' pom.xml | head -60 || true
fi
for f in build.gradle build.gradle.kts; do
  [ -f "$f" ] && grep -nE 'org.springframework|spring-boot|spring-security|spring-data|spring-cloud|spring-batch|spring-kafka|spring-rabbit|spring-integration|jakarta|javax' "$f" | head -60 || true
done
for f in gradle.properties; do
  [ -f "$f" ] && grep -nE 'spring|boot|javaVersion' "$f" | head -20 || true
done

echo "== source/config hints =="
for d in src/main/java src/test/java; do
  [ -d "$d" ] && echo "dir: $d ($(find "$d" -type f -name '*.java' 2>/dev/null | wc -l | tr -d '[:space:]') java files)"
done
for pat in '@SpringBootApplication' '@SpringBootTest' '@WebMvcTest' '@DataJpaTest' '@WebFluxTest' '@ConfigurationProperties' '@Transactional' 'SecurityFilterChain' 'WebSecurityConfigurerAdapter' 'RestClient' 'WebClient' 'JdbcClient' 'EntityManager' 'RestController' '@MockBean' '@MockitoBean'; do
  count=$(grep -RIn --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=target --exclude-dir=build --exclude-dir=.gradle -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  [ "$count" != "0" ] && echo "signal: $pat=$count"
done

echo "== review notes (no pass/fail) =="
for pat in 'ddl-auto' 'spring.cloud' 'management.endpoints' 'virtual.threads' 'spring.threads.virtual' 'spring.kafka' 'spring.rabbitmq' 'spring.batch'; do
  count=$(grep -RIn --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=target --exclude-dir=build --exclude-dir=.gradle -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  [ "$count" != "0" ] && echo "signal: $pat=$count"
done
grep -RInE --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=target --exclude-dir=build --exclude-dir=.gradle 'ddl-auto[[:space:]]*[:=][[:space:]]*(update|create-drop)|WebSecurityConfigurerAdapter|@MockBean|field *injection|javax.*persistence.*jakarta' . 2>/dev/null | head -n 40 | sed 's/^/review: /' || true

echo "== tests/docs =="
grep -RIl --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=target --exclude-dir=build --exclude-dir=.gradle -E 'spring|boot|jpa|webflux|kafka|rabbit|batch' test tests spec docs README.md 2>/dev/null | head -n 40 || echo "no spring test/doc files found"

echo "== done =="
