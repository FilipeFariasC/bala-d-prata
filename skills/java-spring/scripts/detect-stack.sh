#!/bin/sh
# Detect Java/Spring stack from common build files.
# Usage: ./detect-stack.sh [directory]

set -eu

dir=${1:-.}
cd "$dir"

printf '== Build files ==\n'
for f in pom.xml build.gradle build.gradle.kts settings.gradle settings.gradle.kts gradle.properties .java-version .sdkmanrc mvnw gradlew; do
  if [ -e "$f" ]; then printf 'found: %s\n' "$f"; fi
done

printf '\n== Java target hints ==\n'
if [ -f .java-version ]; then printf '.java-version: %s\n' "$(cat .java-version)"; fi
if [ -f .sdkmanrc ]; then grep -E '^java=' .sdkmanrc || true; fi
if [ -f pom.xml ]; then
  grep -nE '<java.version>|<maven.compiler.release>|<maven.compiler.source>|<maven.compiler.target>' pom.xml | head -20 || true
fi
if [ -f gradle.properties ]; then
  grep -nE 'javaVersion|sourceCompatibility|targetCompatibility' gradle.properties | head -20 || true
fi
for f in build.gradle build.gradle.kts; do
  if [ -f "$f" ]; then
    grep -nE 'sourceCompatibility|targetCompatibility|languageVersion|JavaLanguageVersion|jvmToolchain' "$f" | head -20 || true
  fi
done

printf '\n== Spring hints ==\n'
if [ -f pom.xml ]; then
  grep -nE 'spring-boot|spring-framework|spring-security|spring-data|jakarta|javax' pom.xml | head -40 || true
fi
for f in build.gradle build.gradle.kts; do
  if [ -f "$f" ]; then
    grep -nE 'org.springframework.boot|spring-boot|spring-framework|spring-security|spring-data|jakarta|javax' "$f" | head -40 || true
  fi
done
