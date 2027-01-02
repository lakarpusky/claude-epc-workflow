# How it works, and why

The goal is to give `/epc` a plan, leave it working, and come back to commits you can check, trust and undo one by one.

![The task cycle on top, and below it how a simple plan and a big plan use it](./workflow.svg)

## The task is the context

A context isn't the state, the view or the logic. It's the task itself: one result you can check on its own.

- **A simple plan** is one task, even with 20 steps and 15 files.
- **A big plan** is a main goal made of small plans. In a QA list with 40 issues, each issue is a task and says what its own context is.

Both use the same cycle, and a big plan runs it for each task.

## The task cycle

| Step | What happens | Why |
|---|---|---|
| **Explore** | It reads the code as it is now | An earlier task may have changed it |
| **Plan** | It compares options, and `review` checks the plan once | A wrong plan is cheaper to fix before the code |
| **Code** | It writes the change, then runs the lint and the task's own tests, if it has any | The task proves itself, without running the whole suite |
| **Fix** | `review` checks the code, up to 3 rounds, and `/epc` fixes what it found | Whoever wrote the code is too kind to it |
| **Check again** | The same lint and tests, after the last fix | A fix can break what already passed |
| **Commit** | By itself, only if everything above passed | The commit depends on that task being done, not on you being there |

If no test proves a task, it's still committed, and `/epc` says so in the report.

It's normally one commit for each task, and more only when that makes the history easier to read, such as a refactor before the fix. It's never split by layer.

## When a task needs you

It's the exception: the task leaves the normal flow because it can't go on without you. The orange circles in the diagram show where it can happen:

| Step | When |
|---|---|
| **Plan** | It needs a decision only you can make, or something outside the code is missing |
| **Code** | Your request and the project's rules don't say what to do, or whether a failing test or the code is wrong |
| **Fix** | `/epc` and `review` don't agree, or there's still a problem after 3 rounds |

- **In a simple plan,** it waits for your decision, and your answer takes it back to the cycle.
- **In a big plan,** it sets the task aside and goes on. It commits the part that works, takes the rest out of the code and writes down what's missing. You decide at the end, and those tasks go through the cycle too.

## When tests fail at the end

Each task already proved itself. When there are none left, the whole suite checks that they work together in the app.

1. **It finds why each test fails.** If the behavior shouldn't have changed, it fixes the code. If your request changed it on purpose, it updates the test. If it isn't clear, it needs you. It never changes a test only to make it pass.
2. **Each cause is a new task.** It goes through the same cycle, and it isn't committed until the tests it came to fix pass.
3. **The whole suite runs again.** If a test still fails, it looks for the cause again and tries another approach.
4. **It ends** when there are no new failures, or after 5 runs: the first one finds the failures, and the other four give it room to solve them without running forever.

What still fails after the last run goes in the report, with what it tried, and the edits that didn't work are removed. In a big plan, that task also waits for your decision. Tests that were failing before the plan are reported, not fixed.

## Other decisions

| Decision | Why |
|---|---|
| It doesn't stop between tasks | Confirming 40 commits one by one isn't automation |
| It doesn't leave the commits for the end | By then, several tasks have changed the same files and are hard to separate |
| `review` checks each task, not the main plan | When every task is reviewed and done, the main plan is done too |
| In a big plan, each task has its own folder, and `task.md` is the index | You can check them one by one without reading everything |
| It never pushes | Nothing leaves your machine until you say so |

These rules come from using `/epc` on a real list of 38 issues. It asked for a commit after each one and left every file in the same folder. The new rules haven't been through a list that long yet.

## Where it's going

Each commit should prove itself: **the change and the test that proves it, together.**

- **Done** will also mean that a unit or E2E test fails without the change and passes with it.
- If a test fails later, it points to one task, and you can revert only that one.
- You'd only try by hand what a test can't prove.

For now, `/epc` writes tests only when you ask.
