# Claude EPC Workflow

Explore, plan, code and verify frontend changes in Claude Code. One command runs the workflow in your main conversation, skills add knowledge when it's needed, and agents handle isolated work.

## How it works

| Part | Role |
|---|---|
| `/epc` | Runs one change from exploration to review |
| Skills | React, testing, performance, PWA, E2E in CI, `connect()` migration, comments |
| Agents | `Explore` searches, `git-wizard` recovers, `e2e-pilot` writes Playwright specs |
| Hook | Lints each file right after Claude edits it |

Code is written in the main conversation, so planning, coding and testing share context.

## Install

Needs `jq` for the hook and `ripgrep` for the project commands.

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

Then copy the `PostToolUse` block from `settings.json` into your own settings. The hook doesn't run without it.

### Upgrading from v1

Remove the agents that are now skills, or both versions will run together:

```bash
rm ~/.claude/agents/{react-virtuoso,javascript-specialist,test-sentinel,pwa-architect}.md
rm ~/.claude/hooks/verify-frontend.sh
```

If you installed `karpathy-guidelines`, you can remove it too. Its principles are now in [CLAUDE.md](./CLAUDE.md).

## Usage

```
/epc [mode] [task]
```

| Mode | Use when |
|---|---|
| `quick` | The fix is already clear |
| `standard` (default) | Most changes |
| `architect` | You want options compared before choosing |
| `emergency` | Production is broken |

It asks before changing more than 3 files, never opens a browser or runs E2E specs, and commits only when you ask.

## New project

1. Run `/analyze-codebase` to fill in a `CLAUDE.md` from the template.
2. Run `/debt-audit` for a prioritized report.
3. Put rules for one part of the code in `.claude/rules/` with `paths`.

## Settings

`settings.json` (user) and `settings.local.json` (project) are references to compare with your own, not to copy whole.

Personal defaults and the project template are described in [COMPANIONS.md](./COMPANIONS.md).

## Scope

**Covered:** frontend JavaScript and TypeScript, React, Jest and React Testing Library, Playwright E2E and its CI pipelines, Progressive Web Apps, and Git recovery.

**Not covered:** backend beyond JavaScript basics, Vue, Svelte, Angular, Cypress, infrastructure, native and cross-platform mobile, and games.

## Credits

Some rules in `CLAUDE.md` come from Forrest Chang's [andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) (MIT), based on [Andrej Karpathy's notes on LLM coding](https://x.com/karpathy/status/2015883857489522876).

## License

[MIT](./LICENSE)
