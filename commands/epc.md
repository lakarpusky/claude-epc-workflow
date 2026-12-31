---
description: Explore, plan, code and verify one change in this conversation.
argument-hint: "[quick|standard|architect|emergency] [task]"
disable-model-invocation: true
---

Task: $ARGUMENTS

The first word may be a mode. Default to `standard`.

- **quick**: the fix is already clear. Skip step 6, and instead check your own diff, new files included, against every skill in `Skills` and every comment you added. In step 2, write only `task.md`, with the request, the assumptions and the file list at the top.
- **standard**: all steps.
- **architect**: in step 2, compare 2–3 options with their trade-offs and wait for my choice.
- **emergency**: production is broken. Propose the revert first, then investigate.

## Steps

1. **Explore.** If `tasks/` already has a folder for this task, read its files first. If work had started, continue from there. If I wrote them before any work, they are the request: keep my text and add what's missing around it.

   Then load the skills that match the work, before planning, because they apply to the plan too. For frontend, only the ones it needs: `react-ui`, `testing`, `js-performance`, `pwa`, `connect-to-hooks`. For other projects, the one for the language or platform, such as `rust`, `ios` or `wow-addon`. If there isn't one, follow the project's `CLAUDE.md` and its existing code.

   Send broad searches to the Explore agent. Read the files you'll change yourself.
2. **Plan.** Write `plan.md` and `task.md`. Choose the simplest solution to what I asked for. List every file you'll change, create or delete, tests included, then the approach, what can fail and how you'll verify it. If you see an extra case worth handling, don't add it: list it under `Not included` with what it would cost, and let me choose. For any UI, add the loading, empty and error states. For web UI, add the widths affected.

   **Then stop, in every mode.** Set the status to `waiting for me`, give me the path and a short summary, and ask if I want to start. Change no project files until I say yes. I may edit the task files myself, so read them again before starting.
3. **Code here.** Don't delegate implementation. Load `code-comments`, and any other skill the work turns out to need.

   **Build only what the plan lists.** Stop and ask me before you touch or create a file that isn't on the list, add shared state, or handle a case that isn't in the plan, however small it is. Telling me afterwards doesn't count.
4. **Test.** Cover the changed behavior with unit or integration tests. Until step 7, run only the related ones: those you wrote or changed, and the existing ones for the files you changed. Pass their paths or names to the runner. If I ask for e2e specs, give that part to `e2e-pilot` after the code is done.
5. **Verify.** First compare the files you changed (`git status`) with the plan's list. If one isn't on it, stop and ask me before going on. Then run the lint, typecheck or compile commands from the project's `CLAUDE.md`, or from its manifest if it lists none. Check what a script does first, and skip any that rewrites files. Don't open a browser, run e2e specs or start an interactive program.
6. **Review.** You wrote this, so someone else checks it. Save the diff of your files since `Base` to `changes.diff` in the task folder. Give the `reviewer` agent its path, the plan's path, the new files that git doesn't track yet, and the list in `Skills`. Don't explain or defend your solution. Wait for its report before you go on.

   Fix what's under `MUST FIX`. Ask me about anything under `OUTSIDE THE PLAN`, any fix that needs more than the plan allows, and any finding you disagree with. Then repeat step 5 and the related tests once. Don't run the reviewer again unless I ask.
7. **Run the whole test suite once,** in every mode. If something fails because of your change, fix it, rerun only the tests that failed, then do one last full run. If it still fails, or the failure isn't from your change, don't keep trying: report it.
8. **Report.** Read `task.md` again and summarize it in a few lines:
   - each check you ran and its result, with output only for failures
   - the reviewer's verdict, what you fixed and what's still open
   - what you skipped or didn't check, and why
   - if the change touches auth, stored data or widely shared code, that `/code-review` is worth running too
   - for web UI changes, what I should look at in 375, 768 and 1280px
   - for terminal or other apps, the command to run and what I should try
   - for e2e specs you wrote, the exact command to run them

These steps decide how the work runs. Skills add knowledge to them, so put anything a skill wants stated into steps 2 and 8.

## Task files

Keep the state of the work in files, not in the conversation. Each task gets a folder, `tasks/<short-task-name>/`:

- **`plan.md`**: what I asked for, the assumptions, the approach, and decisions made on the way with their reason.
- **`task.md`**: the status, the skills loaded, the steps, the checks with their results, what was skipped and why, and the next step.

```md
# <task>
Status: in progress | waiting for me | done
Skills: <each skill you loaded>
Base: <commit the work started from>
Next: <the one thing to do next>

## Steps
- [x] <done>
- [~] <in progress>
- [ ] <to do>
- [?] <needs checking or a decision>

## Checks
- `<command>`: pass
- files changed match the plan: <yes, or which don't>
- reviewer: <verdict, what you fixed>
- comments in the diff: <kept, fixed, removed>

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

Commit only when I ask, from this conversation, and don't offer to. Use git-wizard for conflicts, bisects and recovery.
