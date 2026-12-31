#!/usr/bin/env bash
# Prints what the user typed in this project's past Claude Code conversations, oldest first,
# with the end of the reply each message answers.
# Usage: my-messages.sh [days|all] [page]   (default: 30 1)

set -euo pipefail

DAYS="${1:-30}"
PAGE="${2:-1}"
if ! [[ "$DAYS" =~ ^([0-9]+|all)$ && "$PAGE" =~ ^[1-9][0-9]*$ ]]; then
  echo "Usage: my-messages.sh [days|all] [page]" >&2
  exit 1
fi

# Claude Code names the folder after the path, with "-" for anything that isn't a letter or digit.
PROJECT="$(pwd -P | sed 's/[^a-zA-Z0-9]/-/g')"
DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/$PROJECT"

shopt -s nullglob
FILES=("$DIR"/*.jsonl)
if [ ${#FILES[@]} -eq 0 ]; then
  echo "No conversations in $DIR. Run it from the folder where you start Claude Code." >&2
  exit 1
fi

# The conversation format is internal to Claude Code and can change in any release.
EXTRACT='
def texts: if type == "string" then [.] elif type == "array" then map(select(.type == "text") | .text) else [] end;
def text: texts | join("\n");
def injected: test("^\\s*(<(local-command|bash-|system-reminder|task-notification|ide_)|Caveat: |\\[Request interrupted)");
def typed:
  if test("<command-name>") then
    ((capture("<command-name>(?<n>[^<]*)</command-name>").n // "") as $name
    | (capture("<command-args>(?<a>[\\s\\S]*?)</command-args>").a // "") as $args
    | if $args == "" then "" else $name + " " + $args end)
  elif injected then ""
  else . end;
def declined:
  if type == "array" then
    map(select(.type == "tool_result" and .is_error == true) | .content | text
      | select(test("the user said:")) | "(declined) " + (split("the user said:")[1:] | join("the user said:") | ltrimstr("\n")))
    | join("\n")
  else "" end;
def said:
  if .type == "user" and (.isMeta or .isSidechain or .isCompactSummary) != true then
    [(.message.content | texts[] | typed), (.message.content | declined)] | map(select(. != "")) | join("\n")
  elif .type == "attachment" and .attachment.type? == "queued_command" and .attachment.commandMode? == "prompt" then
    .attachment.prompt | texts | map(typed) | join("\n")
  else "" end;
foreach (inputs | fromjson? | objects) as $line ({before: "", out: null};
  ($line | said) as $said
  | if $said != "" then .out = {at: ($line.timestamp // ""), id: $id, said: $said, before: .before} | .before = ""
    elif $line.type == "assistant" and $line.isSidechain != true then
      .out = null | ($line.message.content | text) as $t | if $t != "" then .before = $t else . end
    else .out = null end;
  .out | select(. != null))'

# A resumed or branched conversation repeats earlier messages, hence unique_by.
PRINT='
def cut($n): if length > $n then .[:$n] + " […]" else . end;
def tail($n): if length > $n then "[…] " + .[-$n:] else . end;
def line: gsub("\\s+"; " ");
(if $days == "all" then "" else (now - ($days | tonumber) * 86400 | todate[:10]) end) as $from
| map(select(.at >= $from)) | unique_by([.at, .said])
| map("[\(.at[:16]) \(.id)]" + (if .before != "" then "\n  after: " + (.before | line | tail(300)) else "" end)
    + "\n  you: " + (.said | cut(1500)) + "\n") as $all
| (reduce $all[] as $m ([[]];
    if (.[-1] | map(length) | add // 0) + ($m | length) > 24000 and (.[-1] | length) > 0
    then . + [[$m]] else .[-1] += [$m] end)) as $pages
| if length == 0 then "Found conversations but none of your messages in them. The format may have changed: check this script."
  elif ($all | length) == 0 then "Nothing since \($from). The last message is from \(map(.at) | max[:10])."
  else "\($all | length) messages, \($all[0][1:11]) to \($all[-1][1:11]), page \($page) of \($pages | length)\n",
    (($pages[($page | tonumber) - 1] // ["That page does not exist."])[]) end'

for file in "${FILES[@]}"; do
  ID="$(basename "$file" .jsonl)"
  jq -Rnc --arg id "${ID:0:8}" "$EXTRACT" "$file"
done | jq -rs --arg days "$DAYS" --arg page "$PAGE" "$PRINT"
