# Rendering performance

Start from React Profiler data: which components render, how often and for how long. Without it, ask for it. Guesses about what re-renders are usually wrong.

## Common causes

| Cause | Fix |
|---|---|
| New object or array props on each render | Module scope, or `useMemo` |
| New function props passed to a memoized child | `useCallback` with correct dependencies |
| One context holding values that change at different rates | Split it by update frequency |
| Children re-render with the parent | Move state down, pass `children`, then consider `React.memo` |
| A selector that returns a new object each call | Select primitives, or put the default in a module-scope constant |

## Long lists

Virtualize when the list is long enough to measure as slow. Use the virtualization library the project already has. Keep row semantics for screen readers with `aria-rowcount` and `aria-rowindex`.

## Trade-offs to state

Memoization costs memory and dependency upkeep. Splitting a context adds providers. Say what you traded and what you measured before and after.
