---
name: epc-plan
description: "Only for /epc: how to write the plan and who approves it."
user-invocable: false
---

# The plan

Write `plan.md` with my request word for word, and the text of the issue if there is one, never only your version of it. Then:

- **The cause,** for a bug, with the file and line that prove it. Follow `Finding the cause`.
- **At least two options,** in one or two lines each, and the simplest one that solves the cause recommended. One of them answers this: if the requirement had existed from the start, how would the code look? Leave out any you wouldn't ship. If the one you recommend leaves a known problem, look for a version without it first. If there's really only one, say why.
- **The first five questions of `review-standards`** for that option. Answer them all, but write only what isn't obvious from the rest: the real case that needs each new piece, what you searched for before adding it, and callers outside the files below.
- **Every file** you'll change, create or delete, and what changes in it.
- **What can fail** and how you'll verify it, only for what this change can break. For UI, check the loading, empty and error states and the widths, and write the ones that change.
- **The proof:** what the proof file from step 4 of `/epc` will run, and the result that shows my request works. If code can't check it, say why.
- **Each assumption** the plan depends on, with the line or doc link that proves it, or `NOT CHECKED`.
- **`Not included`:** cases the request works without, with their cost. Don't add them: I choose.

Then write the steps in `task.md`. A step is one change you can check on its own. If the request is a list or really holds several tasks, load `epc-big-tasks`. The context is the task itself, not its state, view or logic. Many steps or many files for a single result are still one task.

If it's the same change in many files, read each one before you group them. Do one first to prove the approach, then the rest, and list the ones to leave alone and why.

To refactor code that's old or that many things depend on, first list everything it does, with file and line, and mark what others rely on, such as shared state or the order things run in. Leave those parts alone, unless you can show each one still behaves the same.

## Finding the cause

- **It worked before:** run `git log` on the affected files before you read any code.
- **Something similar works:** compare the broken one with the working one before you form a theory.
- **Read the whole path,** every effect, handler and caller, also the ones that look too simple to matter. Stay in the layer where the bug is.
- **I describe something I see on screen:** the answer is in the code. Don't ask me what I mean.
- **Reading doesn't show it:** don't guess, and don't ask me if you can add logs. Add `console.log` lines with one tag that's easy to search, never `warn` or `debug`, and print the values and config each step depends on. Tell me what to do and what to paste back. Remove them once I confirm the cause. These logs are the only change you can make before the plan is approved.
- **It broke after your change:** never revert it to find out why without asking me.
- Don't look inside `node_modules` unless I ask.

## Who approves it

It comes to me, without asking `review`, if:

- the mode is `architect` or `emergency`
- something in it is `Always the user's` in `review-standards`
- it depends on something marked `NOT CHECKED`, or the cause isn't proven
- two options are close, or I'd give something up with the one you recommend
- it decides how the feature works, and `What settles a doubt` in `review-standards` doesn't answer it

Otherwise give the `review` agent the plan's path and the list in `Skills`, and say it's a plan. It checks it once. Add its report to `review.md`, with its `VERDICT` line:

- **`GO`:** start.
- **`FIX`:** update only the parts it marked, and start. If the line a finding cites doesn't say what it claims, drop it and write the proof in `review.md`. If you disagree with the solution, or read my words differently, it comes to me.
- **`ASK THE USER`:** update the parts marked with a `P` first, then bring me only the questions, starting with any about my request.
- **No `VERDICT` or `BLOCKED:` line:** it didn't finish. Resume it. It never counts as approval.

When it comes to me, set the status to `waiting for me` and use `DECIDE`. In a big plan, `epc-big-tasks` says when to ask me. I may edit the files, so read them again before starting.
