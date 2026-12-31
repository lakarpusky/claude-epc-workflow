# Claude EPC Workflow

One command that takes a change from the issue to the commit in Claude Code.

- **`/epc`** explores, plans, codes and tests, all in one conversation.
- **`review`**, a separate agent, checks the plan and the code.
- **You** decide only what the project can't answer, and confirm the commit.

> Built for `/model sonnet` and `/effort high` on a Pro plan.

![How a task runs: you type /epc and the issue, /epc explores, plans, codes and verifies, the review agent checks the plan and the code, and when it approves, /epc runs all the tests and asks you to confirm the commit](./docs/workflow.svg)

You only act in the green boxes.

- **It reports** only what the diff can't show: its decisions, the risks, what else is affected and bugs it found.
- **It writes tests** only when you ask.
- **It never** opens a browser, runs E2E specs, installs dependencies or commits without your yes.

> **Work in progress:** when a task ends with nothing to report, it will commit by itself.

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

- **`settings.json`:** copy the `PostToolUse` block into yours, or the lint hook won't run. The rest is only a reference.
- **`CLAUDE.md`:** optional. See [Companions.md](./Companions.md).

## Use

```
/epc fix the orders filter that resets on reload
/epc quick rename the Save button to Submit
```

| Mode | Use when |
|---|---|
| `quick` | The fix is clear. Skips the options and `review` |
| `standard` (default) | Most changes |
| `architect` | You want a deeper comparison and to choose yourself |
| `emergency` | Production is broken. Proposes the revert first |

- **Big tasks:** if a request holds several tasks in different contexts, it's split into parts, each with its own review and commit.
- **Continue later:** the plan and the state are saved in `tasks/<name>/`. Run `/clear`, then `/epc <name>`. You can also start from a `task.md` you wrote.

Keep `tasks/` out of git:

- **`.gitignore`** in your own repo, so it works in every clone.
- **`.git/info/exclude`** in a shared repo, so it stays only on your machine.

## What's included

| Type | Items |
|---|---|
| Frontend skills | `javascript`, `react-ui`, `testing`, `pwa`, `connect-to-hooks`, `e2e-ci` |
| General skills | `review-standards` (how to judge a solution), `code-comments`, `git-wizard` (commits, conflicts and recovery) |
| Only for `/epc` | `epc-plan`, `epc-big-tasks` |
| Agents | `review`, `Explore` (searches), `e2e-pilot` (writes Playwright specs) |
| Commands | `/epc`, `/analyze-codebase` (fills in `CLAUDE.md`), `/debt-audit`, `/ruminate` |
| Hook | Lints each JS or TS file after an edit |

## Make it yours

- **Your standards:** edit `review-standards`. For one project only, add `.claude/skills/review-cases/SKILL.md` there.
- **Your language:** add `~/.claude/skills/<language>/SKILL.md`, and `/epc` loads it when needed. Its `references/review.md` is read only by `review`.
- **Your corrections:** `/ruminate [days]` reads what you typed in past conversations and proposes rules. Claude Code deletes them after 30 days, unless you raise `cleanupPeriodDays`.
- **Models:** agents run on Sonnet, and `Explore` on Haiku. Change `model:` and `effort:` in each one.

## Why one conversation

Agents lose context at each handoff and cost more, so one conversation does the work and only the review is separate. [The sources](./docs/why-one-conversation.md).

## Credits

Some rules in `CLAUDE.md` come from [andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) (MIT) by Forrest Chang, based on [Andrej Karpathy's notes](https://x.com/karpathy/status/2015883857489522876).

`/ruminate`, the "from scratch" option in every plan and the numbered review findings are adapted from [brainmaxxing](https://github.com/poteto/brainmaxxing) (MIT) by Lauren Tan ([@poteto](https://github.com/poteto)). Thank you!

[MIT](./LICENSE)
