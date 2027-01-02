# How it works, and why

You give `/epc` a plan and leave it working. You come back to commits you can check, trust and undo one by one.

![The task cycle on top, and below it how a simple plan and a big plan use it](./workflow.svg)

## One task, one commit

A task is one result you can check on its own, however many steps or files it takes.

- **A simple plan** is one task.
- **A big plan** has several, such as a QA list where each issue is a task.

Every task goes through the same cycle and ends in its own commit. If something breaks later, you know which task did it and can revert only that one.

A task takes more than one commit only when that makes the history easier to read, such as a refactor before the fix. It's never split by layer: its state, view and logic go together.

## The task cycle

| Step | What happens | Why |
|---|---|---|
| **Explore** | It reads the code | In a big plan, an earlier task may have changed it |
| **Plan** | It compares options, and `review` checks the plan once | A mistake is cheaper to fix before there's code |
| **Code** | It makes the change, then runs the lint and the task's own tests, if it has any | It checks the task without running the whole suite |
| **Fix** | `review` checks the code, up to 3 rounds, and `/epc` fixes what it finds | `review` didn't write the code, so it can see what `/epc` missed |
| **Check again** | It runs the lint and those tests again | A fix can break something that worked |
| **Commit** | It commits by itself when all of that passes | You don't have to confirm each task |

If no test proves the task, it's committed anyway, and the report says so.

This is the default mode. `quick` skips the options and `review`.

## When a task needs you

Sometimes a task can't go on without you. The orange circles in the diagram show where:

| Step | When |
|---|---|
| **Plan** | Only you can decide something, or something outside the code is missing |
| **Code** | It isn't clear what to do, or whether the code or a failing test is wrong |
| **Fix** | `/epc` and `review` don't agree, or there's still a problem after 3 rounds |

- **A simple plan** waits for your answer and continues.
- **A big plan** sets the task aside and goes on with the next one. It commits the part that works, takes the rest out of the code and writes down what's missing. At the end it asks you, and finishes those tasks with your answers.

## When all the tasks are done

A task's own tests can't show what it broke somewhere else, so the whole suite runs at the end. If the changes broke any test:

1. **It finds the cause.** If the behavior shouldn't have changed, it fixes the code. If you asked for that change, it updates the test. If it isn't clear, it needs you.
2. **Each cause is a new task,** with the same cycle and its own commit.
3. **The suite runs again.** If a test still fails, it tries another approach.

It stops when there are no new failures, or after 5 runs: one to find the failures and four to solve them. If a test still fails then, it removes the edits that didn't work and reports what it tried. In a big plan, it also asks you what to do.

Tests that already failed before the plan are reported, not fixed.

## Other decisions

| Decision | Why |
|---|---|
| The commits aren't left for the end | By then, several tasks have changed the same files and are hard to separate |
| Nobody reviews the main plan | `review` already checked every task in it |
| In a big plan, each task has its own folder, and `task.md` is the index | You can check them one by one |
| It never pushes | You decide when the work leaves your machine |

## Where it's going

Today, `/epc` writes tests only when you ask. The goal is that every commit includes the unit or E2E test that proves its task.

A test is a proof only if it fails without the change and passes with it. If it passes both ways, it would also pass with the bug still there. A refactor is the exception: its tests pass before and after, because the behavior doesn't change.

Then you'd only try by hand what a test can't prove.
