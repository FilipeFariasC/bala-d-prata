#!/bin/sh
# Detect identity/auth stack signals. Read-only; no network; no installs.
# Usage: detect-identity-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== identity/auth stack =="

[ -f package.json ] && echo "ecosystem: node"
[ -f pyproject.toml ] || [ -f requirements.txt ] && echo "ecosystem: python"
[ -f pom.xml ] && echo "ecosystem: maven"
[ -f build.gradle ] || [ -f build.gradle.kts ] && echo "ecosystem: gradle"
[ -f go.mod ] && echo "ecosystem: go"
[ -f Gemfile ] && echo "ecosystem: ruby"
find . -maxdepth 2 \( -name '*.csproj' -o -name '*.sln' \) 2>/dev/null | head -n 1 | grep -q . && echo "ecosystem: dotnet" || true

if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['next-auth','@auth/core','openid-client','oauth4webapi','passport','passport-jwt','passport-saml','@simplewebauthn/server','@simplewebauthn/browser','jsonwebtoken','jose','jwks-rsa','@aws-sdk/client-cognito-identity-provider','amazon-cognito-identity-js','aws-amplify','@okta/okta-auth-js','@okta/okta-react','@auth0/auth0-react','@auth0/nextjs-auth0','@azure/msal-node','@azure/msal-browser','keycloak-js','@keycloak/keycloak-admin-client'];for(const k of pick){if(d[k]) console.log('dep: '+k+'@'+d[k]);}" 2>/dev/null || true
fi

if [ -f go.mod ]; then
  grep -E 'coreos/go-oidc|golang-jwt|lestrrat-go/jwx|authelia|keycloak|okta|auth0|saml' go.mod 2>/dev/null | sed 's/^/go: /' | head -n 40 || true
fi

if [ -f pom.xml ]; then
  grep -E 'spring-security-oauth2|spring-boot-starter-oauth2|keycloak|nimbus-jose-jwt|saml2|okta|auth0' pom.xml 2>/dev/null | sed 's/^[[:space:]]*/maven: /' | head -n 60 || true
fi

if [ -f build.gradle ] || [ -f build.gradle.kts ]; then
  grep -E 'spring-security-oauth2|spring-boot-starter-oauth2|keycloak|nimbus-jose-jwt|saml2|okta|auth0' build.gradle build.gradle.kts 2>/dev/null | sed 's/^[[:space:]]*/gradle: /' | head -n 60 || true
fi

if [ -f requirements.txt ] || [ -f pyproject.toml ]; then
  grep -Ehi 'authlib|python-jose|pyjwt|django-allauth|python3-saml|okta|auth0|msal|python-keycloak' requirements.txt pyproject.toml 2>/dev/null | sed 's/^/python: /' | head -n 40 || true
fi

if [ -f Gemfile ]; then
  grep -E 'devise|omniauth|doorkeeper|ruby-saml|jwt|okta|auth0' Gemfile 2>/dev/null | sed 's/^[[:space:]]*/gem: /' | head -n 40 || true
fi

echo "== protocol signals =="
for pat in 'openid-configuration' 'jwks' 'authorization_code' 'client_credentials' 'refresh_token' 'code_challenge' 'PKCE' 'redirect_uri' 'id_token' 'access_token' 'nonce' 'state' 'saml' 'SAML' 'AssertionConsumerService' 'NameID' 'webauthn' 'passkey' 'rpId' 'scim' 'SCIM' 'acr_values' 'amr'; do
  count=$(grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== provider signals =="
for pat in 'cognito' 'Cognito' 'keycloak' 'Keycloak' 'okta' 'Okta' 'auth0' 'Auth0' 'Entra' 'microsoftonline' 'msal' 'simplewebauthn'; do
  count=$(grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== risk signals (review manually) =="
for pat in 'implicit' 'password_grant' 'grant_type=password' 'alg.*none' 'jwt\.decode\(' 'localStorage' 'sessionStorage' 'Insecure' 'skip.*verify' 'verify=False' 'verify: false'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== tests/docs =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -E 'oidc|oauth|saml|webauthn|passkey|jwt|auth' test tests spec e2e docs 2>/dev/null | head -n 40 || echo "no auth test/doc files found"

echo "== done =="
