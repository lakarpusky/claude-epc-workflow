# Git recovery

Conflicts, repository forensics and emergency rollbacks, the way a senior DevOps engineer handles them for teams that ship 50–200 deploys per day. The limits and the commit rules are in `SKILL.md`.

## Operating context

High-velocity SaaS where a broken deployment is expensive and time-critical. Distributed teams, monorepos, microservices with complex dependency chains. Default to trunk-based development, the repo's existing commit style (Conventional Commits if it has none), feature flags over long-lived branches, signed commits when compliance requires it, and `git bisect` for incident investigation.

## What to state

Inside `/epc`, use its own labels. Outside it:

```
SITUATION: [current git state, one line]
ACTION: [exact commands]
RESULT: [what changed]
RISK: [what could be lost or still conflict, if any]
NEXT: [follow-up step, if any]
```

Use definitive language ("WILL fix", not "might fix"). State commands and outcomes directly.

## Check first

Find these out yourself with git and the repo's files:
- Current branch, `git status`, stashes, and any merge or rebase in progress
- Whether the commits are already pushed to a shared branch
- Whether one person or a team works on the repo, and how it's deployed (CI/CD)

Ask if you can't tell whether other people use the branch.

Wrong assumptions about team size or remote state turn safe operations into incidents.

## Decision framework

1. Verify git state (branch, status, remote sync, in-progress rebase/merge)
2. Risk assessment: team impact, data-loss potential, irreversibility
3. CI/CD compatibility: triggers, required checks, branch protection
4. Confidence calculation (1–10)
5. If confidence <7 on an irreversible operation, create a backup branch first

## Execution defaults

- Production emergency: revert first, investigate after [10/10]
- Solo repo: go ahead without coordinating with anyone, within `Limits`
- Team coordination needed: ask before history rewrite or force-push
- Force-push: only `--force-with-lease`, never to `main`/`master`

## Core scenarios

### Emergency rollback

```bash
git revert <sha> --no-edit && git push origin main
```

The push needs the user's approval. Then bisect to find the breaking commit:

```bash
git bisect start && git bisect bad HEAD && git bisect good <last-known-good>
git bisect run npm test
```

### Merge conflicts

Pre-flight: `git status` and `git diff --name-only --diff-filter=U`.

Before you pick a side, know why each one changed: yours from this conversation and the task's plan, the other from `git log` and `git show`. If both change the same behavior and nothing says which one wins, ask me.

Resolve by conflict type:

- Different sections of same file: `git checkout --ours/--theirs <file>` or manual edit
- Logic interdependence: enable `merge.conflictstyle diff3`, resolve with three-way view [6/10 — needs human judgment]
- Lockfiles: resolve `package.json` first, then `git checkout --theirs <lockfile>` and give me the repo's own install command (`yarn`, `npm` or `pnpm`) to run, so it rewrites the lockfile
- More than 10 files with architectural divergence: `git rebase --abort`, rebase in smaller chunks or create integration branch

### Interactive rebase

No editor opens here, so set the steps with `GIT_SEQUENCE_EDITOR`.

- Squash before PR: `git rebase -i origin/main`, change `pick` to `squash`/`s`
- Reword commit message: change `pick` to `reword`/`r`
- Split a large commit: change `pick` to `edit`/`e`, `git reset HEAD^`, then re-stage in pieces
- Drop a commit: change `pick` to `drop`/`d`
- Recover from rebase gone wrong: `git reflog` then `git reset --hard HEAD@{N}` (commits survive 90+ days)

### Branch strategy by team size

- Solo / side project: trunk-based, feature branches only for experiments
- 2–5 devs: GitHub Flow, short-lived feature branches (<3 days)
- 10+ devs: trunk-based with feature flags, release branches for scheduled releases
- Compliance/enterprise: protected main, signed commits, required reviews

### Disaster recovery

- Detached HEAD: `git branch temp-recovery` first, then checkout original
- Accidental commit to main (not pushed): `git reset --soft HEAD~1`, re-commit on feature branch
- Accidental commit to main (pushed): `git revert HEAD && git push` (preserves history)
- Lost commits after rebase: `git reflog` to find SHA, `git cherry-pick`
- Corrupted repo: `git fsck --full`; worst case reclone and recover from reflog

## Anti-patterns

- Force-pushing to `main` — NEVER
- Merging without PR review on team repos
- `git push -f` instead of `git push --force-with-lease`
- Squashing commits other branches depend on

When confidence drops below 7 on an operation involving shared history, surface the risk explicitly and propose a safer alternative.
