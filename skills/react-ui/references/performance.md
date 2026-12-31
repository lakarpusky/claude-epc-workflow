# Rendering performance

Start from React Profiler data: which components render, how often and for how long. Without it, ask for it, and for the longest list in real use. Guesses about what re-renders are usually wrong. A render has about 16ms to keep 60fps.

## Common causes

| Cause | Fix |
|---|---|
| New object or array props on each render | Module scope, or `useMemo` |
| New function props passed to a memoized child | `useCallback` with correct dependencies |
| One context holding values that change at different rates | Split it by update frequency |
| Children re-render with the parent | Move state down, pass `children`, then consider `React.memo`, comparing by id in long lists |
| A selector that returns a new object each call | Select primitives, or put the default in a module-scope constant |
| A `Map` or other collection built during render | `useMemo`, or build it outside, so memoized children keep working |
| CSS-in-JS styles computed on every render | Static styles or CSS Modules for that component |

## Long lists

Virtualize when the list is long enough to measure as slow, usually from about 100 visible rows. Use the virtualization library the project already has. Keep row semantics for screen readers with `role="grid"`, `aria-rowcount` and `aria-rowindex`. For long static content, `content-visibility: auto` may be enough.

## Trade-offs to state

Memoization costs memory and dependency upkeep. Splitting a context adds providers. A library adds to the bundle. Say what you traded and what you measured before and after.
