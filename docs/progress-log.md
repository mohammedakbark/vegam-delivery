# Progress Log

Dated working notes: what was done, decisions taken, problems hit and how they were solved.
Newest entries at the bottom of each day.

## 2026-12-18: plan and foundation (10:11 to 11:20 IST)

### Planning
- Read the brief (`docs/00-assessment-brief.md`) and classified it as a new, multi-part project.
  Did a full design pass before writing any code.
- **Decisions with the developer:**
  - Backend: **Supabase** (ADR-0002).
  - State: **Riverpod** (ADR-0004).
  - **One Flutter project** with two entry points (ADR-0001).
  - AI = a documented AI-assisted workflow, not an AI feature in the app.
  - UI follows the developer's green "premium" reference screens (ADR-0008, `05-design-system.md`).
- **Timeline cut:** the developer moved the deadline to **the evening of Dec 19**. Removed the
  status-history audit feature. Kept a strict out-of-scope list (see `CLAUDE.md`).
- The plan is saved in `docs/plan/implementation-plan.md`.

### Setup
- `flutter create --project-name vegham_delivery --org com.vegham --platforms android,web --empty .`
- **Problem:** `riverpod_generator`, `freezed` and `json_serializable` can't be resolved on Flutter 3.38.8.
  Their analyzer, meta and test version ranges clash with the versions the SDK pins (`meta 1.17.0`).
  **Fix:** dropped code generation completely. Using hand-written Riverpod providers and models
  (ADR-0004). Dry run confirmed `very_good_analysis 10.1.0` and `mocktail 1.0.5` resolve.
- Strict lints (`very_good_analysis`). `env.json` is git-ignored, with `env.example.json` as a template.
- Folder skeleton created to match the architecture (`docs/adr/0003`).
- Docs skeleton: brief, plan, 8 ADRs, `CLAUDE.md`, this log.
- GitHub remote: `mohammedakbark/vegam-delivery` (created by the developer).

### Database (Supabase)
- 6 migrations, one per concern (`docs/03-database.md`).
- **Decision:** owners get **no UPDATE policy** on `shops` at all, which is stricter than the first plan
  ("update own"). The brief never asks owners to edit their shop after submitting. Taking the policy
  away entirely is simpler and safer than allowing an update and policing its columns.
  `guard_shop_write()` still blocks workflow columns as a second layer.
- RLS `WITH CHECK` can't compare the old and new row, so a BEFORE trigger protects the approval
  workflow: owner inserts are forced to pending, inactive and `owner_id = auth.uid()`.
- The trigger treats `service_role` and `postgres` as privileged, so the seed script and migrations
  can set any status.
- `admin_dashboard_stats()` RPC: 5 counts plus shops per zone in one round trip. Admin only (`42501`).

### Core
- Sealed `AppFailure` plus `guard()`/`mapError()`, so the UI never sees raw Postgrest, Auth or
  Storage exceptions.
- `realtimeWatch()` treats change events as a refetch signal (debounced 300 ms), never as data (ADR-0006).
- Validators mirror the DB CHECK constraints one-to-one. Written test-first: 47 unit tests.
- `sanitizeSearchTerm()` closes a PostgREST `or()` filter-injection vector in the shop search.

### Design system
- Tokens, a Material 3 theme built from them, and about 30 components built from the developer's
  reference screens (`docs/05-design-system.md`).
- **Inter is bundled** (static TTFs, OFL) instead of using `google_fonts`: works offline, no layout
  shift, same rendering on web and Android.
  **Problem:** Google Fonts serves WOFF to an old browser user agent. **Fix:** downloading with curl's
  default user agent returns TTF URLs.
- 11 widget tests for components. Flutter 3.38 note: `SemanticsFlags.isEnabled` is now a tri-state,
  so the tests use the `containsSemantics(isEnabled: false)` matcher.

### App shell and auth
- `bootstrap()` is shared by both entry points:
  - fail-fast env check and global error hooks;
  - keystore session storage on mobile;
  - `ProviderScope(retry:)` retries only network failures.
- Supabase 2.18 renamed `anonKey` → `publishableKey` in `Supabase.initialize`. Updated to avoid the
  deprecation.
