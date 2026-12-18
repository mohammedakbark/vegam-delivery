# Vegham Delivery: Admin Panel + Shop Owner App
**Stack:** Flutter (one codebase, two apps) · Supabase · Riverpod 3 (no code generation). **Deadline:** evening of Dec 19.

## Final status (Dec 18, 15:34 IST): delivered, a day early
- Everything in sections 1–5 was built, minus what "Out of scope" lists. Nothing on the cut list had
  to be dropped.
- Verification (section 7): 0 analyzer issues, 108 tests, `security_check` 21/21, CI green, and the
  manual checklist in `07-testing.md`. Rows 13, 14 and 16, and the APK on a physical phone, were not
  run by hand.
- Delivered: admin panel at https://vegam-delivery.web.app, APK on GitHub Release `v1.0.0`, test
  logins in the README, and a screen recording sent to the reviewers directly.
- The step-by-step story, with the problems and fixes, is in `docs/progress-log.md`.

## Status (early Dec 18): what changed since the plan was approved
- **Done:**
  - `flutter create --project-name vegham_delivery --org com.vegham --platforms android,web --empty .` ran in `C:\Users\Akbar\Desktop\v-d`.
  - Runtime packages were added and resolve: supabase_flutter 2.18, flutter_riverpod 3.3, go_router 17, image_picker, geolocator 14, cached_network_image, url_launcher, flutter_secure_storage 11, intl, uuid.
- **Blocked, and resolved by changing the plan:**
  - The code-generation tools (`riverpod_generator`, `freezed`, `json_serializable`) can't be resolved on Flutter 3.38. Their analyzer, meta and test versions clash with the versions the SDK pins.
  - Getting them to work means pinning old versions by trial and error, which isn't worth it against the Dec 19 deadline.
  - **Decision:** no code generation at all.
    - Hand-written Riverpod 3 `Notifier`/`AsyncNotifier`/`StreamProvider`.
    - Hand-written immutable models (`fromJson`/`toJson`/`copyWith`/`==`), only 4 of them.
  - The next step is to remove `riverpod_annotation`, `freezed_annotation` and `json_annotation` from `pubspec.yaml`.
- **Dev packages that do resolve (checked with a dry run):** `very_good_analysis 10.1.0`, `mocktail 1.0.5`. `build_runner` is no longer needed.
- **ADR-0004 now reads:** "Riverpod without codegen + hand-written models: SDK-compatible, nothing generated to commit, faster builds, easier to explain."

## Context
Vegham Delivery's Flutter Developer machine test has two parts:
- **Module 1:** an admin panel for the web (dashboard, shop management).
- **Module 2:** a shop owner app for mobile (registration that waits for admin approval, then product management).

The graders score functionality, UI/UX, code quality, security, and **your ability to explain the implementation**. You have 3+ years of experience, so the work has to read as senior-level throughout:
- a deliberate architecture;
- security enforced on the server;
- a reusable design system (custom widgets) with a premium feel;
- tests and CI;
- **everything documented**: plans, decisions, notes, setup, and how AI was used.

**Agreed decisions:**
- Same Flutter project for admin and shop.
- Supabase backend.
- Riverpod.
- AI = a documented AI-assisted dev workflow, not an AI feature in the app.
- UI follows the green "premium" reference screenshots you shared.

**My assumptions (correct me if wrong):**
- India market: +91 mobile numbers, ₹ prices.
- One shop per owner account.
- Email + password login (no OTP).
- Seed images are placeholders; real uploads are shown in the demo.

**Environment:**
- Flutter 3.38.8 / Dart 3.10, Android SDK 36 (licences not yet accepted), Chrome, Node 22, Firebase CLI 14, git.
- No `gh`; the Supabase CLI runs via `npx supabase`.
- The project folder `C:\Users\Akbar\Desktop\v-d` is empty.

---

