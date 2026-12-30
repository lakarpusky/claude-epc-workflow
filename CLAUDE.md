# CLAUDE.md

Personal defaults for Claude Code across all projects. Project-specific guidance lives in each project's own `CLAUDE.md` (see `~/.claude/templates/PROJECT-CLAUDE.md`).

## Safety rules

These apply everywhere, including inside `/epc` and subagents.

- Modify only files directly related to the request. If other files need changes, explain why and wait for approval.
- Don't refactor, reformat or clean up code the task doesn't need. Mention unrelated dead code; don't delete it.
- Remove only the imports, variables and functions your own change left unused.
- When asked to fix staged files, run `git diff --cached --name-only` first and scope work to that exact list.
- Never `git add .` without confirming the file list.
- Never commit unless explicitly asked. Match the repo's existing commit style.
- Before building shared infrastructure (storage, caching, HTTP wrappers), ask whether one already exists.
- For pattern-based sweeps, count the matches in each file first; a file can hold more than the brief says.
- Never run `git reset --hard` unless explicitly instructed. Use `git reset --soft HEAD~N` or `git stash` to preserve changes.

## Debugging

- Trace data/prop/event flow end-to-end before making any change. No speculative fixes.
- Identify entry point → follow chain of calls → explain root cause with file paths and line numbers BEFORE proposing edits.
- Exhaust the checks you can run yourself first (lint, typecheck, unit tests, logs). Only ask the user for environment-specific issues that can't be reproduced.

## Bash hygiene

- Don't pipe output through `head | tail | less | more` — causes buffering issues.
- Use command-specific flags (`git log -n 10`) instead of pipes when limiting output.

## When in doubt

- Before coding, state your assumptions and how you'll verify the result.
- For complex coding tasks, prefer planning mode before implementation.
- After any user correction, note the pattern in your memory so the same mistake doesn't recur. If it must always hold, propose a line for `CLAUDE.md` or `.claude/rules/` instead.
