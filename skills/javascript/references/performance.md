# JavaScript performance

Measure, change one thing, measure again. Without a measurement, ask for one before optimizing. For component re-renders, use the performance reference of `react-ui`.

## Find the bottleneck

| Symptom | Evidence to ask for | Likely cause |
|---|---|---|
| An action takes too long | DevTools Performance recording | Long task, slow algorithm |
| Memory grows over time | Two heap snapshots | Listeners, timers, detached DOM, unbounded cache |
| The page loads slowly | Bundle report, network waterfall | Large chunks, request chains |
| Typing or scrolling stutters | React Profiler | Rendering, so use `react-ui` |

Also ask for the worst-case data size, the browsers, devices or Node version it runs on, and what would be fast enough.

If the project has no targets, start from these and say they're an assumption:

- **Device:** a five-year-old Android on 3G
- **Page:** LCP under 2.5s, INP under 200ms, CLS under 0.1
- **Interaction:** under 100ms, animations at 60fps
- **Bundle:** 200KB for the initial load, 50KB per lazy chunk
- **Lighthouse:** performance above 90
- **Browsers:** the last two versions of the main ones

## CPU

- Replace nested `find`, `includes` or `filter` over large arrays with a `Map` or `Set` built once.
- Batch DOM reads, then DOM writes.
- Split long work into chunks, or move it to a worker.
- Use one listener on the parent instead of one per element in long lists.
- On a hot path, build the object without the key instead of using `delete`.
- Leave code alone when it isn't on a measured hot path.

```javascript
const ids = new Set(selected.map(({ id }) => id));
const result = items.filter(({ id }) => ids.has(id));
```

## Memory

- Compare two heap snapshots and look for what only grows: listeners, timers, detached DOM nodes, caches without a limit, closures over large objects.

## Bundle

- Check what a dependency adds before proposing it. Prefer what the project already has.
- Import only what you use, and lazy-load heavy screens.

## Report

After the change, check that nothing else got worse: bundle, memory and console errors.

Give the before and after numbers, the complexity if it changed (`O(n²)` to `O(n)`), how you measured them, and what got worse, such as memory, bundle size or complexity. If you couldn't measure, say "not measured".
