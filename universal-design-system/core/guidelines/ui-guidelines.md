# UI Guidelines

## Layout and hierarchy
- Give each screen one clear primary task.
- Establish hierarchy through typography, spacing, and grouping before adding color.
- Align related controls consistently.
- Avoid unnecessary nested cards and padded containers.
- Keep content density appropriate to the task.

## Surfaces
- `bg.canvas`: application-level background.
- `bg.surface`: primary content surfaces such as cards and panels.
- `bg.elevated`: secondary or visually elevated surfaces.
- Prefer a subtle border over a shadow when both would communicate the same separation.

## Components
Every interactive component must define applicable states:
- Default
- Hover (where relevant)
- Pressed
- Focused
- Disabled
- Loading (where relevant)
- Error or selected (where relevant)

Do not implement states only through color. Include shape, text, icon, or accessibility semantics where appropriate.

## Responsive behavior
- Preserve hierarchy across screen sizes.
- Avoid fixed widths where content should adapt.
- Maintain usable touch targets; aim for at least 44x44 logical/CSS pixels for primary touch controls.
- Do not allow text scaling or localization to silently clip content.

## Data display
- Use tabular or monospaced typography for identifiers and values where alignment matters.
- Distinguish labels from values.
- Do not communicate critical status using color alone.
