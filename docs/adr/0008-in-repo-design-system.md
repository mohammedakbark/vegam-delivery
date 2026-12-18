# ADR-0008: In-repo design system

- **Status:** Accepted · 2026-12-18

## Context
The UI should feel premium and consistent across a web admin and a mobile app, and stay maintainable.

## Decision
`lib/core/design_system/`:
- **tokens/**: colours, typography, spacing, radii, shadows. The only place raw values appear.
- **theme/**: a `ThemeData` built from the tokens.
- **components/**: single-purpose custom widgets (`AppButton`, `AppTextField`, `StatusBadge`,
  `StatCard`, `GreenHeaderScaffold`, `AdminShell`, …). Feature code composes these and never
  styles raw Material widgets inline.

The visual direction (deep green gradient headers, sage canvas, white rounded cards, black pill
CTAs) follows reference shots chosen by the developer. See [05-design-system.md](../05-design-system.md).

## Consequences
- ✅ A visual change is made in one place. Features stay small and readable.
- ✅ Components are covered by widget tests in isolation.
- ⚠️ It takes some up-front time before the first screen. That cost is paid back by both apps.
