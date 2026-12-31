# Accessibility

Target WCAG 2.1 AA.

- Use semantic HTML first. Add ARIA only when no element fits.
- Every interactive element has an accessible name. Icon buttons need `aria-label`.
- Every input has a label. Link error text to its field with `aria-describedby`.
- Tab order follows the visual order.
- Dialogs trap focus, close on Escape and return focus to the control that opened them.
- Announce async results and errors with `role="status"` or `role="alert"`.
- Contrast is at least 4.5:1 for body text and 3:1 for large text and UI parts.
- Focus is always visible. Never remove an outline without a replacement.
- Never show state by color alone.
- Honor `prefers-reduced-motion`.

Automated tools such as axe catch only part of this. Say which keyboard and screen reader checks are left for the user.
