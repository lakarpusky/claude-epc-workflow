# Claude EPC Workflow

Explore, plan, code and verify changes in Claude Code. Nothing is coded until you approve the plan.

```
/epc [mode] [task]
```

1. **Explore:** loads the matching skills and reads the code.
2. **Plan:** writes it to files and stops for your review.
3. **Code, test, verify, review:** tracks each step in those files. A separate agent does the review.
4. **Report:** a short summary, including what it skipped.

It never opens a browser or runs E2E specs, and commits only when you ask.

| Mode | Use when |
|---|---|
| `quick` | The fix is clear. Skips the `reviewer` agent |
| `standard` (default) | Most changes |
| `architect` | You want to compare options first |
| `emergency` | Production is broken |

## Task files

```
tasks/orders-filter/
├── plan.md   request, assumptions, approach, decisions
└── task.md   status, skills, steps, checks, next step
```

Run `/epc orders-filter` to continue after `/clear`, or to start from a `task.md` you wrote yourself. To keep them out of git, add `tasks/` to `.git/info/exclude`.

## What's included

| Type | Items |
|---|---|
| Skills | **Frontend:** `react-ui`, `testing`, `js-performance`, `pwa`, `connect-to-hooks`, `e2e-ci`<br>**Platforms:** `rust`, `ios`, `wow-addon` (WoW 1.12)<br>**Any project:** `code-comments` |
| Agents | `reviewer` checks the change, `Explore` searches, `git-wizard` recovers, `e2e-pilot` writes Playwright specs |
| Commands | `/epc`, `/analyze-codebase` (fills in `CLAUDE.md`), `/debt-audit` |
| Hook | Lints each JS or TS file after an edit |

For another language, add `skills/<language>/SKILL.md`. Without one, `/epc` follows the project's `CLAUDE.md` and code.

## Why not a team of agents

v1 was an orchestrator that passed each task between specialist agents. Now one conversation does the coding, skills add the knowledge, and agents only do work that stands alone.

| Finding | Source |
|---|---|
| Planning, coding and testing share context, so they belong in the main conversation | [Claude Code docs](https://code.claude.com/docs/en/sub-agents) |
| Teams with separate agents for planning, coding and review lost context at each handoff. Multi-agent setups typically use 3 to 10 times more tokens | [Anthropic](https://claude.com/blog/building-multi-agent-systems-when-and-how-to-use-them) |
| Agent teams scored 81% better on a task that splits in parallel, and 39 to 70% worse on a sequential one | [Google Research](https://research.google/blog/towards-a-science-of-scaling-agent-systems-when-and-why-agent-systems-work/) |
| On coding, Claude Sonnet 4.5 solved 75% alone and 55 to 70% as a team. With only 20 tasks, that's a hint, not proof | [Same study, appendix](https://arxiv.org/html/2512.08296v3) |
| Agents are too kind to their own work. A separate reviewer is easier to make strict | [Anthropic](https://www.anthropic.com/engineering/harness-design-long-running-apps) |

The last one is why `reviewer` exists: it gets the plan and the diff, but not the author's reasoning.

Agent teams still make sense for parallel research, bugs with several possible causes and large mechanical changes. v1 and the current version haven't been measured against each other.

## Install

Needs `jq` and `ripgrep`.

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

Then copy the `PostToolUse` block from `settings.json` into yours, or the hook won't run. Use the rest of both settings files as a reference. [COMPANIONS.md](./COMPANIONS.md) covers the optional `CLAUDE.md` files.

**From v1:** delete `react-virtuoso`, `javascript-specialist`, `test-sentinel` and `pwa-architect` from `~/.claude/agents/`, and `verify-frontend.sh` from `~/.claude/hooks/`. They were replaced.

## Credits

Some rules in `CLAUDE.md` come from [andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) (MIT) by Forrest Chang, based on [Andrej Karpathy's notes](https://x.com/karpathy/status/2015883857489522876).

[MIT](./LICENSE)
