# ADR-0003: Feature-first layering, no use-case layer

- **Status:** Accepted · 2026-12-18

## Context
The code must be easy to navigate, test and explain, and it must be written in about 1.5 days.

## Decision
`lib/features/<feature>/{data,domain,presentation}`:
- **domain**: entities (immutable models) and repository **interfaces**. No Flutter or Supabase imports.
- **data**: Supabase implementations of those interfaces. Supabase exceptions are mapped to `AppFailure`.
- **presentation**: pages, feature widgets and Riverpod controllers. Split into `admin/` and
  `owner/` where the two apps differ.

Cross-cutting code (design system, errors, config, network, utils) lives in `lib/core/`.

Controllers call repositories **directly**. There is no separate use-case/interactor layer.

## Consequences
- ✅ The UI depends only on interfaces, so tests override repository providers with fakes.
- ✅ Everything about a feature lives in one folder.
- ⚠️ If business logic grows (pricing rules, order flows), a use-case layer can be added per
  feature without touching the others.

## Alternatives considered
- **Full Clean Architecture (use cases for every action):** adds one-line pass-through classes
  for every action and makes the code harder to explain at this scale.
- **Layer-first (`lib/models`, `lib/screens`, …):** fine for small apps, but a feature ends up spread across the tree.
