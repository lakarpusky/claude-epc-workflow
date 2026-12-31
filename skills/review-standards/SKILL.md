---
name: review-standards
description: How a senior developer judges a solution, in any language or project. Covers whether it fixes the cause, needs to exist, sits in the right place, already exists, breaks something, was asked for or leaves something behind, and what settles a doubt before asking the user. Use when comparing options in a plan and when reviewing a change.
---

# Review standards

These apply to any language and project. Language skills and the project's own rules add to them, and the project's rules win if they disagree.

Each line is a sign, then what to do instead. Look for the same idea in other forms.

## Does it solve the cause?

- It does only part of the request: follow it from the input to the saved result and back.
- The same conversion, default, delay or flag in several places: the wrong value enters somewhere else. Fix it where it enters.
- Many callers fail the same way: fix the one thing they share, not each caller.
- A wait, limit or retry count that keeps being adjusted: the approach is wrong, not the number.
- A global patch that intercepts calls so nobody has to change them: change the calls.
- A condition based on something nobody checked with real data: keep the simple one that's proven.
- "The code next to it does the same": a copied hack isn't a convention.
- "Do it like that one": bring all of it, structure, styles and behavior, not only the markup.
- A field, route or data shape that no doc or real answer shows: don't invent it. That it works for another endpoint proves nothing about this one.
- It works, but it blanks, jumps, waits or calls more than it must: it isn't finished.
- A limit nobody knows, such as a quota: design for a low one.

## Does it need to exist?

- Shared state, a queue, a cache or a wait loop for a rare case: write the few lines the main case needs, and the rare case as a known limit.
- A new variable to remember what the state already holds: compare with the state.
- A generic finder or builder for a shape that's fixed and known: read it directly.
- An option on a shared piece for a single use: solve it at that use.
- A value that's read, wiped and written back: leave it out of the wipe.
- A file, type or wrapper for one small thing: put it where it's used.
- Error handling for something that can't happen: remove it.
- Something kept from an earlier phase, such as a mock, a flag or a shim: remove it if nothing needs it now.

## Is it in the right place?

- A caller changes the insides of a config or module: let the module take the value as input.
- A value passes through layers that don't use it: decide it where the data that determines it already is.
- A helper that needs nothing from its owner: move it out.
- The same values copied in two places: give them one owner.
- A second way to do what the file already does one way: use the file's way.

Ask where the code belongs, not how many files there are. Sometimes the answer is a new file.

## Do we already have it?

- Search the code, the options of the shared pieces, the installed dependencies, and the scripts and README of that folder before accepting something new. Say what you searched for.
- A wrapper replaced with the raw thing: learn what the wrapper does, then fix the problem inside it.

## What else does it touch?

- A changed signature, default or return value: read every caller.
- A shared piece fixed for one case: check the cases that already worked too.
- Something renamed, moved or deleted: search the whole repo for its name, not only imports.
- A name that gets a second meaning: add a new one next to it.
- A rewritten block that drops or moves earlier checks: change only the lines that need it.
- A value that's shown but not saved, or saved in a shape that can't be read back: follow it both ways.
- A shared value removed because it's wrong in one place: override it only there.
- A screen updated before the save answers: wait for it, or roll back.
- A refactor that also changes behavior: separate them.

## What can break?

- A timer, listener, subscription or request that outlives what started it: clean it up when it finishes and when its owner goes away.
- An answer that arrives late, twice or out of order: ignore the ones nobody is waiting for.
- A wait with no end: give it a limit, and say what happens then.
- A retry: count whether the first try is included, and repeat only what's safe to repeat.
- An empty list, a missing value or a failed save: follow each one to the screen.
- Data that's only partly loaded, cached, out of date or still loading when the user acts: follow each case.
- An action that's pressed twice, held down or used when it makes no sense: one press, one run, and nothing when it has no use.
- A request nobody asked for, or for data that's already there: remove it. Count what each use costs.
- Something used but never imported or declared: a passing lint doesn't prove it's there.

## Did the user ask for it?

- A lock, limit, confirmation, message or element nobody asked for: ask first.
- A wider effect than requested, such as blocking everything instead of one item: limit it to what was asked.
- A choice about how something looks or where it goes: it's the user's.
- A visual change: only what they named changes. The rest keeps its content, order and style, and a mockup that leaves something out doesn't approve removing it.
- Something that can't be done as they asked: say so. Don't put something else in its place.

## What was left behind?

- Pieces of an abandoned attempt, in any file it touched.
- A feature removed only in part: check its flags, dependencies, messages and docs.
- Debug logs, unused imports, parameters or options.

## In any language

- Named constants or enums, not bare numbers.
- When branches repeat the same call, set what changes in each branch and call it once after them.
- A key or path built from several values needs a guard for the missing one.
- An action that waits shows progress, can't be started twice and shows its result. If you add it to one, check the others in the same panel.
- A lint warning doesn't block a correct fix.

## What settles a doubt

The user should only get what nothing else can answer. For each contradiction or choice, look for the answer in this order and stop at the first one that has it:

1. **Their words:** quote them.
2. **The project's rules:** `CLAUDE.md`, its rules or `review-cases`. Name the rule.
3. **What the project already does** for the same thing: give the file and line. It settles how something is done, not what the feature has to do. It never beats their words, and a hack in one place isn't a pattern. If the project does it two ways and no rule picks one, it doesn't settle anything.
4. **The user.**

Without the quote, the rule or the line, it isn't settled: don't guess what they meant. The exception is a one-line choice that's easy to change later, such as a label: take the simplest and list it as settled.

**Always the user's:** auth, encryption or access control, a public API or shared contract, how data is stored, a new dependency, a file the project's `CLAUDE.md` marks as critical, and what can't be undone.
