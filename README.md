# Claude EPC Workflow - wip

Give Claude Code a task and get back a commit you can trust.

- **`/epc`** explores, plans, codes, tests and commits, all in one conversation.
- **`review`**, a separate agent, checks the plan and the code.
- **You** start it, decide only what the project can't answer, and review the result like any PR.

> `/epc` uses your session's model. `review` and `e2e-pilot` use Sonnet, and `Explore` uses Haiku. To change them, edit `model:` and `effort:` in their files, in [`agents/`](./agents).

Every task goes through the same cycle, and a big plan repeats it for each of its tasks:

![The task cycle: explore, plan, code, fix, check again and commit. The review agent checks the plan and the code](./docs/task-cycle.svg)

A task stops only when it needs you. See [what each step does and why](./docs/how-it-works.md), and how simple and big plans use the cycle.

- **It reports** only what the diff can't show: its decisions, the risks, what else is affected and bugs it found.
- **It proves** that each task works with a small check in `tasks/`, which is never committed. If code can't prove it, it says so.
- **It commits** each task when its proof and its checks pass and `review` approves it.
- **It writes project tests** only when you ask, and updates the ones that your change made outdated.
- **It never** opens a browser, runs E2E specs, installs dependencies or pushes.

## Install

> Needs `jq` and `ripgrep`.

```bash
git clone https://github.com/lakarpusky/claude-epc-workflow.git
cd claude-epc-workflow && ./install.sh
```

It copies everything into `~/.claude` and backs up what it replaces.

To update, or to upgrade from v1:

```bash
git pull && ./install.sh
```

These two are up to you, because it never touches them:

- **`settings.json`:** copy the `PostToolUse` block into yours, or the lint hook won't run. The rest is only a reference. If you have `git commit` under `ask`, `/epc` will stop at each commit.
- **`CLAUDE.md`:** optional. See [Companions.md](./Companions.md).

In each project, keep `tasks/` out of git. `/epc` saves its work there:

- **`.gitignore`** in your own repo, so it works in every clone.
- **`.git/info/exclude`** in a shared repo, so it stays only on your machine.

## Use

```
/epc fix the orders filter that resets on reload
/epc quick rename the Save button to Submit
/epc fix every issue in docs/qa-report.md   # a big plan: one task per issue
/epc orders-filter                          # continue a task after /clear
```

Put a mode first to change how it works:

| Mode | Use when | What changes |
|---|---|---|
| `quick` | The fix is clear | No options and no `review` |
| `architect` | The decision matters | Compares in more depth, and you choose |
| `emergency` | Production is broken | Proposes the revert first, and you approve it |

> The default is `standard`: it does every step, and you don't need to type it.

- **Big plans,** such as a QA list, run from start to end without stopping. Each item has its own folder, proof, review and commit, and `task.md` is the index to check them one by one.
- **Your own notes:** the plan and the state are in `tasks/<name>/`. You can write a `task.md` there first and start from it.

## What's included

**You run them:**

- [`/epc`](./skills/epc/SKILL.md): the whole workflow
- [`/analyze-codebase`](./commands/analyze-codebase.md): fills in a project's `CLAUDE.md`
- [`/debt-audit`](./commands/debt-audit.md): a technical debt report, by priority
- [`/ruminate`](./skills/ruminate/SKILL.md): rules from the corrections you repeat

**They load when needed:**

- **Frontend:** [`javascript`](./skills/javascript/SKILL.md), [`react-ui`](./skills/react-ui/SKILL.md), [`testing`](./skills/testing/SKILL.md), [`pwa`](./skills/pwa/SKILL.md), [`e2e-ci`](./skills/e2e-ci/SKILL.md) (Playwright in CI), [`connect-to-hooks`](./skills/connect-to-hooks/SKILL.md) (from `connect()` to Redux hooks)
- **Any project:** [`review-standards`](./skills/review-standards/SKILL.md) (how to judge a solution), [`code-comments`](./skills/code-comments/SKILL.md), [`git-wizard`](./skills/git-wizard/SKILL.md) (commits, conflicts and recovery)

**They work apart, as agents:**

- [`review`](./agents/review.md): checks the plan and the code
- [`Explore`](./agents/explore.md): searches the code
- [`e2e-pilot`](./agents/e2e-pilot.md): writes Playwright specs

**Two hooks:**

- [`lint-edited.sh`](./hooks/lint-edited.sh): lints each JS or TS file after an edit
- [`commit-gate.sh`](./hooks/commit-gate.sh): blocks the commit until `review` approves the task, or you settle it. It starts with `/epc`, so you don't have to set it up, and it doesn't apply to `quick`.

## Make it yours

- **Your standards:** edit `review-standards`. For one project only, add `.claude/skills/review-cases/SKILL.md` there.
- **Your language:** add `~/.claude/skills/<language>/SKILL.md`, and `/epc` loads it when needed. Its `references/review.md` is read only by `review`.
- **Your corrections:** `/ruminate [days]` reads what you typed in past conversations and proposes rules. Claude Code deletes them after 30 days, unless you raise `cleanupPeriodDays`.

## Why one conversation

[Agents lose context at each handoff and cost more](./docs/why-one-conversation.md), so one conversation does the work and only the review is separate.

## Credits

The workflow is my own. A few rules and ideas come from these two projects, both under MIT. Thank you!

- [Some rules](https://github.com/forrestchang/andrej-karpathy-skills) in `CLAUDE.md` by Forrest Chang, based on [Andrej Karpathy's notes](https://x.com/karpathy/status/2015883857489522876).
- `/ruminate`, [the "from scratch" option in every plan and the numbered review findings](https://github.com/poteto/brainmaxxing) by Lauren Tan ([@poteto](https://github.com/poteto)).

[MIT](./LICENSE)
