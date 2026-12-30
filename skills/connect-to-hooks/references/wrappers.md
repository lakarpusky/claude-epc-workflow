# Wrappers and exports

## connect(...)(React.memo(C)) with a named export

After the migration, the named and default exports are the same connected component.

- Check who imports the named one. If something needs the version without the store, keep the inner component free of selectors and export a thin wrapper as default.
- Signature defaults such as `items = []` stop applying once the value comes from a selector. Confirm that `initialState` covers them.
- Leave `React.memo` in place.

## The connected name used inside the component

A recursive component may render `<ConnectedX />` from its own handler. Deleting `const ConnectedX = connect(...)(X)` then fails on click, not on load. Search the file for the name. If it's used, replace the line with `const ConnectedX = X;`.

## connect around a pass-through wrapper

Some connected components only forward `{...props}` to a larger child.

- Don't drop any mapped key. The child may destructure all of them.
- Put every key the child reads, plus `dispatch`, in the rebuilt object.
- The file grows by about 15 to 25 lines, because the object `connect` built is now written out. Say so in the report.
