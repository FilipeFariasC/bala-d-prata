#!/bin/sh
# Create a new Git project with GitLab Flow defaults and dual remotes.
# Usage: git-init-project.sh <directory> <gitlab-url> <github-url> [default-branch]
set -eu

usage() {
  echo "Usage: $0 <directory> <gitlab-url> <github-url> [default-branch]" >&2
  exit 1
}

[ "$#" -ge 3 ] && [ "$#" -le 4 ] || usage

dir=$1
gitlab_url=$2
github_url=$3
branch=${4:-main}

[ -n "$dir" ] || { echo "Error: directory is required." >&2; exit 1; }
[ -n "$gitlab_url" ] || { echo "Error: gitlab-url is required." >&2; exit 1; }
[ -n "$github_url" ] || { echo "Error: github-url is required." >&2; exit 1; }
case "$branch" in main) ;; *) echo "Error: default branch must be 'main' (GitLab Flow)." >&2; exit 1 ;; esac

if [ -e "$dir" ] && [ ! -d "$dir" ]; then
  echo "Error: '$dir' exists and is not a directory." >&2
  exit 1
fi

mkdir -p "$dir"
cd "$dir"

if [ ! -d .git ]; then
  git init -b "$branch"
else
  current=$(git branch --show-current 2>/dev/null || true)
  [ "$current" = "$branch" ] || git checkout -B "$branch"
fi

# Configure remotes: gitlab (primary), github (mirror), origin pushes to both.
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

echo "Initialized Git project in '$dir'"
git remote -v
