---
name: epc-big-tasks
description: "Only for /epc: how to work through a list of issues, or a request that holds several tasks, from start to end without stopping."
user-invocable: false
---

# Big plans

A big plan is a main goal made of sub plans. Each sub plan is a task, with one result that can be checked on its own: that's its context. Work on each one like a simple plan, one at a time, and don't stop between them.

## Split it

- **I gave you a list,** such as a QA report: each item is a sub plan, even if it has several causes. Keep my order and my numbers.
- **One request holds several tasks:** split it yourself, without showing me. Put first what the others need. Each one works on its own, with nothing half done. If it can't, join it to the one it needs.
- **Never split by layer.** The state, the view and the logic of one change are the same task.
- **Read all of it before you start** and look for causes that repeat. Write them in the main `plan.md`, with the sub plans they affect, so you don't investigate the same thing twice. This doesn't change the order.
- **Before the first sub plan,** run the whole suite once and write in the main `plan.md` the names of the tests that already fail. At the end, that list shows which failures aren't yours. If the suite can't start, write why in `Tests` and go on.

## Work on each one

1. Set it to `working` in the index. Load the skills it needs and read its code as it is now, because an earlier sub plan may have changed it.
2. Set its `Base` to the output of `git stash create`, or to `HEAD` if it prints nothing. It saves the current state without changing anything, so the diff only has this sub plan. Save its `before.txt` too, as step 2 of `/epc` says.
3. Do steps 2 to 7 of `/epc`, which end with its commit, and write the report from step 9 in its `check.md`. Never run the whole suite here. `review` checks its plan and its code, and nobody reviews the main plan. Also tell `review`:
   - which of its files an earlier sub plan changed, and that one's folder, so it checks that it still works
   - if you made the split, whether this is the last one, so it checks that my whole request works
4. Go on to the next.

**It's normally one commit for each sub plan,** and more only when that makes it easier to read. If the only doubt left is something I have to see in the app, don't wait for me: finish it and write in `check.md` how to try it.

**Its fix also solves others:** it's one commit, here. Before you mark another one as `fixed by <number>`, check in the code that it has the same cause.

**You can't finish it,** because it needs a decision only I can make, something is missing outside this code, `review` still has a `B` after the third round, or its test still fails after the fifth run of the suite:

- Build and commit the part that's clear and works on its own, if there is one and `review` approves it.
- For the rest, save the diff in its folder and remove your edits by hand. Never leave them for the next commit.
- Write what's missing, and from whom, in the index. Set it to `waiting for me` or `blocked`, and go on with the next one that doesn't need it.

This is also what to do wherever `/epc` says to stop or ask me. Ask me before the end only if nothing else can go on without my answer.

## Test the app

When no sub plan can go on, do step 8 of `/epc`: the whole suite, and the proof file of every `done` sub plan again. Each one already proved itself: this checks that a later one didn't break it. Each cause of a failure is a new sub plan, at the end of the index. If I answer something later and you finish more sub plans, do it again.

## Files

Each sub plan has its own folder, so I can check them one by one:

```
tasks/<short-task-name>/
├── task.md               the index
├── plan.md               my request word for word, or the name of my file, the causes that repeat and the tests that already failed
└── 02-<short-name>/      the number it has in the list
    ├── plan.md           its plan, and its `Skills`, `Base`, steps and checks
    ├── review.md         what `review` found, and what you did
    ├── proof.js          what proves it works
    ├── check.md          how I test it, and its `DECIDE`, `DECIDED`, `RISK`, `AFFECTS` and `FOUND`
    ├── before.txt        what I already had changed when it started
    └── changes.diff      its final diff, fixes included
```

- Leave out `check.md` if it has nothing to say, and the folder if the sub plan needed no code.
- Delete any other diff you made for `review` once it approves.
- Nothing about one sub plan goes in the main folder, except its line in the index.

`task.md` is only the index:

```md
# <main goal>
Status: in progress | waiting for me | done
Next: <the sub plan to work on, and its step>
Tests: <only if the suite can't start: why>

| # | Sub plan | State | Commits | You check |
|---|---|---|---|---|
| 1 | <name> | blocked | | <what's missing, and from whom> |
| 2 | <name> | done | `<hash>` | <what to try, or 02-<short-name>/check.md> |
| 7 | <name> | fixed by 2 | | <what to try> |
```

State: `to do`, `working`, `done`, `fixed by <number>`, `waiting for me`, `blocked`, `tested by me`. Only I make it `tested by me`.

To continue after the conversation is compacted or in a new session, read the index, the main `plan.md` and the folder of the sub plan you're on, not all of them.

## At the end

Tell me only this, and leave out what's empty:

```
DONE: <number> of <total>, in <number> commits
CHECK: <numbers I have to try>
BLOCKED: <number>: <what's missing, and from whom>
RISK: <only what affects the whole plan, such as tests that couldn't run>
```

The rest is in each folder. Then ask me each `DECIDE`, and finish those sub plans the same way.

If I check one and it fails, set it back to `working`, work on it again in its folder and make a new commit. Don't change the old one.
