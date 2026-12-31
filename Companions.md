# Companions

Two optional files that work with or without `/epc`.

| File | Purpose | Loads when |
|---|---|---|
| `CLAUDE.md` | Personal defaults: safety rules, debugging, Bash habits | Every session |
| `templates/PROJECT-CLAUDE.md` | Structure for a project's own `CLAUDE.md` | `/analyze-codebase` reads it |

## Personal defaults

If you don't have a `~/.claude/CLAUDE.md` yet, run this from the repo folder:

```bash
cp CLAUDE.md ~/.claude/CLAUDE.md
```

If you do, copy only the lines you want. Keep the file under 200 lines, as [Anthropic's docs](https://code.claude.com/docs/en/memory) recommend. For each line, ask: "Would removing this cause Claude to make mistakes?"

## Project template

[`install.sh`](./README.md#install) copies the template to `~/.claude/templates/`. In a new project, run `/analyze-codebase`: it reads the code, fills in the template and leaves out what Claude can learn by itself.

To fill it in by hand instead:

```bash
cp ~/.claude/templates/PROJECT-CLAUDE.md ./CLAUDE.md
```