## 1. Architecture
**Shape: one Flutter codebase with two entry points.** Both apps share the domain, data, design system and core code. Each role gets its own presentation layer and router.
```
main_admin.dart ─┐                     ┌─ features/*/presentation/admin/   (web)
                 ├─ bootstrap(flavor) ─┤
main_shop.dart ──┘                     └─ features/*/presentation/owner/   (android)
                     core/ (config, design_system, errors, network, utils)
                     features/*/domain (entities, repo interfaces) ← features/*/data (Supabase impl)
```
**Pattern:** feature-first, with data, domain and presentation layers.
- Repository *interfaces* live in the domain layer; Supabase *implementations* live in the data layer.
- The UI depends only on interfaces, so tests can swap in fake repositories through Riverpod overrides.
- There is no separate use-case layer. Controllers call repositories directly. That is a deliberate choice to avoid ceremony; it is recorded in ADR-0003.

```
lib/
  main_admin.dart · main_shop.dart · bootstrap.dart   # env check, Supabase init, ProviderScope, global error hooks
  app/  admin_app.dart · shop_app.dart · router/{admin_router, shop_router, routes}.dart
  core/
    config/        env.dart (dart-define, fails fast), app_flavor.dart
    design_system/ tokens/ · theme/ · components/{buttons,inputs,cards,feedback,layout,media,navigation,charts}/
    errors/        failure.dart (sealed AppFailure) · error_mapper.dart (Postgrest/Auth/Storage → AppFailure)
    network/       supabase_providers.dart · realtime_watch.dart (change-notify → debounced refetch stream)
    storage/       secure_session_storage.dart (flutter_secure_storage as Supabase LocalStorage on mobile)
    utils/         validators.dart · input_formatters.dart · formatters.dart (₹, dates) · logger.dart
    constants/     shop_category.dart · product_category.dart · product_unit.dart · delivery_zone.dart (enums + labels + icons)
  features/
    auth/       data · domain (AppUser, UserRole) · presentation/{admin,owner,shared}
    shops/      data · domain (Shop, ShopStatus, ShopFilter, ShopRepository) · presentation/{admin,owner}
    products/   data · domain (Product, ProductRepository) · presentation/{admin,owner}
    dashboard/  data · domain (DashboardStats) · presentation/admin
    media/      data/image_upload_service.dart (pick → compress → upload to uid folder → replace/delete old)
    location/   data/location_service.dart (geolocator wrapper + permission states)
```
**Tooling:**
- Hand-written immutable models with `fromJson`, `toJson`, `copyWith` and value equality. There are only 4: `Shop`, `Product`, `AppUser`, `DashboardStats`.
- Hand-written Riverpod 3 providers: `Provider`, `StreamProvider`, `Notifier`, `AsyncNotifier`. No code generation (ADR-0004).
- `go_router`, with redirect guards driven by auth and role state.
- `very_good_analysis` lints (with `public_member_api_docs` turned off).

**Error handling:**
- Repositories throw a typed `AppFailure`.
- Controllers expose `AsyncValue`.
- The UI renders it through `AsyncValueView` (loading skeleton, error with retry, or data).
- Mutations report results through toasts, via one `ref.listen` helper.

---

## 2. Backend (Supabase)
**Versioned migrations** live in `supabase/migrations/`, one per concern, and are applied with `npx supabase db push`:
1. `init_schema`
   - enums: `user_role`, `shop_status`
   - tables: `profiles`, `shops`, `products`
   - CHECK constraints, indexes, and `updated_at` triggers
2. `auth_profiles`
   - `handle_new_user()` trigger: **always** creates the profile with role `shop_owner` (the role is never read from client metadata)
   - `is_admin()`: SECURITY DEFINER, with `search_path=''`
3. `rls_policies`: every table has RLS enabled, and the anon role is denied everything.
4. `guards`: the shop guard trigger.
   - A non-admin INSERT is forced to `pending`, `is_active=false`, `owner_id=auth.uid()`.
   - A non-admin UPDATE that touches `status`, `is_active`, `owner_id`, `rejection_reason` or `reviewed_*` is rejected.
   - An admin status change stamps `reviewed_at` and `reviewed_by`.
