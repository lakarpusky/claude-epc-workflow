---
name: connect-to-hooks
description: Migrating react-redux or dva connect() components to useSelector and useDispatch without changing behavior. Use when removing connect(), mapState or mapDispatch from a component, or when debugging a component that broke after that migration.
---

# connect() to hooks

The goal is the same behavior with different plumbing. Most breakages here pass lint and build, then fail at runtime.

`connect` merges props as `{ ...ownProps, ...stateProps, ...dispatchProps }`. The later one wins, even when its value is `undefined`.

## Before editing

1. Run `grep -nE "connect\("` on each file. Work from the number of matches, not the file list. One file can hold several connected components. The pattern also finds `disconnect(` and `reconnect(`: don't count those.
2. Skip class components. Hooks don't work in them. List them as deferred, and don't add a wrapper to host the selectors.
3. Check what `connect` wraps: the component itself, a `React.memo`, a thin wrapper that forwards `{...props}`, or a function that returns a class.
4. Find every render site and every importer, default and named.
5. Read the model's `initialState` and reducers to learn which keys really exist.

## Then read the case that applies

| You see | Read |
|---|---|
| `dispatch` used or forwarded | [references/dispatch.md](references/dispatch.md) |
| `...slice` in mapState, or a body that reads `props.x` | [references/rebuilt-props.md](references/rebuilt-props.md) |
| `ownProps`, `_.pick`, or `\|\| []` and `?? {}` defaults | [references/selectors.md](references/selectors.md) |
| `React.memo`, named exports, or a wrapper that forwards props | [references/wrappers.md](references/wrappers.md) |
| A mapped key that looks unused, or one named like a browser global | [references/dead-and-shadowed-props.md](references/dead-and-shadowed-props.md) |

## After editing

- Run the same `grep` again. Only deferred components should remain.
- Lint the file. A new `exhaustive-deps` warning on a rebuilt `props` object is expected.
- Swap imports in place to keep the diff small. In UmiJS, check `src/.umi/plugin-dva/exports.ts` to confirm that `umi` and `dva` export the same hooks.
- Report render improvements only if you measured them.
