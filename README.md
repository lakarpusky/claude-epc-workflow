# Claude EPC Workflow

Explore, plan, code and verify changes in Claude Code. Nothing is coded until you approve the plan.

> Built for `/model sonnet` and `/effort high` on a Pro plan.

1. **Explore:** loads the matching skills and reads the code.
2. **Plan:** writes it to files and stops for your review.
3. **Code, test, verify, review:** tracks each step in those files.
4. **Report:** a short summary, including what it skipped.

It never opens a browser or runs E2E specs, and commits only when you ask.

## Install

> Needs `jq` and `ripgrep`.

```bash
git clone https://github.com/lakarpusky/claude-epc-workflow.git /tmp/claude-epc
mkdir -p ~/.claude/{agents,commands,hooks,skills,templates}
cp /tmp/claude-epc/agents/*.md ~/.claude/agents/
cp /tmp/claude-epc/commands/*.md ~/.claude/commands/
cp -R /tmp/claude-epc/skills/. ~/.claude/skills/
cp /tmp/claude-epc/templates/*.md ~/.claude/templates/
cp /tmp/claude-epc/hooks/lint-edited.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/lint-edited.sh
```

> Then copy the `PostToolUse` block from `settings.json` into yours, or the hook won't run.

The rest of the settings are only a reference. [COMPANIONS.md](./COMPANIONS.md) covers the optional `CLAUDE.md` files.

## Use

```
/epc [mode] [task]
/epc fix the orders filter that resets on reload
/epc quick rename the Save button to Submit
```

| Mode | Use when |
|---|---|
| `quick` | The fix is clear. Skips the `reviewer` agent |
| `standard` (default) | Most changes |
| `architect` | You want to compare options first |
| `emergency` | Production is broken |

### Task files

```
tasks/orders-filter/
├── plan.md   request, assumptions, approach, decisions
└── task.md   status, skills, steps, checks, next step
```

Run `/epc orders-filter` to continue after `/clear`, or to start from a `task.md` you wrote.

> Add `tasks/` to `.git/info/exclude` to keep it out of git.

## What's included

| Type | Items |
|---|---|
| Frontend skills | `react-ui`, `testing`, `js-performance`, `pwa`, `connect-to-hooks`, `e2e-ci` |
| Platform skills | `rust`, `ios`, `wow-addon` (WoW 1.12) |
| General skill | `code-comments` |
| Agents | `reviewer` checks the change, `Explore` searches, `git-wizard` recovers, `e2e-pilot` writes Playwright specs |
| Commands | `/epc`, `/analyze-codebase` (fills in `CLAUDE.md`), `/debt-audit` |
| Hook | Lints each JS or TS file after an edit |

- **Models:** the agents run on Sonnet, and `Explore` on Haiku. Change them with `model:` and `effort:` in each agent.
- **Other languages:** add `skills/<language>/SKILL.md`. Without one, `/epc` follows the project's `CLAUDE.md` and code.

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

## Upgrading from v1

```bash
rm ~/.claude/agents/{react-virtuoso,javascript-specialist,test-sentinel,pwa-architect}.md
rm ~/.claude/hooks/verify-frontend.sh
```

## Credits

Some rules in `CLAUDE.md` come from [andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) (MIT) by Forrest Chang, based on [Andrej Karpathy's notes](https://x.com/karpathy/status/2015883857489522876).

[MIT](./LICENSE)