5. `storage`
   - Buckets `shop-photos` and `product-images`: public read, 5 MB limit, jpeg/png/webp only.
   - Write policies allow uploads only into the user's own `{uid}/` folder (or anywhere for an admin).
6. `realtime_and_rpc`
   - Adds `shops` and `products` to the `supabase_realtime` publication.
   - `admin_dashboard_stats()` returns the 5 counts plus shops per zone as JSON, and raises an error for non-admins.

**Tables:**
- `shops`, with these columns:
  - `owner_id` (unique, nullable for shops the admin adds), `owner_name`, `shop_name`
  - `mobile` (E.164, `^\+91[6-9]\d{9}$`), `email`, `category`, `address`, `zone` (1–6)
  - `photo_url`, `latitude`, `longitude`
  - `status`, `is_active`, `rejection_reason`, `reviewed_at`, `reviewed_by`, timestamps
- `products`, with these columns:
  - `shop_id` (cascade delete), `name`, `image_url`, `category`
  - `selling_price` > 0, `offer_price` (null, or between 0 and the selling price), `unit`, `quantity` ≥ 0
  - `description`, `is_available`, timestamps

**Dashboard definitions:**
- Total = all shops.
- Active = `approved AND is_active`.
- Pending and Rejected = count by status.
- Products = all products.

**Permission matrix** (enforced by RLS; the UI gates are UX only):

