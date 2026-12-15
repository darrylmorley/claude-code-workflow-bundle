#!/bin/bash
# Installs the Claude Code feature workflow into ~/.claude (user level, so it applies to
# every repo). Safe to re-run. Anything it would change is backed up first.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
dest="$HOME/.claude"
backup="$dest/backups/workflow-install-$(date +%Y%m%d%H%M%S)"
start='<!-- claude-code-workflow:start -->'
end='<!-- claude-code-workflow:end -->'

command -v jq >/dev/null || { echo "jq is required: brew install jq (macOS) or apt install jq"; exit 1; }
command -v claude >/dev/null || echo "Note: 'claude' isn't on your PATH. Install Claude Code before using this."

mkdir -p "$dest/skills" "$dest/hooks" "$backup"

# 1. Skills
for s in explore spec impl-plan workflow-setup; do
  if [ -e "$dest/skills/$s" ]; then
    mv "$dest/skills/$s" "$backup/skill-$s"
    echo "Backed up existing skill $s"
  fi
  cp -R "$here/claude/skills/$s" "$dest/skills/$s"
done
echo "Installed skills: /explore /spec /impl-plan /workflow-setup"

# 2. Stop hook script
[ -e "$dest/hooks/stop-check.sh" ] && cp "$dest/hooks/stop-check.sh" "$backup/"
cp "$here/claude/hooks/stop-check.sh" "$dest/hooks/stop-check.sh"
chmod +x "$dest/hooks/stop-check.sh"

# 3. Register the hook in settings.json (merged, not overwritten)
settings="$dest/settings.json"
[ -f "$settings" ] || echo '{}' > "$settings"
cp "$settings" "$backup/settings.json"
cmd='~/.claude/hooks/stop-check.sh'
tmp=$(mktemp)
jq --arg cmd "$cmd" '
  if ([.hooks.Stop[]?.hooks[]?.command] | index($cmd)) then .
  else .hooks.Stop = ((.hooks.Stop // []) + [{"hooks":[{"type":"command","command":$cmd,"timeout":600}]}])
  end' "$settings" > "$tmp" && mv "$tmp" "$settings"
echo "Registered the Stop hook in $settings"

# 4. Workflow rules in ~/.claude/CLAUDE.md (added as a marked block; your own content is kept)
md="$dest/CLAUDE.md"
block=$(printf '%s\n%s\n%s\n' "$start" "$(cat "$here/claude/CLAUDE.md")" "$end")
if [ ! -f "$md" ]; then
  printf '%s\n' "$block" > "$md"
else
  cp "$md" "$backup/CLAUDE.md"
  # Drop any old block and trailing blank lines, so re-runs don't add blank lines.
  awk -v s="$start" -v e="$end" '
    $0==s{skip=1}
    !skip{ if ($0=="") blank=blank "\n"; else { printf "%s", blank; blank=""; print } }
    $0==e{skip=0}' "$md" > "$md.tmp" && mv "$md.tmp" "$md"
  printf '\n%s\n' "$block" >> "$md"
fi
echo "Added the workflow rules to $md"

echo
echo "Done. Backups are in $backup"
echo "Next: open Claude Code in a repo and run /workflow-setup. See GUIDE.md for the full workflow."
