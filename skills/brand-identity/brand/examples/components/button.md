# Example: primary button

> Status: provisional. Reference values by token ID, not raw values.

## Anatomy

- Label: short action verb from `voice-and-tone/microcopy.md`.
- Optional leading icon from `assets/icons/`.
- No hidden label; no title-only meaning.

## States

| State | Requirement | Token or rule |
|---|---|---|
| Default | Clear action and contrast | `color.action.primary` |
| Hover | Visible change, not the only signal | `color.action.hover` |
| Focus-visible | Persistent, visible ring | `color.focus.ring` |
| Active | Immediate feedback | `motion.feedback.short` |
| Disabled | Perceivable and explained | `color.text.muted` + nearby reason |
| Loading | Progress announced; duplicate submit blocked | text or spinner + `aria-live` |
| Error/retry | Recovery action named | `Retry upload` |

## Accessibility

- Native `button` or `a[href]` with the correct role.
- Keyboard operable; focus visible; no positive `tabindex`.
- Target size at least 24x24 CSS px.
- Do not use color alone to distinguish primary/destructive.

## Do / Don't

- Do: `Save changes`
- Don't: `OK`
- Do: `Delete project` for destructive actions.
- Don't: style a destructive action as the primary positive action.

## References

- `semantics/components.json` for button aliases.
- `semantics/states.json` for state contracts.
- `design/dos-and-donts.md` for rationale.
