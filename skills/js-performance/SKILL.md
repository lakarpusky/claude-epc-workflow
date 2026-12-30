---
name: js-performance
description: JavaScript and Node performance outside React rendering. Use for slow functions, long tasks, algorithm choice, memory leaks, async concurrency and bundle size. For component re-renders, use react-ui instead.
---

# JavaScript performance

Measure, change one thing, measure again. Without a measurement, ask for one before optimizing.

## Find the bottleneck

| Symptom | Evidence to ask for | Likely cause |
|---|---|---|
| An action takes too long | DevTools Performance recording | Long task, slow algorithm |
| Memory grows over time | Two heap snapshots | Listeners, timers, detached DOM, unbounded cache |
| The page loads slowly | Bundle report, network waterfall | Large chunks, request chains |
| Typing or scrolling stutters | React Profiler | Rendering, so use `react-ui` |

Also ask for the worst-case data size. The right answer for 100 items can be wrong for 10,000.

## CPU

- Replace nested `find`, `includes` or `filter` over large arrays with a `Map` or `Set` built once.
- Batch DOM reads, then DOM writes.
- Split long work into chunks, or move it to a worker.
- Leave code alone when it isn't on a measured hot path.

```javascript
const ids = new Set(selected.map(({ id }) => id));
const result = items.filter(({ id }) => ids.has(id));
```

## Memory

- Remove listeners, timers and subscriptions when their owner goes away.
- Give every cache a size or time limit.
- Avoid keeping large objects alive in closures.

## Async

- Run independent requests together. Limit concurrency for long lists.
- Cancel outdated requests with `AbortController`.
- Retry only safe, repeatable requests, with backoff and a limit.
- Debounce input that triggers requests.
- Handle failure for every promise, and for `JSON.parse` on outside data.

## Bundle

- Check what a dependency adds before proposing it. Prefer what the project already has.
- Import only what you use, and lazy-load heavy screens.
- Follow the project's budget. If it has none, start from 200KB for the initial load and 50KB per lazy chunk, and say it's an assumption.

## Files

Split a file when it mixes responsibilities or its parts can't be tested alone. Keep code together when it changes together. Don't split by line count.

## Report

Give the before and after numbers, how you measured them, and what got worse, such as memory, bundle size or complexity. If you couldn't measure, say "not measured".
