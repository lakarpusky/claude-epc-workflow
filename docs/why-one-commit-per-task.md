# Why one commit per task

The goal is to give `/epc` a big plan, leave it working, and come back to commits you can check, trust and undo one by one.

## The task is the context

A context isn't the state, the view or the logic. It's the task itself: one result you can check on its own.

- **A simple plan** is one context, even with 20 steps and 15 files.
- **A big plan** is a main goal made of small plans. In a QA list with 40 issues, each issue is one of them and says what its own context is.

Everything else follows from that. Each small plan has its own plan, review, folder and commit.

## Why it works this way

| Decision | Why |
|---|---|
| It doesn't stop between tasks | Confirming 40 commits one by one isn't automation |
| It commits each task when it's done | At the end, several tasks have changed the same files and are hard to separate |
| `review` checks each task, not the main plan | When every task is reviewed and done, the main plan is done too |
| A blocked task doesn't stop the rest | It writes down what's missing, leaves the code clean and goes on |
| Each task has its own folder, and `task.md` is the index | You can check them one by one without reading everything |
| A commit doesn't mean tested | `review` reads the code, but only you, or a test, can prove that it works |

How many commits a task takes is a separate decision. It's normally one, and more only when that makes the history easier to read, such as a refactor before the fix. It's never split by layer.

These rules come from using `/epc` on a real list of 38 issues. It asked for a commit after each one and left every file in the same folder. The new rules haven't been through a list that long yet.

## Where it's going

Each commit should prove itself: **the change and the test that proves it, together.**

- **Done** will also mean that a unit or E2E test fails without the change and passes with it.
- If a test fails later, it points to one task, and you can revert only that one.
- You'd only try by hand what a test can't prove.

For now, `/epc` writes tests only when you ask. A task is done when its checks pass and `review` approves it, and `check.md` says what's left for you to try.
