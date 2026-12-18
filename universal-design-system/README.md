
# Universal Design System

Framework-independent design foundation with platform adapters for Web, React, and Flutter.

**Version:** 1.0.0  
**Status:** Initial reusable foundation

## What is included

- Core design tokens in JSON
- Light and Dark semantic themes
- Brand palette: Dark Petrol Teal, Graphite, Burnt Copper
- Spacing, typography, radius, border, shadow, and motion tokens
- CSS variables for Web
- TypeScript exports for React
- Dart theme/token foundation for Flutter
- UI, UX, accessibility, and animation guidelines
- Component behavior contracts and contribution rules

## Source of truth

The files under `core/` are canonical. Platform packages translate those decisions into platform-native values. Do not independently invent token values inside an adapter.

## Quick start

### Web

Import:

```css
@import "./packages/web/css/tokens.css";
```

Use semantic variables:

```css
.page {
  background: var(--uds-color-bg-canvas);
  color: var(--uds-color-text-primary);
}

.primary-button {
  background: var(--uds-color-action-primary);
  color: var(--uds-color-text-on-action);
  border-radius: var(--uds-radius-md);
  padding: var(--uds-space-sm) var(--uds-space-md);
}
```

Switch theme:

```html
<html data-theme="dark">
```

The default theme is Light. Set `data-theme="dark"` on the root element for Dark Mode.

### React

Import the CSS and token exports from `packages/react`.

```tsx
import "@universal-design-system/web/tokens.css";
import { spacing, radius } from "@universal-design-system/react";
```

### Flutter

Copy or integrate `packages/flutter/lib/uds.dart` into a Flutter package, then use:

```dart
MaterialApp(
  theme: UdsTheme.light(),
  darkTheme: UdsTheme.dark(),
  themeMode: ThemeMode.system,
);
```

## Updating tokens

1. Change canonical JSON in `core/`.
2. Review semantic meaning and both themes.
3. Update platform adapters.
4. Verify contrast and component states.
5. Update documentation and version.

## Design principles

- Minimalist and low-clutter
- Clear information hierarchy
- 8px spatial grid, with 4px micro-spacing exception
- Light and Dark themes designed intentionally
- Semantic colors are separate from brand colors
- Motion communicates state and respects reduced-motion preferences
- No emoji in functional UI

See `core/guidelines/` for the complete contracts.
