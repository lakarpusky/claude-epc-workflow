---
description: Analyze the project and fill in its CLAUDE.md from the project template.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(ls *), Bash(rg *), Bash(git log *), Bash(sort *), Bash(uniq *)
---

# Analyze the codebase

Fill in `~/.claude/templates/PROJECT-CLAUDE.md` for this project. That template owns the structure and the rules for what to leave out. Follow them, and keep the result under 150 lines.

If the project already has a `CLAUDE.md`, don't overwrite it. Show me the changes you propose and wait for approval.

## 1. Stack and entry points

```bash
ls
ls config src
ls packages apps
rg --files -g 'package.json' -g '!**/node_modules/**'
rg --files --hidden -g '.umirc.*' -g '*.config.*' -g 'tsconfig*.json' -g 'jsconfig.json' -g '.eslintrc*' -g '!**/node_modules/**'
```

Read `package.json`, the main config and the route file. In UmiJS, routes, theme and proxy usually live in `config/`. Find the entry points from the framework's conventions, not from file names alone. If it's a monorepo, ask which package first. Note the path aliases, the barrel files and how files are named.

## 2. State and data

```bash
rg -l "namespace:|createSlice|createStore|configureStore|createContext|atom\(" src
rg -l "umi-request|axios|fetch\(|useQuery|useSWR|useRequest" src
```

`namespace:` finds dva models. Read one model, one service and the shared request helper to learn how data moves.

## 3. Risk

```bash
rg -c "" src -g '*.{js,jsx,ts,tsx}' | sort -t: -k2 -rn | awk -F: '$2 > 400'
git log --since="90 days ago" --format= --name-only -- src | sort | uniq -c | sort -rn | awk '$1 >= 5'
rg -l "login|logout|token|session|payment|checkout" src
rg -oIN "from ['\"][^'\"]+['\"]" src -g '*.{js,jsx,ts,tsx}' | sort | uniq -c | sort -rn | awk '$1 >= 10'
```

Large files that change often are the riskiest, along with the ones many others import and the ones that handle sign-in or payments. Read the top few before you describe them.

## 4. Tests

```bash
rg --files -g '*.{test,spec}.{js,jsx,ts,tsx}' -g '!**/node_modules/**'
```

Note the runner, the render helper which critical paths have no tests, and any known flaky ones.

## Write it

- Use real paths and commands you saw. If you didn't confirm something, leave it out or ask.
- Always include **File risk map** and **Known issues / tech debt**, because `/debt-audit` reads them.
- Leave out anything Claude can learn by reading the code.
- If a rule applies only to some folders, propose a file in `.claude/rules/` with `paths` instead.
- Never read `.env` files.

Finish with the list of facts you couldn't confirm. `/debt-audit` is the next step.
