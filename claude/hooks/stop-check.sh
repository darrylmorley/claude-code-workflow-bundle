#!/bin/bash
# Stop hook: when Claude finishes a turn with uncommitted changes, run the repo's
# .claude/check.sh. If it fails, block the stop and feed the output back, at most
# 3 rounds per session; after that, let Claude stop so it escalates to a human.
# Repos without an executable .claude/check.sh are left alone.

input=$(cat)
session=$(printf '%s' "$input" | jq -r '.session_id // "unknown"')
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')
cd "${cwd:-${CLAUDE_PROJECT_DIR:-.}}" 2>/dev/null || exit 0

root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
check="$root/.claude/check.sh"
[ -x "$check" ] || exit 0

# Only check when there is something to check (skips chat-only turns).
[ -n "$(git -C "$root" status --porcelain 2>/dev/null)" ] || exit 0

state_dir="$HOME/.claude/state/stop-check"
mkdir -p -m 700 "$state_dir"
counter="$state_dir/${session//[^A-Za-z0-9_-]/_}"

out=$(cd "$root" && "$check" 2>&1)
if [ $? -eq 0 ]; then
  rm -f "$counter"
  exit 0
fi

prev=$(cat "$counter" 2>/dev/null)
[[ $prev =~ ^[0-9]+$ ]] || prev=0
n=$(( prev + 1 ))
if [ "$n" -gt 3 ]; then
  rm -f "$counter"
  jq -n '{systemMessage: "Checks still failing after 3 fix rounds. Stopping for a human to look."}'
  exit 0
fi
echo "$n" > "$counter"

{
  echo ".claude/check.sh failed (fix round $n of 3). Fix the cause; don't skip, sleep or retry tests."
  echo "If this is round 3 and you can't fix it, stop and explain what you tried."
  echo "--- last 60 lines ---"
  printf '%s\n' "$out" | tail -n 60
} >&2
exit 2
