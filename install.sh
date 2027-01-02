#!/usr/bin/env bash
# Installs or updates the workflow in ~/.claude.
# Files it replaces are backed up. It never touches your settings or CLAUDE.md, and never deletes anything.

set -euo pipefail

SOURCE="$(cd "$(dirname "$0")" && pwd)"
TARGET="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
BACKUP="$TARGET/epc-backup/$(date +%Y%m%d-%H%M%S)"
new=0
updated=0

cd "$SOURCE"
while IFS= read -r file; do
  dest="$TARGET/$file"
  if [ -f "$dest" ]; then
    cmp -s "$file" "$dest" && continue
    mkdir -p "$BACKUP/$(dirname "$file")"
    cp -p "$dest" "$BACKUP/$file"
    updated=$((updated + 1))
  else
    mkdir -p "$(dirname "$dest")"
    new=$((new + 1))
  fi
  cp "$file" "$dest"
done < <(find agents commands hooks skills templates -type f ! -name .DS_Store)
chmod +x "$TARGET"/hooks/{lint-edited,commit-gate}.sh

echo "Installed in $TARGET: $new new, $updated updated."
if [ "$updated" -gt 0 ]; then echo "Previous versions: $BACKUP"; fi

for tool in jq rg; do
  command -v "$tool" >/dev/null || echo "Missing: $tool. Install it, or the hook or the project commands won't work."
done

if ! grep -qs "lint-edited.sh" "$TARGET/settings.json"; then
  echo "To turn on the lint hook, copy the PostToolUse block from settings.json into $TARGET/settings.json."
fi

for old in agents/{react-virtuoso,javascript-specialist,test-sentinel,pwa-architect}.md hooks/verify-frontend.sh commands/epc.md agents/reviewer.md agents/git-wizard.md skills/js-performance/SKILL.md; do
  if [ -f "$TARGET/$old" ]; then echo "No longer used, you can delete it: $TARGET/$old"; fi
done

echo "Start a new Claude Code session to use it."