- Riverpod 3 note: `ProviderListenable` now lives in `package:flutter_riverpod/misc.dart`.
- **Admin router:** admins only, and the deep link survives a web refresh (`?from=`).
- **Shop router:** the owner journey is a state machine driven by the live `myShopProvider`
  (register → status → app). When the admin approves, the phone moves on by itself.

### Platform, CI, security tooling
- **Brand icons** are rendered from the same leaf-V geometry as `BrandLogo` (PowerShell
  System.Drawing script): favicon, PWA icons, Android legacy + adaptive icons, and a branded
  launch screen.
- **Android:** INTERNET + location permissions, "Vegham Shop" label, an https VIEW query for
  url_launcher.
- **Web:** title, manifest and theme colour, `noindex`, and an HTML boot loader until Flutter's
  first frame.
- `firebase.json` security headers. The CSP is kept to `frame-ancestors`/`object-src`/`base-uri`/
  `form-action`. A strict `script-src` would need tuning for CanvasKit/wasm, which isn't worth the
  risk under deadline.
- **GitHub Actions:** format → analyze → test → web + APK builds. Placeholder config, so no
  secrets are needed.
- `tool/security_check.dart`: 17 denial checks and 4 positive controls against the live API
  using only the anon key.

### Docs
- Written: `02-architecture`, `03-database`, `04-security`, `05-design-system`, `06-setup-and-deployment`.

## 2026-12-18 (continued): features, backend and verification (11:20 to 14:03 IST)

### Features: two parallel agent tracks
- The core was frozen. Then two Claude Code sub-agents ran in parallel with **strict folder
  boundaries**:
  - **Track A** (shop owner app): `features/*/presentation/owner/**`.
  - **Track B** (admin panel): `features/{dashboard,shops}/presentation/admin/**`.
- Shared contracts were fixed beforehand:
  - routes and placeholder page classes;
  - repository interfaces and providers;
  - design-system components;
  - `ShopStatusBadge`, `ShopCard`, `ProductCard`.
- Each track had to finish with `flutter analyze` at zero issues and its own tests green. Then
  the main session reviewed and integrated the work (`docs/08-ai-usage.md`).

### Supabase project creation
- The new Supabase "Create project" screen has **"Grant API access to new tables automatically"**
  turned **off** by default. Our migrations relied on the old implicit grants. With them off, every
  query from the apps and the seed would fail with `permission denied`.
- **Decision:** keep automatic grants off, which is more secure. Added migration 7
  (`explicit_api_grants`) with least-privilege grants:
  - `authenticated`: select on profiles; select/insert/update on shops; full CRUD on products.
  - `service_role`: all, for the seed only.
  - `anon`: nothing.

  RLS still decides which rows each role can touch.

### Backend live
- Linked the hosted project (Mumbai `ap-south-1`). Supabase CLI 3.x targets the local Docker stack
  by default, so `db push` needs `--remote`.
- Pushed migrations 1–7 and seeded 5 accounts, 10 shops and 23 products. The project uses the new
  `sb_publishable_` / `sb_secret_` API keys, and both Dart clients work with them.
- `tool/security_check.dart`: **21/21 passed** (17 denials + 4 controls). Results are in
  `07-testing.md`.

### End-to-end walkthrough and UI polish
- Both apps were driven by hand: the owner app on the Android emulator and the admin panel in Chrome.
  Chrome ran through a fixed-size iframe at 390, 820 and 1440 px, because the maximised, zoomed
  window ignored resizes.
- **Functional results:** everything passed.
  - Product add with a gallery image, and the offer > selling check.
  - Availability toggle, edit and delete.
  - Combined filters.
  - Approve, and reject with a reason.
  - Deactivate and reactivate. The phone switched screens within about 2 s.
  - Live dashboard counts.

  Results are in the `07-testing.md` checklist.
- **Approve/reject test data:** these were run on two temporary pending shops, inserted with the
  service-role key and deleted afterwards. The seeded pending shops stay untouched for the demo
  recording.
