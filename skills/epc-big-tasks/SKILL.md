---
name: epc-big-tasks
description: "Only for /epc: how to split a request that holds several tasks in different contexts, and how to continue one that has parts."
user-invocable: false
---

# Big tasks

- **Split by context:** each part covers one area and needs the same files and skills, such as the data, then the screen. Put first what the others depend on. Each part works on its own, with nothing half done. If it can't, it isn't a part: join it to the one it needs.
- **In `plan.md`,** list the parts in order: what each one delivers, its files, its skills and what it needs from earlier ones. In `task.md`, write the steps under `## Part 1: <name>`, and say in `Next` which part it's in.
- **One part at a time.** Do steps 3 to 9 for it. Unless it's the last one, set the status to `waiting for me`, add `NEXT: part <n> of <total>, <name>` to what you tell me, and stop after I answer about the commit. I read that diff, confirm the commit or not, and run `/clear` and `/epc <task>` to start the next one with a clean context.
- **When you start a part,** load only its skills and read its code as it is now. If its plan no longer fits, update it and get it approved again.
- **Set `Base` for each part** to the output of `git stash create`, or to `HEAD` if it prints nothing. It saves the current state without committing or changing anything, so the diff only has this part.
- **A list of separate issues,** such as a QA list, isn't split into parts. Take one at a time, in my order: say which one it is, do it and stop before the next.
- **Tell `review`** which part it is, and whether it's the last, so it also checks that the whole request works.
