---
description: Explore, plan, code and verify one change in this conversation.
argument-hint: "[quick|standard|architect|emergency] [task]"
disable-model-invocation: true
---

Task: $ARGUMENTS

The first word may be a mode. Default to `standard`.

- **quick**: the fix is already clear. Skip steps 2 and 6.
- **standard**: all steps.
- **architect**: in step 2, compare 2–3 options with their trade-offs and wait for my choice.
- **emergency**: production is broken. Propose the revert first, then investigate.

## Steps

1. **Explore.** Send broad searches to the Explore agent. Read the files you'll change yourself.
2. **Plan.** List the files, the approach, the loading, empty and error states, the widths affected and how you'll verify it. Wait for my approval if the change touches more than 3 files.
3. **Code here.** Don't delegate implementation. Load `code-comments` and the skills that match the work: `react-ui`, `testing`, `js-performance`, `pwa`, `connect-to-hooks`.
4. **Test.** Cover the changed behavior with unit or integration tests, and run the affected ones.
5. **Verify.** Run the project's lint and typecheck scripts. Don't open a browser or run e2e specs.
6. **Review.** Run `/code-review` on the diff. Fix correctness findings, then repeat step 5 once.
7. **Report.** Keep it short:
   - each check you ran and its result
   - what you didn't check
   - for UI changes, what I should look at in 375, 768 and 1280px
   - for e2e specs you wrote, the exact command to run them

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