| | Admin | Shop owner |
|---|---|---|
| profiles | read all | read own; no writes (role can't be changed) |
| shops | full CRUD except delete | read/insert/update **own**; can't change status, active flag, owner or rejection reason |
| products | read all | read own; insert/update/delete **only while own shop is approved and active** |
| storage | write anywhere | write only under `{uid}/` |
| stats RPC | yes | no |

**Other security measures:**
- On mobile the session is stored in the secure keystore (`flutter_secure_storage`).
- Password policy: at least 8 characters, letters + digits (client-side and in Supabase Auth settings).
- The search input is escaped before it goes into PostgREST filters.
- The service-role key exists only in the local seed script's environment and is never committed or shipped.
- Firebase Hosting sends security headers: `X-Frame-Options`, `nosniff`, `Referrer-Policy`, `Permissions-Policy`.
- Admins are created only through SQL or the seed script, never through the app.

---

## 3. Design system (from your reference screens)
**Look:**
- A deep forest-green gradient header.
- A soft sage canvas.
- White cards with large radii.
- **Black pill** primary buttons, outline pill secondary buttons, round outline icon buttons.
- Pill list rows with icon circles.
- Green "Active" badges.
- Thin segmented step bars.
- Rounded dialogs and bottom sheets with a ✕ close button.
- Soft shadows.

**Tokens (`core/design_system/tokens`):**

| Token | Value |
|---|---|
| greenDeep → greenMid (header/sidebar gradient) | `#1E4632 → #3F7A57` |
| primary | `#2F6B4A` |
| primarySoft (badges, chart bars) | `#DCEBE1` |
| canvas (sage) | `#E7ECE9` |
| surface / surfaceMuted | `#FFFFFF` / `#F3F5F4` |
| ink (CTA) | `#121614` |
| text primary / secondary / tertiary | `#1B1F1D` / `#69736D` / `#9AA39E` |
| border | `#E2E7E4` |
| success | `#2F7A4F` on `#E1F0E6` |
| warning (pending) | `#B7791F` on `#FBF1DC` |
| danger | `#E0483E` on `#FDE8E6` |

- **Type:** Inter (font files bundled, so it works offline and loads fast). Display 28/700, Title 20/700, Headline 17/600, Body 15/400, Label 13/500, Caption 12/500.
- **Radii:** 12 / 16 / 20 / 28 / pill. **Spacing:** multiples of 4 px. **Shadows:** a single soft elevation level.

**Components:** each is a single-purpose widget, documented in `docs/05-design-system.md`.
- **layout/**
  - `GreenHeaderScaffold`: gradient header with logo, title and avatar, over a rounded white sheet (mobile)
  - `AdminShell`: green sidebar with pill navigation, a top bar, and a sage content area; collapses to a drawer below 900 px
  - `Breakpoints` / `ResponsiveBuilder`
  - `SectionHeader`
  - `AppCard`
- **buttons/**
  - `AppButton`: primary (ink), secondary (outline), tonal and danger variants; sizes; loading and disabled states; optional icon
  - `AppIconButton`: round outline
- **inputs/**
  - `AppTextField`: label above the field
  - `AppDropdownField<T>`
  - `AppSegmentedControl<T>`
  - `AppSwitchTile`
  - `PriceField`
  - `ImagePickerField`: preview, replace, remove; camera or gallery on mobile, file picker on web
  - `LocationCaptureField`: permission states, accuracy, map link
- **cards/**
  - `StatCard`: icon circle, value, label, live pulse
  - `ShopCard`
  - `ProductCard`
  - `InfoRow`: icon circle + label + value (like "Older Adult / Sensor / Date" in your reference)
  - `ListRowTile`: pill row with icon + chevron
- **feedback/**
  - `StatusBadge`: pending / approved / rejected / active / inactive / in stock / out of stock
  - `AsyncValueView`
  - `EmptyState`
  - `ErrorState`
  - `Skeleton` (shimmer, no extra package)
  - `AppToast`
  - `AppDialog` / `ConfirmSheet`
  - `RejectReasonDialog`
- **media/**: `AppNetworkImage` (cached, with a category-icon placeholder), `AppAvatar`, `BrandLogo` (custom "V" leaf mark)
- **navigation/**: `AppBottomNav`
- **charts/**: `ZoneBarChart` (custom-painted soft-green bars, like the activity chart in your reference)
- **steps/**: `StepProgressBar` (segmented, like your "Add new sensor" sheet)

---

## 4. Features and UX
### Admin panel (Flutter Web)
- **Login:** brand card on the sage background. A non-admin account is signed out with "Not authorised".
- **Dashboard (live):**
  - 5 `StatCard`s.
  - "Pending approvals" list with quick Approve/Reject.
  - Shops-per-zone bar chart.
  - Recent registrations.
- **Shops:**
  - Search, plus filters for category, zone 1–6 and status (chips).
  - Server-side pagination (20 per page).
  - DataTable on wide screens, `ShopCard` list on narrow ones.
  - Row menu: View / Edit / Approve / Reject / Activate or Deactivate.
- **Shop detail:**
  - Header with photo, status badge and actions.
  - `InfoRow`s for every field, including GPS with "Open in Google Maps".
  - A Products tab (the shop's products, with stock and availability).
- **Add/Edit shop:**
  - A two-column responsive form with the same validators as the app.
  - Photo upload.
  - Latitude/longitude typed in.
  - Shops the admin adds have no owner account and default to approved.

### Shop owner app (Android)
- **Auth:**
  - Login and Sign up screens.
  - Shown over a green gradient hero.
  - Turn off "Confirm email" in Supabase so the demo goes smoothly.
- **Router state machine:**

  | Shop state | Screen |
  |---|---|
  | none | Registration wizard |
  | `pending` | Awaiting approval (live: flips the moment the admin approves) |
  | `rejected` | Rejected, with the reason |
  | approved but inactive | Deactivated notice |
  | approved and active | Main app |

- **Registration wizard** (`StepProgressBar`, 4 steps):
  1. Owner: name, mobile, email.
  2. Shop: name, category, address, zone.
  3. Photo and GPS: camera or gallery; capture location, handling denied and permanently denied permissions.
  4. Review and submit, with upload progress.

  Each step is validated before you can move on.
- **Main app (bottom nav):**
  - Home: shop status card, product counts (total, in stock, out of stock), quick "Add product".
  - Products:
    - Search, and filter chips for in stock / out of stock.
    - `ProductCard` with an inline availability switch.
    - Edit and delete (delete asks for confirmation).
  - Profile: shop info and logout.
- **Product form (bottom sheet or page):**
  - Image, name, category, selling price, offer price (≤ selling price), unit, quantity, description, availability.
- **Android setup:**
  - Manifest: INTERNET (required for a release build) plus fine and coarse location.
  - App label "Vegham Shop".
  - Adaptive icon.

**Live updates:** `realtime_watch` subscribes to table changes, debounces them by 300 ms, and refetches the affected query. These screens use it:
- Dashboard
- Shop list
- Shop detail
- Owner status
- Owner products

---

## 5. Documentation (written as we go, in the repo)
| File | Contents |
|---|---|
| `README.md` | Overview, screenshots, live links (web, APK), test logins, quick start, tech + AI tools |
| `CLAUDE.md` | Rules for AI agents working in this repo: architecture rules, conventions, commands, what not to do |
| `docs/00-assessment-brief.md` | The original task, word for word |
| `docs/01-requirements-traceability.md` | Every requirement mapped to where it is implemented, how it is verified, and its status |
| `docs/02-architecture.md` | Mermaid system, layer and data-flow diagrams; folder map; state and routing |
| `docs/03-database.md` | ER diagram, tables and constraints, triggers, RPC, realtime, migrations |
| `docs/04-security.md` | Threat model, permission matrix, enforcement layers, security-check results, known trade-offs |
| `docs/05-design-system.md` | Tokens, component catalogue with usage, UX decisions, reference inspiration |
| `docs/06-setup-and-deployment.md` | Supabase setup, env, run, build APK, deploy web |
| `docs/07-testing.md` | Test strategy, commands, end-to-end checklist with results |
| `docs/08-ai-usage.md` | Honest record of the AI-assisted workflow (Claude Code): spec → plan → implement → review, and what was checked by hand |
| `docs/09-demo-script.md` | Step-by-step script for your screen recording |
| `docs/adr/0001…0008` | Decisions: one codebase/two entry points · Supabase · feature-first layering · Riverpod without codegen + hand-written models · authorisation in the database · realtime refetch pattern · public image buckets trade-off · in-repo design system |
| `docs/plan/implementation-plan.md` | This plan, kept up to date |
| `docs/progress-log.md` | Dated notes: what was done, decisions, problems and fixes |
| `CHANGELOG.md` | Conventional-commit summary, ending at the v1.0.0 tag |

---

## 6. REVISED timeline (user, Dec 18): finish by the EVENING OF DEC 19
- Not built at all: everything in "Out of scope" plus the status-history audit (its table, trigger and UI).
- **Dec 18, rest of the day:**
  - setup + docs skeleton
  - Supabase migrations + seed
  - core
  - design system
  - auth for both apps
  - start the shop app
- **Dec 19 morning:**
  - Shop app: registration wizard, status, products CRUD
  - Admin app: dashboard, shops list/filters, detail, add/edit, actions
  - The two tracks run as parallel agents.
- **Dec 19 afternoon:**
  - tests + security_check + review fixes
  - CI
  - build the web app and deploy it to Firebase Hosting
  - build the APK
  - push to GitHub
  - final docs
- **Dec 19 evening:** you record the demo and submit.
- **Cut order if behind:** zone chart → CI → home counts → pagination.

### Step details, in order (commit after each step)
**Dec 18, Foundation:**
1. Setup (project already created):
   - fix pubspec (remove the codegen annotation packages, add `very_good_analysis` and `mocktail` as dev dependencies)
   - `analysis_options.yaml`
   - `git init` + `.gitignore` (including `env.json`)
   - folder skeleton
   - `CLAUDE.md`
   - docs skeleton: brief, traceability, ADRs, architecture, this plan, progress log
2. Supabase:
   - migrations 1–6
   - `db push`
   - `tool/seed.dart`: 1 admin; owners in the approved+active, pending, rejected and deactivated states; shops added by the admin across every zone and category; about 20 products
3. Core:
   - env/bootstrap
   - error mapper
   - providers
   - `realtime_watch`
   - secure session storage
   - validators (unit tests written first)
   - the 4 models
4. Design-system tokens and theme, plus the core components (buttons, inputs, cards, badges, scaffolds, feedback).
5. Auth for both apps: login, sign up, role gate, both routers with guards.

**Your tasks today:**
- Create the Supabase project and share its keys.
- Accept the Android licences.
- Have an emulator or phone ready.

**Dec 19 morning, Features:** core is frozen; two parallel tracks.
- **Track A, shop app:**
  - registration wizard (photo + GPS)
  - status screens (live)
  - home
  - products CRUD + availability
  - profile
- **Track B, admin:**
  - shell
  - live dashboard
  - shops list with filters, search and pagination
  - detail with products
  - add/edit
  - approve, reject, activate

→ An end-to-end smoke test on the emulator plus Chrome.

**Dec 19 afternoon, Harden and ship:**
1. Tests and checks:
   - unit, controller and widget tests
   - `tool/security_check.dart`
   - a review pass, then fixes
   - CI
   - empty, loading and error states
   - responsive pass
2. Builds:
   - `flutter build web -t lib/main_admin.dart` → Firebase Hosting
   - `flutter build apk --release -t lib/main_shop.dart`
3. Push to GitHub, and attach the APK to a Release.
4. Finish the docs.

**How the AI-driven workflow runs:**
- Each phase ends with `flutter analyze`, the tests and a commit (conventional commits).
- For Day 2, core is frozen and the two tracks are built by parallel agents with strict folder boundaries. Then I review and integrate.
- You check each milestone before the next one starts.
- Every step is logged in `progress-log.md` and `08-ai-usage.md`.

**Packages:**
- Runtime:
  - `supabase_flutter`
  - `flutter_riverpod`
  - `go_router`
  - `image_picker`, `geolocator`
  - `cached_network_image`
  - `url_launcher`
  - `flutter_secure_storage`
  - `intl`, `uuid`
- Dev:
  - `very_good_analysis`
  - `mocktail`
  - (no codegen)

**Things only you can do** (I'll prompt you at each one):
- Create the Supabase project and share the URL, the anon/publishable key, and the service-role key (used locally only).
- `! npx supabase login`
- `! flutter doctor --android-licenses`
- `! firebase login`
- Create the GitHub repo (no `gh`).
- Record the video.

I'll ask before any push or deploy.

---

## 7. Verification
- **Static checks:**
  - `flutter analyze` reports 0 issues under very_good_analysis.
- **Automated tests (`flutter test`):**
  - validators, model JSON, error mapper
  - controllers with fake repositories (registration submit, approve/reject, product save)
  - widgets (`AppButton` states, `StatusBadge`, a wizard step's validation, the login form)
- **Security (`dart run tool/security_check.dart`)**, against the live project, signed in as the test users. Each of these must be **denied**:
  - an owner reading another owner's shop
  - an owner approving or activating themselves
  - an owner changing their role
  - an owner adding a product while pending
  - an owner writing to another user's storage folder
  - an owner calling the stats RPC
  - the anon role reading anything

  Results are recorded in `04-security.md`.
- **CI:** the GitHub Actions run is green (analyze, test, web build, APK build).
- **Manual end-to-end**, checklist in `07-testing.md`:
  1. Sign up a new owner on Android and complete the wizard with a photo and GPS. The status shows Pending.
  2. The admin dashboard's Pending count goes up live.
  3. Filter by zone and category.
  4. Approve. The phone flips to the main app.
  5. Products CRUD and the availability toggle. Admin detail and Total products update live.
  6. Reject or deactivate. The phone shows the right screen.
  7. Responsive layout at 400 / 800 / 1440 px.
- **Delivery:**
  - The release APK installed on a real device reaches Supabase.
  - The hosted admin URL works in a fresh incognito window.
  - The test logins in the README work.

## Out of scope (YAGNI)
- Phone OTP
- Customer ordering
- Push notifications
- Map picker
- Re-submitting a rejected registration
- Deleting shops
- Admins creating owner logins
- Dark mode (the tokens allow it later)
- iOS build
- Production signing
- An AI feature in the app
