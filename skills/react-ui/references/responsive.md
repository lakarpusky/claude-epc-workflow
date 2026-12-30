# Responsive layout and styling

## Layout

- Work mobile-first with `min-width` breakpoints. Use the project's breakpoints if it has them.
- Let content set the size: flexible grid and flex tracks, `minmax()`, `max-width`. Avoid fixed widths and heights.
- Add `min-width: 0` to flex or grid children that hold long text or tables.
- Use container queries when a component's layout depends on its container and the project's browser targets allow them.
- Use `clamp()` for fluid type and spacing.
- Give wide tables their own scroll area. The page itself never scrolls sideways.
- Reserve space for images and async content so the layout doesn't jump.

## Styling

- Take color, spacing, type and radius from the project's tokens or theme, not one-off values.
- Scope styles. Keep specificity flat, without ID selectors or `!important`.
- Animate `transform` and `opacity`.

## What to check at 375, 768 and 1280px

- No sideways page scroll or clipped text
- Main action visible and reachable
- Navigation, dialogs and drawers usable by touch
- Long text, long translations, empty lists and errors still fit
- Text still readable at 200% zoom

Don't open a browser to check these. Give the user the items that apply to the change.
