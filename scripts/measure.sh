#!/usr/bin/env bash
# Measure one A/B variant: the size of its change, uncommitted files, and every agreed check.
# Usage: measure.sh <worktree> <base-sha> ["<name>=<command>" ...]
#   e.g. measure.sh .claude/worktrees/footer-a 3d80cc3 "pytest=.venv/bin/python -m pytest -q"
# Prints one "key: value" line per figure; failing checks keep their log under the printed logs dir.
set -uo pipefail

dir=${1:?usage: measure.sh <worktree> <base-sha> [\"name=command\" ...]}
base=${2:?usage: measure.sh <worktree> <base-sha> [\"name=command\" ...]}
shift 2
cd "$dir" || exit 1
# Logs go to a temp dir; if the sandbox blocks that, into the repo's git dir (or set AB_TEST_LOGS).
logs=${AB_TEST_LOGS:-$(mktemp -d 2>/dev/null || true)}
if [ -z "$logs" ]; then logs="$(git rev-parse --absolute-git-dir)/ab-test-logs/$(date +%s)"; fi
mkdir -p "$logs"

echo "worktree: $(pwd)"
echo "branch: $(git branch --show-current)"
echo "commits: $(git rev-list --count "$base"..HEAD)"
echo "diff: $(git diff --shortstat "$base"...HEAD | sed 's/^ *//')"
uncommitted=$(git status --porcelain | wc -l | tr -d ' ')
echo "uncommitted files: $uncommitted"
[ "$uncommitted" = 0 ] || git status --porcelain | sed 's/^/  /'

passed=0; total=0
for spec in "$@"; do
  name=${spec%%=*}; cmd=${spec#*=}; total=$((total + 1))
  if bash -c "$cmd" >"$logs/$name.log" 2>&1; then
    echo "check $name: PASS"; passed=$((passed + 1))
  else
    echo "check $name: FAIL (log: $logs/$name.log)"
  fi
  # A one-line summary when the tool prints one (pytest, Vitest and similar).
  summary=$(grep -E '([0-9]+ (passed|failed))|(^ *Tests )' "$logs/$name.log" | tail -1 | sed 's/^ *//')
  [ -z "$summary" ] || echo "  $name: $summary"
done
echo "checks passed: $passed/$total"
echo "logs: $logs"
