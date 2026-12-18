# Do's and don'ts

> Status: provisional. Replace placeholders with reviewed rules.

Use these rules when creating UI, email, social assets, docs, or generated code.
Each `Don't` must have a clear reason and a replacement action.

| Area | Do | Don't | Why |
|---|---|---|---|
| Color | Use semantic tokens such as `color.text.primary` | Hardcode raw hex values in components | Themes and rebrands break inconsistently |
| Logo | Use the approved variant for the surface | Stretch, recolor, rotate, outline, or crowd the mark | Recognition and legal meaning are affected |
| Typography | Use the approved scale and fallback stack | Add one-off sizes or unlicensed fonts | Hierarchy and licensing become unpredictable |
| Spacing | Use the spacing scale | Use arbitrary gaps without a reason | Layout coherence decays |
| State | Design all interaction states | Style only the default state | Users lose feedback and recovery paths |
| Motion | Use short, interruptible feedback | Use autoplay or unskippable motion | Accessibility and performance suffer |
| Email | Keep content readable without images | Put essential information in images only | Clients block images and dark modes differ |
| Voice | Use one term per concept | Rename features per channel | Users and support lose shared vocabulary |
| SEO | Generate metadata from canonical identity | Duplicate organization facts in page metadata | Structured data drifts |
| Assets | Record provenance, license, checksum, approval | Reuse an asset found online | Legal and brand risk |

## Replacement patterns

- Need a new color role? Add a semantic alias in `semantics/roles.json` that
  references a primitive in `tokens/primitives.json`, then document the intent.
- Need a new logo size? Use the approved minimum size or a compact variant, not
  a stretched primary lockup.
- Need a new tone? Add a context to `voice-and-tone/tone-matrix.md`, not a new
  personality.

## Review questions

- Is this change needed, or could an approved pattern cover it?
- Does it introduce a new raw value without a token?
- Does it preserve contrast, focus, reduced motion, and reflow?
- Does it reference approved assets and terminology?
- Can a human reviewer and an AI agent understand the rule without guessing?
