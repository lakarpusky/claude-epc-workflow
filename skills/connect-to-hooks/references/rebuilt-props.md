# Rebuilt props

When the body reads `props.x`, rebuild `const props = { ...ownProps, ...selected }`.

- Include only the keys read as `props.x`. Keep keys read by bare name as plain selector constants.
- If the same name comes from the parent and from mapState, keep the selector. The store value was the live one.

## Keys that didn't exist before

A `...slice` spread adds only the keys the slice holds. A rebuilt object always creates the key, even with `undefined`. That changes `_.pick`, `'x' in props`, `Object.keys` and `_.omitBy`.

1. List the slice's real keys from `initialState` and the reducers.
2. Compare them with the `props.x` reads.
3. A key that isn't in the slice comes from the parent. Give it no selector.

If the key set is dynamic and `{...props}` is forwarded, keep one selector for the whole slice.

## The exhaustive-deps warning

ESLint may now warn that `props` changes on every render. It always did, but the rule doesn't report function parameters. Leave the warning. Wrapping `props` in `useMemo` changes behavior.
