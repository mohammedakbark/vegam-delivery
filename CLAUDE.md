# CLAUDE.md: Guide for AI agents working in this repo

This repo is built with an AI-assisted workflow (see `docs/08-ai-usage.md`). This file holds the
rules any AI agent (or human) must follow. Keep it short and current.

## What this is
Vegham Delivery machine test. **One Flutter codebase, two apps:**
- `lib/main_admin.dart` → **Admin panel** (Flutter Web)
- `lib/main_shop.dart` → **Shop owner app** (Android)

Backend: **Supabase** (Postgres + RLS, Auth, Storage, Realtime). State: **Riverpod 3, no codegen.**

Requirements: `docs/00-assessment-brief.md`. Plan: `docs/plan/implementation-plan.md`.
Decisions: `docs/adr/`.

## Commands
```bash
flutter pub get
flutter analyze                       # must be 0 issues (very_good_analysis)
flutter test                          # unit + widget tests
flutter run -d chrome -t lib/main_admin.dart --dart-define-from-file=env.json
flutter run -t lib/main_shop.dart --dart-define-from-file=env.json      # Android device/emulator
flutter build web -t lib/main_admin.dart --release --dart-define-from-file=env.json
flutter build apk -t lib/main_shop.dart --release --dart-define-from-file=env.json
npx supabase db push                  # apply supabase/migrations to the linked project
dart run tool/seed.dart               # demo data (needs tool/.env with service-role key)
dart run tool/security_check.dart     # proves RLS denies forbidden actions
```

## Architecture rules (do not break)
1. **Feature-first layers:** `lib/features/<f>/{data,domain,presentation}`.
   - `domain/` has no Flutter or Supabase imports. It holds entities and repository interfaces.
   - `data/` implements the interfaces and maps every Supabase exception to `AppFailure`
     (`core/errors/error_mapper.dart`).
   - `presentation/` depends on **interfaces via providers**, never on `Supabase.instance` directly.
2. **Role-specific UI** goes in `presentation/admin/` or `presentation/owner/`. Shared UI goes in
   `presentation/shared/` or `core/design_system/components/`.
3. **Design system only:** use tokens (`AppColors`, `AppSpacing`, `AppRadii`, `AppTypography`) and
   components (`AppButton`, `AppTextField`, …). Never use raw hex colours or inline magic numbers in features.
4. **Security lives in the database** (ADR-0005). Every new table gets RLS and policies in a **new**
   migration file. Never edit an applied migration. UI role checks are UX only.
5. **Never** put the service-role key in `lib/`, in `env.json`, or in any committed file.
6. Platform-neutral shared code: use image **bytes** (`Uint8List`), not `dart:io` `File`. The admin app runs on web.
7. Live data uses `core/network/realtime_watch.dart` (ADR-0006). Don't hand-roll channel code in features.
8. Validation lives in `core/utils/validators.dart` (mirrored by DB CHECK constraints). Change both together.

## Conventions
- Riverpod: `Provider` for dependencies, `StreamProvider` for live reads, `AsyncNotifier`/`Notifier`
  for mutations and form state. Expose `AsyncValue` and render it with `AsyncValueView`.
- Models: immutable, `const` constructors, `fromJson`/`toJson`/`copyWith`, value equality.
  DB columns are `snake_case` and Dart fields are `camelCase`. Map them in `fromJson`/`toJson` only.
- File names `snake_case.dart`, one public widget/class per file where practical.
- Commits: Conventional Commits (`feat(admin): …`, `fix(db): …`, `docs: …`, `test: …`, `chore: …`).
- After each work phase: `flutter analyze`, then `flutter test`, then update `docs/progress-log.md`, then commit.

## Scope guard
Only what `docs/00-assessment-brief.md` asks for, plus the polish in the plan. **Out of scope:** phone OTP,
ordering, push notifications, map picker, re-submitting a rejected registration, deleting shops,
admins creating owner logins, dark mode, iOS, production signing, AI features in the app.
