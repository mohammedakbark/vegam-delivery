# ADR-0001: One Flutter codebase, two entry points

- **Status:** Accepted · 2026-12-18

## Context
The brief asks for an admin panel (web) and a shop-owner portal (mobile). Both work on the same
data (shops, products), share validation rules, and should look like one product.

## Decision
A single Flutter project with two entry points:

- `lib/main_admin.dart` → admin panel, built with `flutter build web -t lib/main_admin.dart`
- `lib/main_shop.dart` → shop-owner app, built with `flutter build apk -t lib/main_shop.dart`

Both call a shared `bootstrap(AppFlavor)`. Domain models, repositories, validators and the
design system are shared. Each role has its own router and its own `presentation/admin` or
`presentation/owner` folders.

## Consequences
- ✅ No duplicated models, validators or theme. One fix applies to both apps.
- ✅ One repo, one CI pipeline, one set of docs.
- ⚠️ The APK also contains admin UI code. This is acceptable because **no security depends on the
  client** (see ADR-0005). An admin screen in the APK can't do anything the database refuses.
- ⚠️ Shared code must stay platform-neutral (e.g. image bytes, not `dart:io` `File`, so it works on web).

## Alternatives considered
- **Two separate apps + a shared Dart package (pub workspace):** cleaner binary separation, but
  more setup and harder dependency management for a 2-day prototype.
- **One app that switches UI by role at runtime:** a mobile admin panel isn't asked for, and it
  mixes the two navigation models.
