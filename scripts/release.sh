#!/usr/bin/env bash
# Starts a release by tagging the tip of main on GitHub, whatever is checked out here.
# The tag is the version. There's no file to change first.
set -euo pipefail

fail() { echo "$1" >&2; exit 1; }

tag=${1:-}
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Usage: mise run release v1.0.0"

repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
git fetch --quiet --tags origin main
commit=$(git rev-parse origin/main)

latest=$(git tag --list 'v*.*.*' | sort -V | tail -1)
[ "$latest" != "$tag" ] && [ "$(printf '%s\n' "$latest" "$tag" | sort -V | tail -1)" = "$tag" ] ||
  fail "$tag isn't newer than $latest"
result=$(gh api "repos/$repo/commits/$commit/check-runs?check_name=ios%20/%20passed" --jq '.check_runs[0].conclusion')
[ "$result" = success ] || fail "The checks on main haven't passed (${result:-not run})"

git tag --annotate "$tag" "$commit" --message "$tag"
git push --quiet origin "$tag" || {
  git tag --delete "$tag" >/dev/null # or the next try would think it's released
  fail "Couldn't push $tag, so nothing was released"
}
echo "Tagged $(git log -1 --format='%h %s' "$commit") as $tag"
echo "https://github.com/$repo/actions/workflows/release.yml"
