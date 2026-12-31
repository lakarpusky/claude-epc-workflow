# Claude EPC Workflow

Explore, plan, code and verify changes in Claude Code. Nothing is coded until the plan is approved: by `review` when it's clear, by you when there's something to decide.

> Built for `/model sonnet` and `/effort high` on a Pro plan.

1. **Explore:** loads the matching skills and reads the code.
2. **Plan:** compares options and recommends one. `review` checks it against your request and the code. You get only what your words, the project's rules and its code don't answer.
3. **Code, check, review:** `/epc` fixes what `review` finds, three rounds at most. When `review` approves, `/epc` runs all the tests. If they disagree, you decide.
4. **Report:** only what the diff can't show you: what it decided, the risks, what else is affected and bugs it found.
5. **Commit:** groups the changes by what they're for, shows you the messages and asks. You read the diff and confirm, or say what's wrong and it fixes it and asks again.

It never opens a browser, runs E2E specs or installs dependencies. It writes tests only when you ask, and never commits without your yes.

> **Work in progress:** auto-commit. When a task ends with nothing to report, `/epc` will commit it by itself, with nothing left for you to check. For now, it asks you first.

## Install

> Needs `jq` and `ripgrep`.

```bash
git clone https://github.com/lakarpusky/claude-epc-workflow.git
cd claude-epc-workflow && ./install.sh
```

It copies everything into `~/.claude`, backs up what it replaces, and leaves your settings and `CLAUDE.md` alone.

> Then copy the `PostToolUse` block from `settings.json` into yours, or the lint hook won't run.

To update, or to upgrade from v1:

```bash
git pull && ./install.sh
```

The rest of the settings are only a reference. [COMPANIONS.md](./COMPANIONS.md) covers the optional `CLAUDE.md` files.

## Use

```
/epc [mode] [task]
/epc fix the orders filter that resets on reload
/epc quick rename the Save button to Submit
```

| Mode | Use when |
|---|---|
| `quick` | The fix is clear. Skips the options and `review`, and starts by itself unless it has a question |
| `standard` (default) | Most changes |
| `architect` | You want a deeper comparison and to choose yourself |
| `emergency` | Production is broken |

### How it runs

![How a task runs: you type /epc and the issue, /epc explores, plans, codes and verifies, the review agent checks the plan and the code, and when it approves, /epc runs all the tests and asks you to confirm the commit](./docs/workflow.svg)

You only act in the green boxes. `quick` skips `review`, and `architect` and `emergency` always stop at `DECIDE`.

### Big tasks

A request that holds several tasks in different contexts is split into parts. Each one works on its own, gets its own review and commit, and waits for you to read the diff. Then run `/clear` and `/epc <task>` to start the next one with a clean context.

### Task files

```
tasks/orders-filter/
├── plan.md     request, options, files, decisions
├── task.md     status, skills, steps, checks, next step
└── review.md   what `review` found
```

Run `/epc orders-filter` to continue after `/clear`, or to start from a `task.md` you wrote.

> Add `tasks/` to `.git/info/exclude` to keep it out of git.

## What's included

| Type | Items |
|---|---|
| Frontend skills | `javascript`, `react-ui`, `testing`, `pwa`, `connect-to-hooks`, `e2e-ci` |
| General skills | `review-standards` (how to judge a solution), `code-comments`, `git-wizard` (commits, conflicts, bisects and recovery) |
| Only for `/epc` | `epc-plan`, `epc-big-tasks` |
| Agents | `review` checks the plan and does the final PR review, `Explore` searches, `e2e-pilot` writes Playwright specs |
| Commands | `/epc`, `/analyze-codebase` (fills in `CLAUDE.md`), `/debt-audit`, `/ruminate` |
| Hook | Lints each JS or TS file after an edit |

- **Models:** the agents run on Sonnet, and `Explore` on Haiku. Change them with `model:` and `effort:` in each agent.
- **Your standards:** edit `review-standards`, which the plan and `review` both use. A language skill can add `references/review.md`, which only `review` reads. For what only applies to one project, add `.claude/skills/review-cases/SKILL.md` there.
- **Corrections you repeat:** `/ruminate [days]` reads what you typed in the project's past conversations and proposes rules. Claude Code deletes conversations after 30 days, unless you raise `cleanupPeriodDays`.
- **Other languages:** add `~/.claude/skills/<language>/SKILL.md` and `/epc` loads it when the task needs it. Without one, `/epc` follows the project's `CLAUDE.md` and code.

## Why not a team of agents

v1 passed each task between specialist agents. Now one conversation writes the code and a separate agent reviews it.

| Finding | Source |
|---|---|
| Planning, coding and testing belong in one conversation | [Claude Code docs](https://code.claude.com/docs/en/sub-agents) |
| Agents lose context at each handoff and use 3–10× more tokens | [Anthropic](https://claude.com/blog/building-multi-agent-systems-when-and-how-to-use-them) |
| With 2025 models, teams won on parallel tasks (+81%) and lost on sequential ones (−39 to −70%) | [Google Research](https://research.google/blog/towards-a-science-of-scaling-agent-systems-when-and-why-agent-systems-work/) |
| With newer models, such as Claude Sonnet 5, one agent matches or beats teams, usually for less | [Cambridge and Google, Dec 2026](https://arxiv.org/abs/2612.28759) |
| Parallel coding agents add 1–5 points at up to 3.8× the cost, more on hard tasks | [Lyu et al., Nov 2026](https://arxiv.org/abs/2611.33893) |
| Agents are too kind to their own work | [Anthropic](https://www.anthropic.com/engineering/harness-design-long-running-apps) |

Teams still fit parallel research and large mechanical changes. v1 and this version weren't compared directly.

## Credits

Some rules in `CLAUDE.md` come from [andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) (MIT) by Forrest Chang, based on [Andrej Karpathy's notes](https://x.com/karpathy/status/2015883857489522876).

`/ruminate`, the "from scratch" option in every plan and the numbered review findings are adapted from [brainmaxxing](https://github.com/poteto/brainmaxxing) (MIT) by Lauren Tan ([@poteto](https://github.com/poteto)). Thank you!

[MIT](./LICENSE)
