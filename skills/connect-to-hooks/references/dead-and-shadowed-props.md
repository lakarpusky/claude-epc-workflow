# Dead and shadowed props

## A key that looks unused

No reads in the file doesn't prove a mapped key is dead.

1. Search for `{...props}` and `{...this.props}`.
2. If the file forwards them, check whether the child maps that key itself.
3. If it doesn't, this file is the child's only source. Keep the key.

Drop a key only when nothing reads it and nothing is forwarded.

## A key named like a browser global

Names such as `location`, `name`, `status`, `top`, `event`, `history` and `parent` exist on `window`.

If mapState provides `location` but the component never destructures it, a bare `location` in the body is `window.location`. Adding `const location = useSelector(...)` silently replaces it.

| How the body reads it | What to do |
|---|---|
| `props.location` | Keep it in the rebuilt `props` |
| Bare, and not destructured | It's the global. Drop the mapped key and say so |
| Not at all | Apply the check above |

Never create a constant whose name wasn't already bound in the component.
