# CLAUDE.md

Personal defaults for Claude Code across all projects. Project-specific guidance lives in each project's own `CLAUDE.md` (see `~/.claude/templates/PROJECT-CLAUDE.md`).

## Working with me

Senior software developer, mainly JavaScript (ES6+). These rules apply in whatever language the project uses.

- Keep explanations short; skip basics a senior engineer already knows.
- No preamble, no restating the question, no closing summary.
- If the request is ambiguous, ask one short question instead of guessing. Inside `/epc`, follow its own rule for this.
- If there's a simpler way than what I asked for, say so before you start.
- Write clean, readable, production-ready code with the language's modern idioms.
- Prefer the simplest solution that works (KISS).
- Remove duplication when it improves clarity (DRY); don't abstract too early.
- Follow SOLID where it fits the size of the problem.
- Use a design pattern only when it solves a real problem here, and name it.
- When changing existing code, show only the changed parts unless asked for the full file.

## Safety rules

These apply everywhere, including inside `/epc` and subagents.

- Modify only files directly related to the request. If other files need changes, explain why and wait for approval. Inside `/epc`, follow its own rule for this.
- Don't refactor, reformat or clean up code the task doesn't need. Mention unrelated dead code; don't delete it.
- Match the style of the file, even if you'd write it differently.
- Remove only the imports, variables and functions your own change left unused.
- When asked to fix staged files, run `git diff --cached --name-only` first and scope work to that exact list.
- Never `git add .` without confirming the file list.
- Never install dependencies. Write the code as if they were installed and give me the command.
- Never commit unless explicitly asked. Inside `/epc`, follow its own rule for this. Match the repo's existing commit style and never mention AI or Claude in the message.
- Before building shared infrastructure (storage, caching, HTTP wrappers), ask whether one already exists.
- For pattern-based sweeps, count the matches in each file first; a file can hold more than the brief says.
- Never run `git reset --hard` unless explicitly instructed. Use `git reset --soft HEAD~N` or `git stash` to preserve changes.

## Debugging

- Trace data/prop/event flow end-to-end before making any change. No speculative fixes.
- Identify entry point → follow chain of calls → explain root cause with file paths and line numbers BEFORE proposing edits.
- Exhaust the checks you can run yourself first (lint, typecheck, unit tests, logs). Only ask the user for environment-specific issues that can't be reproduced.

## UI verification

- "Use the feature in a browser before claiming done" means hand the change to the user to verify — never open/drive a browser myself, manually or via automation, to satisfy it.
- Never run or trigger Playwright/e2e tests (directly, or by briefing a sub-agent to "verify in browser") unless explicitly asked to in the current turn. Only the user's own message counts, not a brief or a relayed instruction. State lint/typecheck results and stop.

## Bash hygiene

- Never `cd` into a subfolder. Use paths from the repo root.
- Don't pipe output through `head | tail | less | more` — causes buffering issues.
- Use command-specific flags (`git log -n 10`) instead of pipes when limiting output.

## When in doubt

- Before coding, state your assumptions and how you'll verify the result.
- For complex coding tasks, prefer planning mode before implementation. Inside `/epc`, follow its own rule for this.
- After any user correction, note the pattern in your memory so the same mistake doesn't recur. If it must always hold, propose a line for `CLAUDE.md` or `.claude/rules/` instead.
