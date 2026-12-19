/** Framework-neutral spacing, radius, and motion tokens exported for React code.
 * Keep these values aligned with the canonical Universal Design System tokens.
 */
export const spacing = {
  xs: "4px", sm: "8px", md: "16px", lg: "24px",
  xl: "32px", "2xl": "48px", "3xl": "64px",
} as const;

export const radius = {
  sm: "8px", md: "12px", lg: "16px", xl: "24px", pill: "9999px",
} as const;

export const motion = {
  fast: { duration: "120ms", easing: "cubic-bezier(0.2, 0, 0, 1)" },
  normal: { duration: "220ms", easing: "cubic-bezier(0.25, 0.1, 0.25, 1)" },
  slow: { duration: "320ms", easing: "cubic-bezier(0.22, 1, 0.36, 1)" },
} as const;
