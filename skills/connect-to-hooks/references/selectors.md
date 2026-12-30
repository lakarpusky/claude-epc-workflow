# Selectors

`useSelector` compares the returned value by reference. A new object or array on each call re-renders the component on every dispatched action.

## Defaults

```javascript
const EMPTY_LIST = [];

const items = useSelector((state) => state.orders.byId[id]) ?? EMPTY_LIST;
```

- Move `[]` and `{}` defaults outside the selector, to a module-scope constant.
- Keep primitive defaults such as `|| false`, `|| null` and `!!x` inside. They don't create objects.
- Keep the original operator. `||` and `??` treat `0`, `''` and `false` differently.
- Check `initialState` first. If the key always exists, the default never ran, so don't claim an improvement.

## ownProps

`connect((state, ownProps) => ...)` becomes a selector that reads the prop directly, as above.

## _.pick

`_.pick(slice, ['a', 'b'])` returns a new object each time. Write one selector per key. Do this only when the file doesn't forward `{...props}`. If it does, keep a single selector for the whole slice.
