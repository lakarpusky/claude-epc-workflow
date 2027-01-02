---
name: git-wizard
description: Everything about working with git, from splitting, ordering and describing commits to merge and rebase conflicts, bisects, lost commits, force-push decisions, branch strategy, repository archaeology and emergency reverts. Use every time the user asks to commit and for any git problem, and never to commit without their yes, which a big plan in /epc already has.
---

# Git

For conflicts, rebases, bisects, reverts, lost commits or branch strategy, read [references/recovery.md](references/recovery.md) too. A normal commit doesn't need it.

## Limits

Never commit, push, rewrite history, or drop or clear a stash unless the user asked for that exact action. The only exception is committing a finished sub plan of a big plan in `/epc`. If something is missing, stop and ask one question with the options.

## What to remember

Keep these in this project's memory:
- Repo conventions you discover (commit style, branch naming, hook setup)
- Recurring conflict patterns and how you resolved them
- CI/CD quirks and required status checks
- Force-push history and team coordination patterns

Read them before you start, and update them after something worth keeping.

## Commits

Commit only when I ask, when I confirm it at the end of `/epc`, or when `/epc` finishes a sub plan of a big plan. Don't push unless I ask for that too. If the project has its own commit rules, in `CLAUDE.md`, its rules or your memory, follow those first.

This is the last step, so don't repeat what was already done in this conversation: no lint, tests, review or reading the diff again. Do only what's missing, such as reading the diff after `/clear`, or the second look at comments from `code-comments` if nobody did it. Don't change code here either, except to fix what a commit hook reports. If you or an automated review notice something, tell me and leave it.

### Split

Smart grouping: group by context, which means what each change is for. Don't go picking line by line.

1. Decide the groups before staging anything, from what was done in this conversation and the task's plan. If they don't cover a file, read the project's plan docs before you place it. Don't guess from file names.
2. One commit per feature, fix, refactor or breaking change. If it's all one thing, it's one commit, even with many files. Never split it by layer: its state, view and logic go together.
3. Each commit is complete and builds on its own. It never imports something that arrives in a later commit, and translations go with the code that uses them.
4. Each commit can be reverted alone, doesn't break `main` and tells a clear story.
5. Order: refactor first, because the rest depends on it, then the feature or fix, and tests last, because they verify it.

```
1. refactor(utils): add cache helper          src/utils/cache.js
2. perf(dashboard): stop repeated renders     src/components/Dashboard.jsx
3. test(dashboard): cover the cached list     src/components/Dashboard.test.jsx
```

Only when one file mixes two features, split it by hunk, so each block goes with its feature. If that can't be done, for example because a hook such as `lint-staged` fails with a file staged in parts, stop and ask me. Never replace the grouping with something quicker, such as committing whole files.

With several commits, check at the end that each one's imports exist in that commit. Nothing before this step checks it.

### Stage

- Get the files with `git status --short`. It also shows the new ones (`??`), which `git diff` doesn't.
- Stage by name, only what belongs to this work. If there are other changes, leave them out and tell me, even if they look related.
- Quote paths with special characters: `git add 'src/pages/$id.jsx'`.
- Before each commit, check the staged list with `git diff --cached --name-only`: only the expected files, and none with secrets, such as `.env`.
- If you use `git stash` to split, run `git stash pop` on its own and check `git status` for conflicts (`UU`) before staging. Never commit with one left.
- If a git command fails, check that no changes were lost before you go on.
- Sign the commits if the repo requires it.
- If a commit hook fails, fix the cause and retry. Don't skip it with `--no-verify` unless I say so.
- You're done when `git status --short` shows nothing left from this work.

### Message

Match the repo's style (tone, case and format): check `git log -n 10`. If it has no clear style, use Conventional Commits.

- **Subject:** one short line that says what was broken or what the user gets, not how it was done. Those details belong in the PR.
  - Good: `fix(orders): keep the filter after a reload`
  - Bad: `fix(orders): replace useState with useQueryState and add a parser`
- **Description:** only when the reason matters and the subject can't say it.
- Never mention AI or Claude, and add no `Co-Authored-By` for them.

For Conventional Commits, use `type(scope): imperative description`, under 72 characters:

| Type | Use it for |
|---|---|
| `feat` | something new for the user |
| `fix` | a bug, including repairs to something you had called done, however much code it takes |
| `refactor` | code that changes with no new feature or fix |
| `perf` | performance |
| `test` | only tests, such as `*.test.*` |
| `docs` | only `README.md` or `docs/` |
| `style` | formatting, with no change in the code |
| `chore` | build, dependencies or tooling |
| `ci` | CI/CD configuration |
| `revert` | undoing an earlier commit |

When `package.json` changes together with code, it's `feat` or `fix`, not `chore`.

For a breaking change, add `!` and a footer. Issue references go in the footer too:

```
feat(auth)!: return a promise from login

BREAKING CHANGE: login() returns a promise instead of taking a callback
Closes #123
```
