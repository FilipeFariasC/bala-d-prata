#!/bin/sh
# Detect pure Java stack signals. Read-only; no network; no installs.
# Usage: detect-java-stack.sh [directory]

set -eu

root=${1:-.}
[ $# -le 1 ] || { echo "Usage: $0 [directory]" >&2; exit 2; }
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== java stack =="
for f in pom.xml build.gradle build.gradle.kts settings.gradle settings.gradle.kts gradle.properties .java-version .sdkmanrc mvnw gradlew; do
  [ -e "$f" ] && echo "found: $f"
done

echo "== java target hints =="
[ -f .java-version ] && sed 's/^/.java-version: /' .java-version
if [ -f .sdkmanrc ]; then grep -E '^java=' .sdkmanrc | sed 's/^/sdkman: /' || true; fi
if [ -f pom.xml ]; then
  grep -nE '<java.version>|<maven.compiler.release>|<maven.compiler.source>|<maven.compiler.target>|<release>' pom.xml | head -20 || true
fi
[ -f gradle.properties ] && grep -nE 'javaVersion|sourceCompatibility|targetCompatibility|jvmToolchain' gradle.properties | head -20 || true
for f in build.gradle build.gradle.kts; do
  [ -f "$f" ] && grep -nE 'sourceCompatibility|targetCompatibility|languageVersion|JavaLanguageVersion|jvmToolchain|options.release' "$f" | head -20 || true
done

echo "== source layout =="
for d in src/main/java src/test/java; do
  [ -d "$d" ] && echo "dir: $d ($(find "$d" -type f -name '*.java' 2>/dev/null | wc -l | tr -d '[:space:]') java files)"
done

echo "== jvm/runtime signals =="
for pat in 'MaxRAMPercentage' '-Xmx' '-Xms' '-XX:+Use' 'UseG1GC' 'UseZGC' 'StartJFR' 'JFR' 'virtual' 'VirtualThread' 'StructuredTaskScope' 'ScopedValue' 'ThreadLocal' 'ExecutorService' 'CompletableFuture'; do
  count=$(grep -RIn --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=target --exclude-dir=build --exclude-dir=.gradle -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  [ "$count" != "0" ] && echo "signal: $pat=$count"
done

echo "== review notes (no pass/fail) =="
grep -RInE --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=target --exclude-dir=build --exclude-dir=.gradle 'catch *\( *Exception|Optional\.get\(\)|System\.out|Thread\.sleep|double .*money|new Date\(|Calendar' . 2>/dev/null | head -n 40 | sed 's/^/review: /' || true

echo "== tests/docs =="
grep -RIl --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=target --exclude-dir=build --exclude-dir=.gradle -E 'junit|java|jdk|jvm' test tests spec docs README.md 2>/dev/null | head -n 40 || echo "no java test/doc files found"

echo "== done =="
