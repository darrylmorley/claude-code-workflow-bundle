#!/bin/bash
# Checks that install.sh can be re-run safely: it runs the installer 3 times against a
# throwaway HOME and passes if CLAUDE.md is identical after every run, the user's own
# content (including blank lines inside it) is kept, and one blank line comes before the block.
# Usage: bash tests/install-test.sh [path/to/install.sh]
inst=${1:-"$(cd "$(dirname "$0")/.." && pwd)/install.sh"}
h=$(mktemp -d); trap 'rm -rf "$h"' EXIT
mkdir -p "$h/.claude"; printf '# Mine\n\nline a\n\n\nline b\n' > "$h/.claude/CLAUDE.md"
for i in 1 2 3; do
  HOME=$h bash "$inst" >/dev/null || { echo "FAIL: install.sh exited non-zero"; exit 1; }
  cp "$h/.claude/CLAUDE.md" "$h/r$i"
done
cmp -s "$h/r1" "$h/r2" && cmp -s "$h/r2" "$h/r3" || { echo "FAIL: CLAUDE.md changes between runs"; diff "$h/r1" "$h/r3"; exit 1; }
head -6 "$h/r3" | cmp -s - <(printf '# Mine\n\nline a\n\n\nline b\n') || { echo "FAIL: user content changed"; exit 1; }
sed -n 7,8p "$h/r3" | cmp -s - <(printf '\n<!-- claude-code-workflow:start -->\n') || { echo "FAIL: spacing before block"; exit 1; }
echo PASS