- **Fixes:** about a dozen layout and feedback issues, all listed in `07-testing.md`. The two
  that mattered most:
  - **Discard guard:** a filled product form was silently lost on Back. It now asks "Discard
    changes?".
  - **Phone filters:** on a phone the "Rejected" status filter was unreachable. Status is now a
    dropdown there.
- **Tests:** 108 (discard guard, phone filter layout).

### Release APK
- `flutter build apk --release -t lib/main_shop.dart` built `app-release.apk` (53.6 MB, universal) in about 2 min.
  The build works even though `flutter doctor` still reports unaccepted Android licences: every SDK
  component it needs was already installed by the debug runs.
- Installed over the debug build on the emulator. It signed in and loaded live data and Storage images,
  which proves the release manifest's INTERNET permission. The "Cupertino icons font missing" build
  warning is harmless: the app uses no Cupertino icons.
- **Signing:** the release uses the debug signing key, which fits a test build (production signing is
  out of scope).
- **Release APK feature pass on the emulator:** all passed.
  - Sign-up and the registration wizard: photo upload and GPS stored. The user ran this one.
  - Admin approval, after which the phone opened Home.
  - Product add with a camera photo, availability toggle, edit, and delete with the spinner.
  - The discard guard.
  - The Maps link, which opened Google Maps.

  R8 shrinking broke none of the plugins (image_picker, geolocator, url_launcher, cached images).

## 2026-12-18 (continued): deploy, release and submission (14:03 to 15:34 IST, recording afterwards)

### Admin panel live on Firebase Hosting
- Firebase project `vegam-delivery`, linked in `.firebaserc`. The CLI's saved login had expired, and
  `firebase login` cannot run in Claude Code's `!` shell (it isn't interactive), so the developer ran
  `firebase login --reauth` in a normal terminal.
- Before deploying, the fresh web build was checked: the testing harness page was removed, and the
  only "sb_secret" text in `main.dart.js` is the Supabase library's key-prefix check. The only key in
  the build is the publishable one.
- `firebase deploy --only hosting` → **https://vegam-delivery.web.app**. Checked with `curl`: 200, and
  every security header from `firebase.json` is sent. In Chrome the login page loads with no console
  errors.

### v1.0.0 released
- The tag `v1.0.0` was pushed, and the developer published the GitHub Release from the website. The browser
  tool can't upload a 56 MB file, and no GitHub CLI is installed. The asset is `vegham-shop-v1.0.0.apk`
  (56,153,077 bytes), byte-identical to the APK tested on the emulator.
- The README download link was checked: 200, `application/vnd.android.package-archive`, full size.
- Remaining from the brief: the screen recording.

### Demo data cleanup before the recording
- Removed the shops added during manual testing, at the developer's request: 3 owner/admin test shops
  with filler names plus one added on the live admin panel. Their one product, 4 uploaded images and 2
  test owner logins went with them. Done with the service-role key and explicit IDs; profiles cascaded.
- What remains is the seeded demo set: 10 shops (4 active, 1 deactivated, 3 pending, 2 rejected),
  23 products and the 5 demo accounts. One account that signed up during the session but has no shop
  was left alone.

### Submission complete
- The developer recorded the screen walkthrough following `09-demo-script.md` and sends it to the
  reviewers directly, so the README says that instead of linking a video.
- The recording registered one new shop on camera ("ABC Shop", approved during the demo). It stays
  as demo data, next to the 10 seeded shops.
- Every deliverable in the brief is in place:

  | Brief item | Delivered |
  |---|---|
  | APK | GitHub Release `v1.0.0`, `vegham-shop-v1.0.0.apk` |
  | Admin web link | https://vegam-delivery.web.app |
  | GitHub repository | https://github.com/mohammedakbark/vegam-delivery |
  | Test logins | README → Test credentials |
  | Screen recording | Sent directly by the developer |
  | Technologies and AI tools | README → Tech stack; `08-ai-usage.md` |

- Time: 10:11 to 15:34 IST on 18 Dec, about 5 h 20 min from the first plan to the published release
  and clean demo data, plus the recording. That is a day ahead of the planned 19 Dec evening deadline.
- Not run by hand (and stated as such in `07-testing.md`): checklist rows 13, 14 and 16, and the APK
  on a physical phone (row 17 passed on the emulator with the release build).
