#!/usr/bin/env bash
# Lists the comments added since a commit (default HEAD), new files included, as file:line: text.
# It only lists them. Whether each one stays is a judgment call.

set -euo pipefail

BASE="${1:-HEAD}"
cd "$(git rev-parse --show-toplevel)"

LIST='
function style(file) {
  if (file ~ /\.(js|jsx|ts|tsx|mjs|cjs|css|less|scss|swift|rs|go|java|kt|c|h|cpp)$/) return "c"
  if (file ~ /\.(py|sh|bash|zsh|rb|ya?ml|toml)$/) return "hash"
  if (file ~ /\.(lua|sql)$/) return "dash"
  if (file ~ /\.(html|vue|svelte|xml)$/) return "html"
  return ""
}
function is_comment(line, kind) {
  if (kind == "c") {
    if (line ~ /^[ \t]*(\/\/|\/\*|\*\/|\*[ \t]|\*$|\{[ \t]*\/\*)/) return 1
    return line ~ /[];,(){}>a-zA-Z0-9_][ \t]+\/\/[^\/]/ || line ~ /[ \t{]\/\*.*\*\//
  }
  if (kind == "hash") return line ~ /^[ \t]*#[^!]/ || line ~ /[^ \t][ \t]+#[ \t]/
  if (kind == "dash") return line ~ /^[ \t]*--/ || line ~ /[^ \t][ \t]+--[ \t]/
  if (kind == "html") return line ~ /<!--/
  return 0
}
function show(file, number, line) {
  sub(/^[ \t]+/, "", line)
  printf "%s:%d: %s\n", file, number, line
}'

git -c core.quotePath=false diff -U0 --no-color --no-ext-diff --src-prefix=a/ --dst-prefix=b/ "$BASE" -- |
  awk "$LIST"'
  left > 0 && /^\+/ { if (is_comment(substr($0, 2), kind)) show(file, number, substr($0, 2)); number++; left--; next }
  gone > 0 && /^-/ { gone--; next }
  /^\+\+\+ / { file = substr($0, 7); sub(/\t$/, "", file); kind = style(file); next }
  /^@@ / {
    split($2, old, ","); split($3, new, ",")
    gone = (old[2] == "" ? 1 : old[2]) + 0
    left = (new[2] == "" ? 1 : new[2]) + 0
    number = substr(new[1], 2) + 0
  }'

git -c core.quotePath=false ls-files --others --exclude-standard | while IFS= read -r file; do
  awk -v file="$file" "$LIST"' BEGIN { kind = style(file) } kind != "" && is_comment($0, kind) { show(file, FNR, $0) }' "$file"
done
