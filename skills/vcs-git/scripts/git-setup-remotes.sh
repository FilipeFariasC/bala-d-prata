#!/bin/sh
# Configure GitLab (primary), GitHub (mirror), and origin dual-push remotes.
# Usage: git-setup-remotes.sh <gitlab-url> <github-url> [directory]
set -eu

usage() {
  echo "Usage: $0 <gitlab-url> <github-url> [directory]" >&2
  exit 1
}

[ "$#" -ge 2 ] && [ "$#" -le 3 ] || usage

gitlab_url=$1
github_url=$2
dir=${3:-.}

[ -n "$gitlab_url" ] || { echo "Error: gitlab-url is required." >&2; exit 1; }
[ -n "$github_url" ] || { echo "Error: github-url is required." >&2; exit 1; }

cd "$dir"
git rev-parse --git-dir >/dev/null 2>&1 || { echo "Error: '$dir' is not a Git repository." >&2; exit 1; }

if git remote get-url gitlab >/dev/null 2>&1; then
  git remote set-url gitlab "$gitlab_url"
else
  git remote add gitlab "$gitlab_url"
fi

if git remote get-url github >/dev/null 2>&1; then
  git remote set-url github "$github_url"
else
  git remote add github "$github_url"
fi

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$gitlab_url"
else
  git remote add origin "$gitlab_url"
fi

git remote set-url --push origin "$gitlab_url"
push_urls=$(git remote get-url --push --all origin 2>/dev/null || true)
echo "$push_urls" | grep -Fqx "$github_url" || git remote set-url --add --push origin "$github_url"

echo "Configured remotes in '$dir'"
git remote -v
