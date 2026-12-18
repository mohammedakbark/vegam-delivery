# Architecture Decision Records

Short records of the significant decisions, why they were made, and what they cost.
Format: Context → Decision → Consequences → Alternatives considered.

| # | Decision | Status |
|---|----------|--------|
| [0001](0001-single-codebase-two-entry-points.md) | One Flutter codebase, two entry points (admin web + shop mobile) | Accepted |
| [0002](0002-supabase-backend.md) | Supabase (Postgres + RLS + Auth + Storage + Realtime) as the backend | Accepted |
| [0003](0003-feature-first-layering.md) | Feature-first layering (data / domain / presentation), no use-case layer | Accepted |
| [0004](0004-riverpod-without-codegen.md) | Riverpod 3 without code generation; hand-written immutable models | Accepted |
| [0005](0005-authorization-in-database.md) | Authorisation enforced in the database (RLS + guard triggers) | Accepted |
| [0006](0006-realtime-refetch-pattern.md) | Realtime as change-notification + debounced refetch | Accepted |
| [0007](0007-public-image-buckets.md) | Public-read image buckets with owner-scoped write paths | Accepted |
| [0008](0008-in-repo-design-system.md) | In-repo design system (tokens + custom components) | Accepted |
