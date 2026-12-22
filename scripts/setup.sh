#!/usr/bin/env bash
# Create the two A/B worktrees from the same base commit, link gitignored data and install dependencies.
# Usage: setup.sh <slug> <type> [base] [--link <path>]... [--install "<command>"]
#   e.g. setup.sh cost-over-time feat main --link datafiles --install "npm ci && uv sync --frozen"
# The last line printed is the base commit SHA.
set -euo pipefail

usage="usage: setup.sh <slug> <type> [base] [--link <path>]... [--install \"<command>\"]"
slug=${1:?$usage}; type=${2:?$usage}; shift 2
base=main
if [ $# -gt 0 ] && [ "${1#--}" = "$1" ]; then base=$1; shift; fi
links=(); install=""
while [ $# -gt 0 ]; do
  case $1 in
    --link) links+=("${2:?$usage}"); shift 2 ;;
    --install) install=${2:?$usage}; shift 2 ;;
    *) echo "$usage" >&2; exit 2 ;;
  esac
done

# The main checkout, even when this runs from inside a worktree.
repo=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
cd "$repo"
base_sha=$(git rev-parse --verify "$base^{commit}")

for v in a b; do
  dir="$repo/.claude/worktrees/$slug-$v"; branch="$type/$slug-$v"
  if [ -e "$dir" ]; then echo "error: $dir already exists" >&2; exit 1; fi
  if git show-ref --verify --quiet "refs/heads/$branch"; then echo "error: branch $branch already exists" >&2; exit 1; fi
done

for v in a b; do
  dir="$repo/.claude/worktrees/$slug-$v"
  git worktree add --quiet "$dir" -b "$type/$slug-$v" "$base_sha"
  for l in ${links[@]+"${links[@]}"}; do
    if [ -e "$repo/$l" ]; then ln -s "$repo/$l" "$dir/$l"; else echo "warning: $l not found in $repo" >&2; fi
  done
done

if [ -n "$install" ]; then
  # Logs go to a temp dir; if the sandbox blocks that, into the repo's git dir (or set AB_TEST_LOGS).
  logs=${AB_TEST_LOGS:-$(mktemp -d 2>/dev/null || true)}
  if [ -z "$logs" ]; then logs="$(git rev-parse --absolute-git-dir)/ab-test-logs/$(date +%s)"; fi
  mkdir -p "$logs"
  pids=()
  for v in a b; do
    (cd "$repo/.claude/worktrees/$slug-$v" && bash -c "$install") >"$logs/$v.log" 2>&1 &
    pids+=($!)
  done
  failed=0
  for i in 0 1; do
    v=$([ "$i" = 0 ] && echo a || echo b)
    if ! wait "${pids[$i]}"; then
      echo "error: install in $slug-$v failed; log: $logs/$v.log" >&2; tail -20 "$logs/$v.log" >&2; failed=1
    fi
  done
  [ "$failed" = 0 ] || exit 1
fi

for v in a b; do echo "$v: $repo/.claude/worktrees/$slug-$v  branch $type/$slug-$v"; done
echo "base: $base_sha"
