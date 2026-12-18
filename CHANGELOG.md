# Changelog

All notable changes, grouped from the Conventional Commits history.

## [1.0.0] - 2026-12-18

### Added
- **Database:** 7 Supabase migrations:
  - schema with CHECK constraints mirroring the client validators;
  - server-assigned roles via the `handle_new_user` trigger, and `is_admin()`;
  - RLS on every table, with all privileges revoked from `anon`;
  - `guard_shop_write()` approval-workflow trigger;
  - storage buckets with per-user folder policies, 5 MB and image types only;
  - realtime publication and the admin-only `admin_dashboard_stats()` RPC;
  - explicit least-privilege table grants for `authenticated` (migration 7).
- **Core:**
  - sealed `AppFailure` plus an error mapper;
  - `realtimeWatch` (debounced refetch on change);
  - validators, formatters, input formatters;
  - secure session storage;
  - domain models and repository interfaces with Supabase implementations.
- **Design system:** tokens, a Material 3 theme, about 30 components, and bundled Inter.
- **App shell:**
  - shared `bootstrap()`;
  - admin router (admins only, keeps deep links);
  - shop router (onboarding state machine);
  - admin and owner auth screens.
- **Shop owner app:**
  - registration wizard with photo and GPS;
  - live status screens;
  - home;
  - products (add, edit, delete, availability toggle);
  - profile.
- **Admin panel:**
  - live dashboard;
  - shop list with search, category, zone and status filters and pagination;
  - shop detail with products;
  - add and edit;
  - approve, reject with reason, activate and deactivate.
- **Platform:**
  - brand launcher icons, favicon and PWA icons;
  - Android permissions;
  - branded launch and boot screens;
  - Firebase Hosting security headers.
- **Tooling:**
  - `tool/seed.dart` (demo data);
  - `tool/security_check.dart` (17 denials + 4 controls against the live API, 21/21 passing);
  - GitHub Actions CI (format, analyze, test, web and APK builds).
- **Docs:**
  - brief, traceability, architecture, database, security, design system, setup, testing,
    AI usage, demo script;
  - 8 ADRs, the plan, the progress log, `CLAUDE.md`.

### Fixed
- UI polish from the end-to-end walkthrough: a discard guard on the product form, a status dropdown on
  phone-width shop lists, compact stat tiles, delete feedback, image framing, and aligned prefixes and
  dropdown icons (list in `docs/07-testing.md`).

### Changed
- Dropped code generation (riverpod_generator/freezed/json_serializable) because it can't be
  resolved on Flutter 3.38. Providers and models are hand-written (ADR-0004).
- Shop owners have no UPDATE permission on shops (least privilege), which is stricter than the
  initial plan.
