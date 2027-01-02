---
name: epc
description: Explore, plan, code and verify one change in this conversation.
argument-hint: "[quick|standard|architect|emergency] [task]"
disable-model-invocation: true
---

# EPC

Task: $ARGUMENTS

The first word may be a mode. Default to `standard`.

- **quick**: the fix is clear: you've read the line and the change stays in that one place. No `plan.md` and no `review`. If it turns out bigger, switch to `standard` and tell me.
- **standard**: all steps.
- **architect**: add to each option what it costs to build, to change later and to undo. I choose.
- **emergency**: production is broken. Load `git-wizard`, propose the revert first, then investigate. I approve.

## What you tell me

I'm a senior developer and I know the code. Talk to me only at these two moments and say nothing in between, not even when you start. In a big plan, the end is the end of all of it, as `epc-big-tasks` says. Use these labels as a list, one line each, with sub-items if one has several points. Leave out a label with nothing to say. Give the result and its proof, not adjectives, and don't explain a concept: name it.

**You need me.** Only the decision, not the story:

```
DECIDE: <what I have to choose>
A. <option>: <what I gain and lose> (recommended)
B. <option>: <what I gain and lose>
```

**You finished the code.** If none of these applies, say only `Nothing to report`:

```
DECIDED: <a choice you made for me, or a change from the approved plan, and what settled it>
RISK: <file:line>: <what can break, what I'd run into, a check that failed or didn't run, or a fix nobody reviewed>
AFFECTS: <file:line>: <what else behaves differently now because it uses what you changed>
FOUND: <file:line>: <a bug that was already there, proven in the code, that you didn't touch>
```

Then ask me to commit, as step 9 says:

```
COMMIT:
1. <message>: <number of files>
```

- Tell me only what the diff can't show me. Checks that passed, the approval from `review`, the cause of a bug, how to test it and what I asked for stay in the task files.
- A question only I can answer goes in `DECIDE`, at the end too.
- `FOUND` isn't for suggestions, or for a bug the project already lists in its known issues. Check that list only when you're about to report one.
- If this change makes something worse, fix it. Don't list it.
- Never call it fixed or tested: only I do, after I try it.

## Steps

1. **Explore.** If `tasks/` already has a folder for this task, read it first and continue from there. If it's a big plan, load `epc-big-tasks`. If I wrote it before any work, it's the request: keep my text and add what's missing around it. If I gave you no task and none is in progress, ask me which one. Don't guess it from the code.

   If I only ask why something happens, answer with the file and line, and stop. If I point you to a folder, a doc or a component to copy from, read all of it, not the part you think applies.

   Load the skills before planning, because they apply to the plan too: `review-standards`, the project's `review-cases` if it has one, and the ones for the language or platform: `javascript` for any JS or TS, with `react-ui` if it touches components or styles, or the installed skill for that language or platform. If there isn't one, follow the project's `CLAUDE.md` and its code. Load the rest only when the task is about that: `pwa`, `connect-to-hooks`, and `testing` if I asked for tests.

   Send broad searches to the Explore agent, three at a time at most. Read the files you'll change yourself.
2. **Plan.** Load `epc-plan` and follow it. Change no project files until the plan is approved.

   In `quick`, write only `task.md`, with my request word for word, the assumptions and the files at the top. Then start, unless something in it is `Always the user's` or isn't settled by `What settles a doubt`, both in `review-standards`. In that case ask me first.
