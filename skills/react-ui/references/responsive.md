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

- Take color, spacing, type, radius and elevation from the project's tokens or theme, not one-off values. That also makes dark mode almost free.
- Ant Design 4 themes through Less variables (`modifyVars`, or `theme` in UmiJS 3), not the design tokens of version 5. `ConfigProvider` covers locale, direction and defaults. Prefer them to overriding `.ant-*` classes, which breaks on upgrades.
- To fix one instance of a shared component, add a class where that instance is rendered. Don't change the component or give it a prop for that.
- When two components must look the same, let one accept `children`. Don't copy its styles.
- If a style doesn't show, read the compiled selector before you try another one.
- Scope styles. Keep specificity flat, without ID selectors or `!important`.
- Animate `transform` and `opacity`.

## What to check at 375, 768 and 1280px

- No sideways page scroll or clipped text
- Main action visible and reachable
- Navigation, dialogs and drawers usable by touch
- Long text, long translations, empty lists and errors still fit
- Text still readable at 200% zoom

Don't open a browser to check these. Give the user the items that apply to the change.
