# ADR-0004: Riverpod 3 without code generation; hand-written models

- **Status:** Accepted · 2026-12-18

## Context
The original plan used `riverpod_generator`, `freezed` and `json_serializable`. On Flutter 3.38.8
the versions couldn't be resolved: the generators' `analyzer`/`meta`/`test` requirements clash with
the versions the Flutter SDK pins (`meta 1.17.0`, `test_api 0.7.7`). Getting it to work would mean
pinning old versions by trial and error against a tight deadline.

## Decision
- Use **Riverpod 3 written by hand**: `Provider`, `StreamProvider`, `Notifier`, `AsyncNotifier`
  (and `.family` where needed).
- Write **immutable models by hand** (`final` fields, `const` constructor, `fromJson`, `toJson`,
  `copyWith`, value `==`/`hashCode`). There are only four models.

## Consequences
- ✅ Builds on the current stable SDK with no version pinning.
- ✅ No `build_runner` step and no generated files to commit or keep in sync.
- ✅ Every line can be explained in a review. Nothing is "magic".
- ⚠️ About 150 lines of model boilerplate. It is covered by model JSON round-trip unit tests.

## Alternatives considered
- **Pin older generator versions:** costs time and leaves the project on old toolchains.
- **Provider / Bloc:** Riverpod gives compile-safe dependency injection, easy test overrides
  and first-class async/stream state, which fit a realtime app.
