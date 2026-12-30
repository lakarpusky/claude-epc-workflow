# Claude EPC Workflow

Explore, plan, code and verify changes in Claude Code. Nothing is coded until you approve the plan.

```
/epc [mode] [task]
```

1. **Explore:** loads the matching skills and reads the code.
2. **Plan:** writes it to files and stops for your review.
3. **Code, test, verify, review:** tracks each step in those files.
4. **Report:** a short summary, including what it skipped.

It never opens a browser or runs E2E specs, and commits only when you ask.

| Mode | Use when |
|---|---|
| `quick` | The fix is clear. Skips code review |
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
| Agents | `Explore` searches, `git-wizard` recovers, `e2e-pilot` writes Playwright specs |
| Commands | `/epc`, `/analyze-codebase` (fills in `CLAUDE.md`), `/debt-audit` |
| Hook | Lints each JS or TS file after an edit |

For another language, add `skills/<language>/SKILL.md`. Without one, `/epc` follows the project's `CLAUDE.md` and code.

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
