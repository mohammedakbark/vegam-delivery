# Vegham Delivery: Admin Panel & Shop Owner App

[![CI](https://github.com/mohammedakbark/vegam-delivery/actions/workflows/ci.yml/badge.svg)](https://github.com/mohammedakbark/vegam-delivery/actions/workflows/ci.yml)

Flutter machine test for **Vegham Delivery**. **One Flutter codebase builds two apps** on a
Supabase backend:

| App | Platform | Entry point |
|---|---|---|
| **Admin Panel**: live dashboard, shop management, approvals, filters, products per shop | Flutter **Web** | `lib/main_admin.dart` |
| **Shop Owner App**: registration with photo + GPS, approval flow, product management | **Android** | `lib/main_shop.dart` |

## Links

| | |
|---|---|
| 🌐 **Admin panel (live)** | https://vegam-delivery.web.app |
| 📱 **Shop app APK** | [Download vegham-shop-v1.0.0.apk](https://github.com/mohammedakbark/vegam-delivery/releases/download/v1.0.0/vegham-shop-v1.0.0.apk) ([release notes](https://github.com/mohammedakbark/vegam-delivery/releases/tag/v1.0.0)) |
| 🎬 **Screen recording** | Sent to the reviewers directly with this submission (walkthrough follows [the demo script](docs/09-demo-script.md)) |
| 💻 **Repository** | https://github.com/mohammedakbark/vegam-delivery |

## Test credentials (sample data)

| Role | Email | Password | What you'll see |
|---|---|---|---|
| **Admin** (web) | `admin@vegham.test` | `Admin@1234` | Dashboard, all shops, approvals |
| Owner: **active** shop | `owner.active@vegham.test` | `Owner@1234` | Home, products (full management) |
| Owner: **pending** shop | `owner.pending@vegham.test` | `Owner@1234` | "Awaiting approval" (live) |
| Owner: **rejected** shop | `owner.rejected@vegham.test` | `Owner@1234` | Rejected, with the admin's reason |
| Owner: **deactivated** shop | `owner.inactive@vegham.test` | `Owner@1234` | "Shop deactivated" |

New owners can also **sign up in the app**. Their shop then waits for admin approval.

## Features

### Admin panel (web)
- **Live dashboard:**
  - total, active, pending and rejected shops, and total products;
  - pending approvals with one-click approve/reject;
  - shops-by-zone chart and recent registrations;
  - everything updates in real time.
- **Shop management:**
  - search, **category** and **delivery-zone** filters, status segments with counts;
  - server-side pagination;
  - table on desktop, cards on mobile.
- **Shop detail:**
  - all registration data, with **Open in Maps** for the GPS location;
  - review info, and the shop's products (live).
- **Actions:**
  - add and edit shops;
  - **approve**, **reject** (with an optional reason) and **activate/deactivate**.
- **Responsive:** sidebar on desktop, drawer below 900 px.

### Shop owner app (Android)
- Sign up and sign in (email + password). The session is stored in the Android Keystore.
- **4-step registration wizard:**
  1. owner name, mobile, email;
  2. shop name, category, address, **zone 1–6**;
  3. **shop photo** (camera or gallery) and **GPS** (with permission handling);
  4. review and submit.
- **Approval flow:**
  - the shop stays **pending** until an admin approves it;
  - the app switches screens **by itself** when the admin approves, rejects (showing the reason)
    or deactivates.
- **Products:**
  - name, image, category, selling price, offer price, unit, quantity, description;
  - edit and delete;
  - **mark available or out of stock** with one switch;
  - search and stock filters.

## Tech stack

| Area | Choice |
|---|---|
| UI | Flutter 3.38 (Dart 3.10): Web (admin) + Android (shop) from one codebase |
| State management | Riverpod 3 (hand-written providers, no code generation) |
| Routing | go_router with role and state guards |
| Backend | **Supabase**: Postgres + Row-Level Security, Auth, Storage, Realtime |
| Device | image_picker (camera/gallery), geolocator (GPS), url_launcher (Maps) |
| Quality | very_good_analysis (0 issues), 108 unit/widget tests, mocktail, GitHub Actions CI |
| Hosting | Firebase Hosting (admin web, security headers); APK on GitHub Releases |

**AI tools:** the app has no AI features. The development workflow used **Claude Code**
(Anthropic's agentic CLI) for:
- planning and architecture decisions;
- implementation, including two parallel sub-agents for the two apps;
- review and documentation.

The developer directed scope, design and verification. Details are in
[`docs/08-ai-usage.md`](docs/08-ai-usage.md).

## Architecture in brief

```
lib/
  main_admin.dart · main_shop.dart · bootstrap.dart   # two entry points, one bootstrap
  app/        routers (admin: role gate · shop: onboarding state machine), shells
  core/       design_system · errors (sealed AppFailure) · network (realtime) · utils (validators)
  features/   auth · shops · products · dashboard · media · location
              └─ domain (pure Dart) ← data (Supabase) ← presentation/{admin, owner, shared}
supabase/migrations/   schema · RLS · guard trigger · storage · realtime + stats RPC
tool/                  seed.dart · security_check.dart
```

- **Security lives in the database.** The apps ship only the public anon key. RLS, a workflow
  guard trigger, storage folder policies and an admin-only RPC enforce the permission matrix.
  [`tool/security_check.dart`](tool/security_check.dart) proves it by attacking the live API
  with that same key.
- **Live updates:** realtime events trigger a debounced, RLS-filtered refetch. The UI never
  patches state from event payloads.
- **Design system:** tokens and about 30 custom components, based on the green "premium"
  reference design.

## Quick start

```bash
flutter pub get
cp env.example.json env.json          # fill SUPABASE_URL + SUPABASE_ANON_KEY
npx supabase link --project-ref <ref> && npx supabase db push
cp tool/.env.example tool/.env        # + service-role key (local only, never committed)
dart run tool/seed.dart               # demo data and logins above

flutter run -d chrome -t lib/main_admin.dart --dart-define-from-file=env.json   # admin (web)
flutter run -t lib/main_shop.dart --dart-define-from-file=env.json              # shop (Android)
```
Full guide: [`docs/06-setup-and-deployment.md`](docs/06-setup-and-deployment.md).

## Documentation

| Doc | Contents |
|---|---|
| [00 · Assessment brief](docs/00-assessment-brief.md) | The original task |
| [01 · Requirements traceability](docs/01-requirements-traceability.md) | Every requirement → code → test |
| [02 · Architecture](docs/02-architecture.md) | Diagrams, layers, state, realtime, routing, errors |
| [03 · Database](docs/03-database.md) | ER diagram, constraints, triggers, RPC, storage |
| [04 · Security](docs/04-security.md) | Threat model, permission matrix, verification |
| [05 · Design system](docs/05-design-system.md) | Tokens, components, UX decisions |
| [06 · Setup & deployment](docs/06-setup-and-deployment.md) | Supabase, run, build, deploy, CI |
| [07 · Testing](docs/07-testing.md) | Strategy, test inventory, E2E checklist |
| [08 · AI usage](docs/08-ai-usage.md) | How AI was used, guardrails, what it got wrong |
| [09 · Demo script](docs/09-demo-script.md) | Screen-recording walkthrough |
| [ADRs](docs/adr/README.md) | 8 architecture decision records |
| [Implementation plan](docs/plan/implementation-plan.md) · [Progress log](docs/progress-log.md) · [CHANGELOG](CHANGELOG.md) | Plan and history |
| [CLAUDE.md](CLAUDE.md) | Rules for AI agents working in this repo |

## Scope
Built exactly what the brief asks for, plus the quality work described above. **Deliberately not
built:**
- phone OTP, customer ordering, push notifications, map picker;
- re-submitting a rejected registration, deleting shops, admins creating owner logins;
- dark mode, iOS, production signing.
