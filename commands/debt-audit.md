---
description: Scan the codebase for technical debt and write a prioritized report.
argument-hint: "[code-quality|tests|dependencies|design|documentation|infrastructure|performance|quick|compare]"
allowed-tools: Read, Grep, Glob, Bash(ls *), Bash(rg *), Bash(git log *), Bash(sort *), Bash(uniq *)
disallowed-tools: Edit
disable-model-invocation: true
---

# Technical debt audit

Scope: $ARGUMENTS

- No argument: all seven categories.
- A category name: only that one.
- `quick`: the top 5 items, in the reply, with no report file.
- `compare`: what changed since `tasks/debt-audit-report.md`.

Report, don't fix. The only file you may write is `tasks/debt-audit-report.md`. If it exists and you aren't running `compare`, ask before replacing it.

## 1. Context

Read `package.json` or its equivalent, the lint, test and CI config, and `CLAUDE.md`. Use its File risk map and Known issues to judge how critical each file is. If there's no `CLAUDE.md`, suggest `/analyze-codebase` first. Adapt the commands below to the stack.

## 2. Snapshot

```bash
rg -c "" src -g '*.{js,jsx,ts,tsx}' | sort -t: -k2 -rn | awk -F: '$2 > 400'
git log --since="90 days ago" --format= --name-only -- src | sort | uniq -c | sort -rn | awk '$1 >= 5'
git log --since="90 days ago" -i --grep="fix" --grep="hotfix" --format= --name-only -- src | sort | uniq -c | sort -rn | awk '$1 >= 3'
```

## 3. Categories

- **Code quality**: files over 1000 lines, 4 or more levels of nesting, functions over 200 lines, duplicated logic, `TODO`, `FIXME` and `HACK`
- **Tests**: critical paths without tests, skipped or flaky tests, test files against source files, coverage if the project already measures it
- **Dependencies**: known vulnerabilities (`npm audit` or the stack's equivalent), deprecated or unused packages, major versions behind
- **Design**: circular imports, files with 15 or more imports, components over 500 lines or doing several jobs, the same problem solved in different ways
- **Documentation**: outdated README, commented-out code, unexplained workarounds, missing types or PropTypes where the project uses them
- **Infrastructure**: outdated runtimes, missing CI checks, scattered environment config
- **Performance**: heavy imports or ones that can't be tree-shaken, unbounded caches, base64 files in state, repeated or chained requests, large components without memoization, large lists without virtualization

Open the file before you report it. If it looks like a deliberate shortcut, say so: it may be worth keeping. Mark anything you couldn't confirm as "needs verification".

## 4. Severity

**CRITICAL** isn't a score. Use it only for an exploitable vulnerability in shipped code, data loss or a production crash, with evidence.

For everything else: `score = churn × criticality × test gap`

| Factor | Scale |
|---|---|
| Churn | 1 (rarely changes) to 5 (changes most weeks) |
| Criticality | 1 (safe) to 5 (breaks the app) |
| Test gap | 1 well tested, 1.5 partly tested, 2 untested |

**HIGH** is 20 or more, **MEDIUM** is 8 to 19.5, **LOW** is under 8. Show the three factors so I can challenge them. A vulnerable dependency that isn't exploitable here is HIGH or MEDIUM, with the reason.

## 5. Report

Write to `tasks/debt-audit-report.md`:

1. Summary: counts by severity and the three items to fix first
2. Top 10: severity, file, problem, impact, fix, rough effort
3. Full list, grouped by category
4. Suggested order of work, with the total effort
5. Recommended `CLAUDE.md` updates: ready-to-paste lines for Known issues and File risk map. Don't edit `CLAUDE.md`.
6. Numbers to compare next time: coverage, files over 1000 lines, critical vulnerabilities, major versions behind and `TODO` count

Report only numbers you measured, and label effort as an estimate. In the reply, give the counts, the top three and the report path.
