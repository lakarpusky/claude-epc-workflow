---
name: react-ui
description: React component patterns for state, hooks, async UI states, rendering, accessibility and responsive layout. Use when building, changing or reviewing React components or their styles.
---

# React UI

The repo comes first. Reuse its components, state library, data layer and styling approach before adding anything. If this skill conflicts with a project rule, follow the project rule.

## State

- UI state (inputs, open/closed) stays local. Lift it only when siblings share it.
- Context suits values that rarely change: auth, theme, locale. Split contexts by how often they update.
- Use the project's store for cross-route state or frequent updates.
- If a prop goes through more than three levels, move it to context or the store, by how often it changes.
- Use `useReducer` when several values change together.
- Derive values during render. Don't copy props into state or derive them in `useEffect`.
- Normalize a store value inside the selector, not in a second variable after it. A new `[]` or `{}` as the fallback matters only where the value is really missing.

## Server data

- Fetch through the project's data layer, not ad hoc calls in components.
- Keep one source of truth. Don't mirror server data in local state unless the user is editing it.
- Ignore or cancel stale responses when inputs change or the component unmounts.
- Every async view handles loading, empty, error and success. Every submit handles pending and failure.
- For optimistic updates, roll back only what the failed request changed.

## Components

- Clean up every subscription, timer and listener an effect creates.
- Use stable keys. Index keys break lists that reorder or insert.
- Put an error boundary at each route.
- Lazy-load routes and heavy, rarely used panels.
- Memoize when a measurement or a stable-reference requirement justifies it, not by default.

## Read when relevant

- [references/performance.md](references/performance.md): slow renders, long lists, memoization
- [references/accessibility.md](references/accessibility.md): forms, dialogs, custom controls
- [references/responsive.md](references/responsive.md): layout, breakpoints, styling, tokens
- [references/review.md](references/review.md): only when reviewing a change
