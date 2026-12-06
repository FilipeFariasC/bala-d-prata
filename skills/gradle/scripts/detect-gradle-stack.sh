#!/bin/sh
# Detect Gradle build signals. Read-only; offline; no credentials; no installs.
# Usage: detect-gradle-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== gradle stack =="
for f in gradlew gradlew.bat settings.gradle settings.gradle.kts build.gradle build.gradle.kts gradle.properties gradle/libs.versions.toml; do
  [ -e "$f" ] && echo "found: $f"
done
[ -d build-logic ] && echo "dir: build-logic"
[ -d buildSrc ] && echo "dir: buildSrc"
[ -d gradle ] && echo "dir: gradle"
[ -d .github/workflows ] && echo "dir: .github/workflows"

echo "== wrapper/version =="
[ -f gradle/wrapper/gradle-wrapper.properties ] && grep -E 'distributionUrl' gradle/wrapper/gradle-wrapper.properties | sed 's/^/wrapper: /' || true

echo "== settings/modules =="
for f in settings.gradle settings.gradle.kts; do
  [ -f "$f" ] && grep -nE 'rootProject|include\(|includeBuild|pluginManagement|dependencyResolutionManagement' "$f" | head -40 || true
done

echo "== build scripts =="
for f in build.gradle build.gradle.kts; do
  [ -f "$f" ] && grep -nE 'plugins \{|alias\(|libs\.|toolchain|JavaLanguageVersion|jvmToolchain|platform\(|enforcedPlatform|dependencyLocking|dependencyVerification|useJUnitPlatform|tasks\.register|tasks\.configureEach|configuration-cache|org.gradle' "$f" | head -60 || true
done
for f in gradle.properties; do
  [ -f "$f" ] && grep -nE 'org.gradle|java|toolchain|version' "$f" | head -40 || true
done

echo "== catalog =="
if [ -f gradle/libs.versions.toml ]; then
  grep -nE '^\[(versions|libraries|bundles|plugins)\]' gradle/libs.versions.toml | sed 's/^/catalog: /' || true
fi

echo "== plugin/dependency signals =="
for pat in 'org.springframework.boot' 'java-platform' 'java-library' 'kotlin-jvm' 'maven-publish' 'signing' 'spotless' 'checkstyle' 'pmd' 'jacoco' 'testcontainers' 'mockito' 'junit-jupiter' 'dependencyLocking' 'dependencyVerification'; do
  count=$(grep -RIn --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=build --exclude-dir=.gradle -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  [ "$count" != "0" ] && echo "signal: $pat=$count"
done

echo "== risk signals (review manually) =="
for pat in 'mavenLocal\(\)' 'http://' '\+[0-9]*"' 'latest\.' 'SNAPSHOT' 'resolutionStrategy.*force' 'ignoreFailures' 'ignoreExitValue' 'allprojects *\{' 'subprojects *\{' 'apply plugin' 'compile *\(' 'runtimeOnly\(.*\)' 'System\.getenv' 'System\.getProperty' 'URL\(' 'runtime\.exec' 'project\(' 'doLast *\{' 'outputs\.upToDateWhen *\{ *true' 'org\.gradle\.configuration-cache\.problems=warn'; do
  count=$(grep -RInE --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=build --exclude-dir=.gradle -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  [ "$count" != "0" ] && echo "signal: $pat=$count"
done

echo "== tests/docs =="
grep -RIl --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=build --exclude-dir=.gradle -E 'gradle|kotlin dsl|version catalog|configuration cache|build-logic' test tests spec docs README.md 2>/dev/null | head -n 40 || echo "no gradle test/doc files found"

echo "== done =="