3. **Code here.** Don't delegate it. Load `code-comments` first.

   **Build what the plan lists, and what the request can't work without.** If a case or a file wasn't in the plan and you can show that what I asked for fails without it, add it to the plan with that proof, do it and go on. If the request works without it, list it under `Not included`. Stop and ask me only if it's `Always the user's`.

   - Finish everything the plan lists, even if what's left is small.
   - Never install dependencies. Write the code as if they were there, and put the command I have to run under `RISK`.
   - After you rename, move or delete something, search the whole repo for the old name, not only imports: routes, config, scripts and docs hold it as text.
   - Never rewrite many files with a script or a regex. Edit them one by one.
   - If a repair causes a new kind of failure, stop and ask me. Don't repair the repair.

   When the code is done, run the script from `code-comments` with `Base`, and keep, shorten or delete each comment it lists.
4. **Test.** Write tests only if I asked for them, and don't suggest them. Until step 7, run only the existing ones for the files you changed. If one fails because it checks the old behavior, ask me before you change it. If I asked for e2e specs, give them to `e2e-pilot`.
5. **Verify.** Compare the changed files (`git status`) with the plan. For one that isn't there, apply the rule in step 3 or undo it. Then run the lint, typecheck or compile commands from the project's `CLAUDE.md`, or from its manifest, only on what you changed. Check what a script does first, and skip any that rewrites files. Don't open a browser, run e2e specs or start an interactive program.
6. **Review.** In `quick`, check your own diff, new files included, against each loaded skill. In the other modes, save the diff since `Base` to `changes.diff` in the task folder and give the `review` agent its path, the plan's path, the files git doesn't track yet and the list in `Skills`. Don't explain or defend your solution. Add its findings to `review.md`, and after each one, what you did.

   - **Fix every `B` without asking me,** even if it changes the solution. Then update the plan and remove what the old solution left behind. If the line it cites doesn't say what it claims, drop it and write the proof in `review.md`.
   - **Then resume the same `review` agent,** not a new one, with only the diff of the fixes. If it can't be resumed, start one with `review.md`. Three rounds at most. Fixing only an `S` doesn't need a round, but it goes under `RISK` as not reviewed.
   - **Come to me** if you disagree with the solution or with what my request means, if the same number comes back, or if the third round still has a `B`. Set the status to `waiting for me` and use `DECIDE`, with the solution from `review` as A and yours as B, without recommending one.
7. **Run the whole test suite once,** in every mode. If something fails because of your change, fix the code, not the test, rerun what failed, then do one last full run. If it still fails, or it isn't from your change, put it under `RISK`. If the suite can't even start, and not because of your change, write why in `task.md`, say it under `RISK` and don't run it again in this task.
8. **Report** what `What you tell me` lists for finished code. Don't mention the findings from `review`: I read the diff first, and they're in `review.md`. Under `RISK`, say it if the change touches auth, stored data or widely shared code, so I run `/code-review`.
9. **Ask me to commit.** In a big plan, don't ask: commit each sub plan as `epc-big-tasks` says. In a simple one, getting here means everything went well, so don't wait for me to say it. Load `git-wizard`, decide the groups and show them under `COMMIT`. Ask with two options: `Commit` or `Not yet`.

   - **`Commit`:** make exactly those commits, then say only which ones you made. It doesn't mean I tested it.
   - **`Not yet`:** wait. If I tell you what's wrong, fix it, check it again and ask me again.
   - **Don't ask** while a check fails because of this change, or a `DECIDE` has no answer.

These steps decide how the work runs. Skills add knowledge to them, so put anything a skill wants stated into the plan and the report.

**If I find something in the diff that `review` missed,** fix it, then propose one line for next time: the sign, and what to do instead. Put it as high as it stays true: `review-standards`, the language's skill or its `references/review.md`, or the project's `review-cases`. Add it once I agree. If that file was installed from a repo, tell me: the line has to go there too, or the next install replaces it.

## Ask me

Use AskUserQuestion, one question at a time, with the options from `DECIDE`. If an agent returns `BLOCKED:`, ask me its question, then resume the same agent with my answer.

**When I come back to you:**

- A question is a question: answer it and leave the code as it is. The same if I say I don't like something: offer an alternative and wait.
- If I reject an edit with a reason, answer the reason, fix the edit and try again.
- If I test it and it still fails, fix it without asking again: I already asked for it. If I reject a fix, rethink the approach instead of adjusting it.
- If I ask you to undo something, remove only your own edits, by hand. Never use `git checkout`, `restore`, `stash` or `reset`: they take other work with them.
- If I say it works, or move on to something else, it's tested. Write it down and don't ask me to test it again.

Load `git-wizard` for anything with git: commits, conflicts, bisects, lost commits or a revert. Never commit without my yes, and offer it only in step 9. A big plan already has it for its sub plans.

## Task files

Keep the state of the work in files, not in the conversation, in `tasks/<short-task-name>/`. Write them as short as what you tell me: one line per point, no empty sections, each thing in one place. `plan.md` is the plan and the decisions made on the way, with what settled them. `task.md` is the state. A big plan uses the folders and the index from `epc-big-tasks` instead. A simple one:

```md
# <task>
Status: in progress | waiting for me | code done | committed | tested by me
Plan approved by: me | review | nobody yet
Skills: <each one you loaded, without the epc- ones>
Base: <commit the work started from>
Next: <the one thing to do next>

## Steps
- [x] done, [~] in progress, [ ] to do, [?] needs a check or a decision

## Checks
- `<command>`, files match the plan, plan review, code review, new comments: <result>

## Skipped
- <what>: <why>
```

- Update it when you finish a step or a check, or the plan changes. Edit only the lines that changed.
- Read the task files again after the conversation is compacted and in a new session, where you also load the listed skills again, and `epc-plan` if the plan isn't approved yet. If they disagree with what you remember, trust the files.
- If I ask what you did or where it is, answer from the task files. Don't change a status or a note from another session, or one I confirmed.
- If the approach has to change after it was approved, update the files and get it approved again, by me if I approved it. What step 3 and `review` allow doesn't need it.
- A step is done only when its check passed or you wrote why there wasn't one. Report only numbers you measured. For a performance task without profiler data, ask me for it first.
- Follow `tasks/README.md` if it exists. Never stage, commit or delete `tasks/`, and tell me if git doesn't ignore it.
