---
name: javascript
description: JavaScript and TypeScript logic in the browser or Node, including data handling, async work, errors, services, file structure and performance. Use when writing, changing or reviewing any JS or TS code. For components, hooks and styles, use react-ui too.
---

# JavaScript

The repo comes first. Use its helpers, request layer and conventions before adding anything. If this skill conflicts with a project rule, follow the project rule.

## Data

- Ask how big it gets. `find` is fine for 100 items. For thousands, or for a lookup that runs often, build a `Map` or `Set` once.
- `Set` for unique values, `Map` for frequent lookups or keys that aren't strings, objects and arrays for what goes through JSON.
- `'key' in obj`, not `hasOwnProperty`, on plain objects.
- To normalize a value, reassign one `let`. Don't add a second name or a function called on the spot.
- In a class, use a getter for a value that's only read.

## Async

- Run independent requests together. Limit how many run at once for long lists.
- Cancel outdated requests with `AbortController`.
- Retry only what's safe to repeat, with backoff and a limit.
- Debounce input that triggers requests, around 300ms.

## Errors

- Handle failure for every promise, and for `JSON.parse` on outside data. If the project handles errors in one place, use it.
- Don't add handling for something that can't happen.

## Memory

- Remove listeners, timers and subscriptions when their owner goes away.
- Give every cache a size or time limit.
- Don't keep large objects alive in closures.

## Files

Split by how hard a file is to follow, never by line count.

- **Split** when it mixes responsibilities, when related code is several screens apart, when it imports from five or more unrelated modules, when its parts can't be tested alone or when it risks a circular import.
- **Keep together** functions that call each other, share private state or a cache, belong to one atomic operation, or change together in the git history.

As a guide, not a limit: 100 to 200 lines for a utility, 150 to 300 for a feature, 100 to 250 for a service, and up to 400 for a complex algorithm.

## Read when relevant

- [references/performance.md](references/performance.md): something is slow, memory grows or the bundle is too big
