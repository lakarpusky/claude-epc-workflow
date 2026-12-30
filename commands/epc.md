---
description: Explore, plan, code and verify one change in this conversation.
argument-hint: "[quick|standard|architect|emergency] [task]"
disable-model-invocation: true
---

Task: $ARGUMENTS

The first word may be a mode. Default to `standard`.

- **quick**: the fix is already clear. Skip step 6. In step 2, write only `task.md`, with the request and the assumptions at the top.
- **standard**: all steps.
- **architect**: in step 2, compare 2–3 options with their trade-offs and wait for my choice.
- **emergency**: production is broken. Propose the revert first, then investigate.

## Steps

1. **Explore.** If `tasks/` already has a folder for this task, read its files first. If work had started, continue from there. If I wrote them before any work, they are the request: keep my text and add what's missing around it.

   Then load the skills that match the work, before planning, because they apply to the plan too. For frontend, only the ones it needs: `react-ui`, `testing`, `js-performance`, `pwa`, `connect-to-hooks`. For other projects, the one for the language or platform, such as `rust`, `ios` or `wow-addon`. If there isn't one, follow the project's `CLAUDE.md` and its existing code.

   Send broad searches to the Explore agent. Read the files you'll change yourself.
2. **Plan.** Write `plan.md` and `task.md`. Cover the files, the approach, what can fail and how you'll verify it. For any UI, add the loading, empty and error states. For web UI, add the widths affected.

   **Then stop, in every mode.** Set the status to `waiting for me`, give me the path and a short summary, and ask if I want to start. Change no project files until I say yes. I may edit the task files myself, so read them again before starting.
3. **Code here.** Don't delegate implementation. Load `code-comments`, and any other skill the work turns out to need.
4. **Test.** Cover the changed behavior with unit or integration tests, and run the affected ones. If I ask for e2e specs, give that part to `e2e-pilot` after the code is done.
5. **Verify.** Run the lint, typecheck or compile commands from the project's `CLAUDE.md`, or from its manifest if it lists none. Check what a script does first, and skip any that rewrites files. Don't open a browser, run e2e specs or start an interactive program.
6. **Review.** Run `/code-review` on the diff. Fix correctness findings, then repeat step 5 once.
7. **Report.** Read `task.md` again and summarize it in a few lines:
   - each check you ran and its result, with output only for failures
   - what you skipped or didn't check, and why
   - for web UI changes, what I should look at in 375, 768 and 1280px
   - for terminal or other apps, the command to run and what I should try
   - for e2e specs you wrote, the exact command to run them

These steps decide how the work runs. Skills add knowledge to them, so put anything a skill wants stated into steps 2 and 7.

## Task files

Keep the state of the work in files, not in the conversation. Each task gets a folder, `tasks/<short-task-name>/`:

- **`plan.md`**: what I asked for, the assumptions, the approach, and decisions made on the way with their reason.
- **`task.md`**: the status, the skills loaded, the steps, the checks with their results, what was skipped and why, and the next step.

```md
# <task>
Status: in progress | waiting for me | done
Skills: <each skill you loaded>
Next: <the one thing to do next>

## Steps
- [x] <done>
- [~] <in progress>
- [ ] <to do>
- [?] <needs checking or a decision>

## Checks
- `<command>`: pass

## Skipped
- <what>: <why>
```

- Write each assumption the approach depends on as one line, with the file and line or the doc link that proves it, or `NOT CHECKED`.
- Update `task.md` when a step starts or ends, a check runs or the plan changes. Edit the lines that changed; don't rewrite the file.
- Read the task files again before step 5, after the conversation is compacted, and when you continue in a new session. If they disagree with what you remember, trust the files.
- Add a skill to `Skills` only after you load it. In a new session, load the listed ones again before you continue.
- If the approach has to change after I approved it, update the files, stop and ask me again.
- A step is done only when its check passed or you wrote why there wasn't one.
- If `tasks/README.md` has its own rules, follow them. Never stage or commit `tasks/`, and tell me if git doesn't ignore it. Don't delete a task folder; I do that.

## Ask me first

Use AskUserQuestion, one question at a time, when:

- the request has more than one reasonable meaning
- it changes a public API or a shared contract
- it touches auth, encryption or access control
- it adds a dependency
- it can't be undone

If an agent returns `BLOCKED:`, ask me its question, then resume the same agent with my answer.

## Evidence

Report only numbers you measured. If you didn't measure something, say "not measured". For a performance task without profiler data, ask me for it before optimizing.

Commit only when I ask, from this conversation. Use git-wizard for conflicts, bisects and recovery.
