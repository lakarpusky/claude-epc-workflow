#!/usr/bin/env bash
# PreToolUse (git commit), only in sessions where /epc was started: blocks the commit
# until the last VERDICT in the active task's review.md is APPROVE, or USER if the user settled it.
# Exits 0 when no task is active, and in quick mode, which has no plan.md.

set -uo pipefail

case "$(cat)" in *'git commit'*) ;; *) exit 0 ;; esac

block() {
  printf '%s\n' "$1" >&2
  exit 2
}

[ -d tasks ] || cd "$(git rev-parse --show-toplevel 2>/dev/null || echo .)" || exit 0

working_number() {
  awk -F'|' 'NF > 4 { state = $4; gsub(/[^a-z]/, "", state); if (state == "working") { printf "%02d", $2; exit } }' "$1"
}

# A task left open by an older session doesn't count: the active one is the last one updated.
TASK="$(ls -t tasks/*/task.md 2>/dev/null | while IFS= read -r file; do
  if grep -qE '^[*]*Status:[* ]*in progress' "$file" || [ -n "$(working_number "$file")" ]; then
    printf '%s' "$file"
    break
  fi
done)"
[ -n "$TASK" ] || exit 0

DIR="$(dirname "$TASK")"
if grep -qE '^\| *# *\|' "$TASK"; then
  NUMBER="$(working_number "$TASK")"
  [ -n "$NUMBER" ] || block "No sub plan is 'working' in $TASK. Change its state only after the commit."
  MAIN="$DIR"
  DIR="$(ls -d "$MAIN/$NUMBER"-*/ 2>/dev/null | head -n 1)"
  [ -n "$DIR" ] || block "There's no folder for sub plan $NUMBER in $MAIN."
  DIR="${DIR%/}"
fi

[ -f "$DIR/plan.md" ] || exit 0

VERDICT="$(grep -E '^[^A-Za-z]*VERDICT:' "$DIR/review.md" 2>/dev/null | tail -n 1 | sed -E 's/.*VERDICT:[* ]*//; s/[* ]*$//')"
case "$VERDICT" in
  *'|'*) ;; # the report template, not a verdict
  APPROVE* | USER*) exit 0 ;;
esac

block "$DIR/review.md has no approval (last verdict: ${VERDICT:-none}). Finish the review in step 6 of /epc. If it can't be approved, don't commit."
