# dispatch

`connect` injects `dispatch` last, so it overrides a `dispatch` passed by the parent.

- If the component used `dispatch`, always add `const dispatch = useDispatch()`, even when some parents pass it. A parent that doesn't pass it would otherwise crash on the first call.
- Then remove `dispatch` from the destructured props. The parent's value was never used.
- If the component forwards its whole `props` to a hook or child, include `dispatch` in the rebuilt object, last. `useDispatch()` alone satisfies the linter, but the consumer still gets `undefined`.
- Check what the receiving hook or child destructures. Those reads don't show in this file.
