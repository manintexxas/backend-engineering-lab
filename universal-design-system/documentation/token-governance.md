# Token Governance

## Token layers

1. **Primitive tokens** are raw palette and scale values. Example: `brand.petrolTeal`.
2. **Semantic tokens** describe intent. Example: `color.action.primary`.
3. **Component tokens** may be introduced only when a reusable component needs a stable, documented contract.

## Rules
- Product screens should consume semantic tokens first.
- Do not use a primitive brand color for arbitrary UI surfaces when a semantic token exists.
- Light and Dark theme values may differ in hue, saturation, or brightness when needed for contrast and visual comfort.
- Keep brand identity recognizable across themes.
- Status colors retain semantic meaning.
- Any token removal or rename is a breaking change.
- Additions are normally non-breaking.
- Update all adapters when canonical values change.

## Release policy
- MAJOR: breaking token/API changes.
- MINOR: new tokens, components, or documented capabilities.
- PATCH: corrections that do not break consumers.
