# How it works, and why

You give `/epc` a plan and leave it working. You come back to commits you can check, trust and undo one by one.

![The task cycle on top, and below it how a simple plan and a big plan use it](./workflow.svg)

While it runs, you only act in the green boxes.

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
| **Code** | It makes the change and proves that it works, then runs the existing tests for what it touched and the lint | It checks the task without running the whole suite |
| **Fix** | `review` checks the code and the proof, up to 3 rounds, and `/epc` fixes what it finds | `review` didn't write the code, so it can see what `/epc` missed |
| **Check again** | It runs the proof, those tests and the lint again | A fix can break something that worked |
| **Commit** | It commits by itself when all of that passes | You don't have to confirm each task |

This is the default mode. `quick` skips the options and `review`.

## How a task proves itself

For each task, `/epc` writes a small check in its `tasks/` folder that runs the real code, such as `proof.js`. It's never committed, so your project isn't filled with tests. [In one study](https://arxiv.org/abs/2602.07900), writing more tests didn't help agents solve more tasks.

It's a proof only if it fails when the change is wrong. For a bug, it runs before the fix too, and has to fail for the reason you reported. A refactor is the exception: its proof passes before and after, because the behavior doesn't change.

If code can't prove the task, such as how something looks, it's committed anyway, and the report says so.

## When a task needs you

Sometimes a task can't go on without you. The orange circles in the diagram show where:

| Step | When |
|---|---|
| **Plan** | Only you can decide something, or something outside the code is missing |
| **Code** | It isn't clear what to do, or whether the code or a failing test is wrong, or you have to install a dependency |
| **Fix** | `/epc` and `review` don't agree, or there's still a problem after 3 rounds |

- **A simple plan** waits for your answer and continues.
- **A big plan** sets the task aside and goes on with the next one. It commits the part that works, takes the rest out of the code and writes down what's missing. At the end it asks you, and finishes those tasks with your answers.

## When all the tasks are done

A task's own checks can't show what it broke somewhere else, so the whole suite runs at the end. In a big plan, the proof of each finished task runs again too, in case a later one broke it. If the changes broke any of them:

1. **It finds the cause.** If the behavior shouldn't have changed, it fixes the code. If you asked for that change, it updates the test or the proof. If it isn't clear, it needs you.
2. **Each cause is a new task,** with the same cycle and its own commit.
3. **The suite runs again.** If a test still fails, it tries another approach.

It stops when there are no new failures, or after 5 runs: one to find the failures and four to solve them. If a test still fails then, it removes the edits that didn't work and reports what it tried. In a big plan, it also asks you what to do.

Tests that already failed before the plan are reported, not fixed. To know which ones, a big plan runs the suite once before its first task, and a simple plan runs the failing test on the code as it was before.

## Other decisions

| Decision | Why |
|---|---|
| The commits aren't left for the end | By then, several tasks have changed the same files and are hard to separate |
| Nobody reviews the main plan | `review` already checked every task in it |
| In a big plan, each task has its own folder, and `task.md` is the index | You can check them one by one |
| A hook blocks the commit until `review` approves the task, or you settle it | Claude can skip a written rule, but not a hook. After `/resume`, start `/epc` again to turn it back on |
| It doesn't review, undo or commit changes you already had | They're yours, not part of the task |
| It never pushes | You decide when the work leaves your machine |
