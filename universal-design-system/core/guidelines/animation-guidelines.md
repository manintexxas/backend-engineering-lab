# Motion and Animation Guidelines

## Motion tokens
| Token | Duration | Easing | Use |
|---|---:|---|---|
| fast | 120ms | cubic-bezier(0.2, 0, 0, 1) | Press, hover, small toggles |
| normal | 220ms | cubic-bezier(0.25, 0.1, 0.25, 1) | Panels, expand/collapse, dialogs |
| slow | 320ms | cubic-bezier(0.22, 1, 0.36, 1) | Larger layout or screen transitions |

## Rules
- Motion must communicate cause, hierarchy, continuity, or state.
- Do not animate every element.
- Prefer opacity and transform for lightweight transitions.
- Avoid large bounce, elastic, or looping motion in productivity interfaces.
- Do not delay a user's next action for decorative animation.
- Keep state feedback immediate even if an animation continues.
- Provide reduced-motion behavior: remove nonessential movement and use immediate or low-motion state changes.
- Avoid flashing and rapid repeated movement.

## Recommended patterns
- Button press: subtle scale or tonal response, fast.
- Dialog: fade plus small vertical/scale transition, normal.
- Expand/collapse: height/opacity transition, normal, only when content size is manageable.
- Page transition: restrained fade or directional movement, slow.
- Loading: use a simple indicator; avoid decorative looping artwork.

## Reduced motion
When the platform signals reduced motion, disable nonessential transitions and animations. Preserve state changes and feedback.
