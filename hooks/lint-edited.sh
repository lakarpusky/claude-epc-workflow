#!/usr/bin/env bash
# PostToolUse (Edit|Write): lints the file Claude just edited and returns errors to it.
# Exits 0 when there is nothing to lint, so it never gets in the way outside JS/TS repos.

set -uo pipefail

command -v jq >/dev/null 2>&1 || exit 0
FILE="$(jq -r '.tool_input.file_path // empty')"

case "$FILE" in
  *.js | *.jsx | *.ts | *.tsx | *.mjs | *.cjs) ;;
  *) exit 0 ;;
esac
[ -f "$FILE" ] || exit 0

ROOT="$(dirname "$FILE")"
while [ "$ROOT" != / ] && [ ! -x "$ROOT/node_modules/.bin/eslint" ]; do
  ROOT="$(dirname "$ROOT")"
done
[ "$ROOT" != / ] || exit 0

cd "$ROOT" || exit 0
OUTPUT="$(./node_modules/.bin/eslint --quiet "$FILE" 2>&1)"

# ESLint exits 1 for lint errors and 2 for its own failures, such as a missing config.
[ $? -eq 1 ] || exit 0

printf 'ESLint errors in %s. Fix the ones your edit caused; mention older ones, but leave them.\n\n%s\n' "$FILE" "$OUTPUT" >&2
exit 2
