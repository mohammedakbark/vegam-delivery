# 07 · Testing

## Strategy

| Layer | What is tested | How |
|---|---|---|
| **Database** (the security boundary) | RLS, the guard trigger, storage policies, the RPC guard, CHECK constraints | `tool/security_check.dart` against the live project, signed in as real users with the anon key |
| **Core logic** | Validators (which mirror the DB CHECKs), formatters, error mapping, models, search sanitising | Pure unit tests, written first |
| **Controllers** | Ordering and cleanup (upload → save → delete the orphan on failure), double-submit guards, error states | `ProviderContainer` with fake repositories (Riverpod overrides) |
| **Widgets / pages** | Validation messages, wizard steps, dashboard values, list rendering and filter wiring, dialogs, action availability by state | `testWidgets` with a themed `MaterialApp`/test router and overridden providers |
| **End to end** | The full owner ↔ admin flow with live updates | Manual checklist below (emulator + Chrome) |
| **Static** | Lints (`very_good_analysis`), formatting | `flutter analyze` (0 issues), `dart format --set-exit-if-changed` in CI |

The UI depends only on repository *interfaces*, so every controller and page test runs without
Supabase, quickly and without flakiness.

## Commands
```bash
flutter test                          # all unit + widget tests
flutter test test/features/admin      # one area
flutter analyze                       # must be "No issues found!"
dart run tool/security_check.dart     # live RLS proof (needs tool/.env + seeded data)
```

## Inventory: 108 automated tests (all passing)

| File | Tests | Covers |
|---|---|---|
| `core/utils/validators_test.dart` | 13 | Every validator at its DB-mirrored boundaries (mobile regex, lengths, zone, prices, offer ≤ selling, coordinates, passwords) |
| `core/utils/formatters_test.dart` | 3 | ₹ with Indian grouping, price per unit and quantity, +91 mobile round trip |
| `core/errors/error_mapper_test.dart` | 11 | Postgrest/Auth/Storage/network → `AppFailure` (42501, 23505 on owner key, 23514, PGRST116, 413/415…) |
| `core/models/paged_result_test.dart` | 2 | Page maths; an empty result has one page |
| `core/design_system/components_test.dart` | 11 | Button states and semantics, badge semantics, text-field validation and password toggle, step bar, segmented control, chart, `AsyncValueView` |
| `features/shops/shop_test.dart` | 10 | Shop JSON round trip, status helpers (live/pending/rejected/deactivated), `ShopFilter.copyWith` page reset, `sanitizeSearchTerm` |
| `features/products/product_test.dart` | 6 | JSON, offer and effective price, discount %, stock |
| `features/dashboard/dashboard_stats_test.dart` | 2 | RPC JSON → stats including the zone map; a missing map means zero |
| `features/owner/shop_registration_controller_test.dart` | 3 | Upload happens before register; failed register deletes the photo; failed upload never registers |
| `features/owner/product_form_controller_test.dart` | 7 | Create, failed create cleanup, replace, remove, keep image, delete order, refused availability change |
| `features/owner/owner_forms_test.dart` | 8 | Wizard prefill, step-1 required and invalid-mobile errors, next/back keeps values; offer-price validation; empty product form errors; Back on an untouched form closes, on an edited form asks "Discard changes?" (Cancel keeps the input) |
| `features/admin/dashboard_page_test.dart` | 5 | Five live stats, one-click approve from the pending list, "All caught up", pending drill-down, phone layout without overflow |
| `features/admin/shops_list_page_test.dart` | 8 | Table on desktop; compact cards and a status dropdown on a phone, status segment → `ShopFilter`, `?status=` deep link, debounced search, no-match clears the filters, row tap opens the shop, row-menu reject with a reason |
| `features/admin/shop_detail_page_test.dart` | 5 | Details, products and live-shop actions; one-click approve when pending; confirm before deactivate; not found; phone layout |
| `features/admin/shop_form_page_test.dart` | 2 | Add: outcome note and required fields; edit: prefill and save |
| `features/admin/reject_reason_dialog_test.dart` | 4 | Trimmed reason returned; blank still rejects; Cancel or ✕ → null |
| `features/admin/shop_admin_controllers_test.dart` | 8 | Reject passes the reason, a refused action keeps the failure, deactivate; the editor uploads first, cleans up on failure, and replaces, removes or keeps the photo |

## Security check: live results
**Run on 2026-12-18 against the hosted project (Mumbai, `ap-south-1`): 21/21 passed.**

```
[PASS] control  Owner can read their own shop  ·  allowed
[PASS] control  Admin can read all shops  ·  allowed
[PASS] control  Admin can call admin_dashboard_stats()  ·  allowed
[PASS] control  Owner of an active shop can add (and delete) a product  ·  allowed
[PASS] denied   Anonymous user cannot read shops  ·  rejected (42501)
[PASS] denied   Anonymous user cannot read products  ·  rejected (42501)
[PASS] denied   Anonymous user cannot call admin_dashboard_stats()  ·  rejected (42501)
[PASS] denied   Owner cannot read another owner's shop  ·  no rows affected
[PASS] denied   Owner cannot read another shop's products  ·  no rows affected
[PASS] denied   Owner cannot update another shop's product  ·  no rows affected
[PASS] denied   Owner cannot read other users’ profiles  ·  no rows affected
[PASS] denied   Owner cannot approve their own shop  ·  no rows affected
[PASS] denied   Owner cannot re-activate a deactivated shop  ·  no rows affected
[PASS] denied   Owner cannot change their role to admin  ·  rejected (42501)
[PASS] denied   Owner cannot delete their shop  ·  rejected (42501)
[PASS] denied   Owner cannot call admin_dashboard_stats()  ·  rejected (42501)
[PASS] denied   Owner cannot add products while the shop is pending  ·  rejected (42501)
[PASS] denied   Owner cannot add products while the shop is deactivated  ·  rejected (42501)
[PASS] denied   Owner cannot add products to another shop  ·  rejected (42501)
[PASS] denied   Owner cannot upload into another user's storage folder  ·  rejected (storage 403)
[PASS] denied   Database rejects an offer price above the selling price  ·  rejected (23514)

21/21 checks passed.
```

**How to read the results:**
- `no rows affected`: RLS hid the target rows, so the statement matched nothing.
- `42501`: refused outright. Either there is no table grant (migration 7; for example, owners have no
  UPDATE on `profiles` and no DELETE on `shops`), or the RLS `WITH CHECK` failed, or the RPC guard raised.
- Role changes and shop deletion are blocked at **two** layers: table grants *and* RLS.

## Manual end-to-end checklist

Run with the admin panel in Chrome and the shop app on an Android emulator or device at the same time.

| # | Step | Expected | Result |
|---|---|---|---|
| 1 | Sign up a new owner on Android | Lands on the registration wizard | ✅ by the user (shop "ABC") |
| 2 | Wizard: Continue on an empty step | Field errors; can't continue | ☐ device · ✅ widget test |
| 3 | Complete the wizard with a camera photo and GPS | Submitted, then the "Awaiting approval" screen | ✅ by the user (photo + GPS stored) |
| 4 | Admin dashboard (already open) | Pending and Total go up **without refresh** | ✅ 3 → 5 pending, 12 → 14 total, zone chart updated ¹ |
| 5 | Admin filters by zone and category | List narrows; pagination counts are right | ✅ Fruits & Veg → 3; + Zone 1 + Rejected → 1, "Showing 1–1 of 1" |
| 6 | Admin opens the shop, then Open in Maps | All details shown; map opens at the GPS point | ✅ details; Maps link shown (not opened) |
| 7 | Admin approves | Phone switches to Home **by itself** | ✅ admin side ¹; phone switch proven by step 11 (same live status stream) |
| 8 | Owner adds a product with offer > selling | Validation error; after fixing, it saves | ✅ "Offer price cannot exceed selling price", then saved with gallery image |
| 9 | Owner toggles availability, edits, deletes | List updates; admin product list and total update live | ✅ admin showed "1 in stock · 1 unavailable", then Products (1) |
| 10 | Admin deactivates the shop | Phone shows "Shop deactivated" | ✅ within ~2 s, no refresh |
| 11 | Admin re-activates | Phone returns to Home | ✅ within ~2 s, counts intact |
| 12 | Admin rejects another pending shop with a reason | That owner sees the reason | ✅ reason stored and shown on the admin detail ¹; owner screen not run |
| 13 | Owner account signs in to the admin panel | Refused: "does not have admin access" | ☐ |
| 14 | Admin account signs in to the shop app | Refused: "use the admin panel" | ☐ |
| 15 | Browser at 400 / 800 / 1440 px | Cards, then a drawer, then table + sidebar; nothing overflows | ✅ 390 / 820 / 1440 after the fixes below |
| 16 | Airplane mode on the phone, then pull data | Friendly network error with retry | ☐ |
| 17 | Release APK on a real device | Reaches Supabase (INTERNET permission) | ✅ release build on the emulator ² · real device ☐ |
| 18 | Hosted admin URL in incognito | Loads, login works, security headers present | ✅ https://vegam-delivery.web.app loads with no console errors; all 6 headers present (HSTS, X-Frame-Options, nosniff, Referrer-Policy, Permissions-Policy, CSP) · admin login ✅ by the developer in incognito |

² Release APK on the emulator (R8-shrunk build): a new owner signed up and finished the
wizard (camera photo uploaded, GPS 9.9816, 76.2999 stored); the admin approved it and the phone opened
Home. On that shop: product added with a **camera** photo (offer → 13% off), availability toggled,
edited (→ 20% off), deleted (spinner, then gone), discard guard on Back, Profile → Maps opened Google
Maps. Every plugin works in the release build.

¹ Run against two temporary pending shops inserted with the service-role key and deleted
afterwards, so the seeded demo shops stay pending for the recording.

### Run of 18 Dec: what the walkthrough found and fixed

The run was done on the Android emulator (1080 × 2424) and in Chrome through a fixed-size
iframe at 390, 820 and 1440 px. Everything functional passed. The fixes were about layout and
feedback:

| Where | Found | Fix |
|---|---|---|
| Product form | Back threw away a filled form silently | `PopScope` guard: "Discard changes?" on system and header Back once edited |
| Product form | ₹ sat left of the other fields' hint text; Camera/Gallery ragged; image box 4:3 too tall | Leading-label prefix, equal-width buttons, 16:9 box |
| Product list | Delete showed nothing for ~2 s | Spinner in place of the menu until the live list drops the card |
| Owner Home | Three stat cards stacked, pushing products below the fold | One row of three compact tiles |
| Profile | Each value reserved three lines (`SelectableText` maxLines) | `minLines: 1` |
| Admin dashboard | 5 stats left a hole on tablets; one card per row on phones | Stretching rows: 5 / 3 + 2 / 2 + 2 + 1 compact |
| Admin dashboard | Pending names cut to "Mal…" on phones | No redundant "Pending" badge in that list; compact tiles |
| Shops list (phone) | "Rejected" segment off-screen and not mouse-scrollable; names cut | Status dropdown; compact cards (two-line name, badge below) |
| Shops list | "All 12" next to a filtered list of 3; "1 shop match" | Counts hidden while filtered; "1 shop matches your filters" |
| Dropdowns | Option without an icon out of line with the rest | One reserved icon column in the menu |
| Shop detail | "Rejected on …, 12:56" wrapped "PM" alone | Caption gets the full remaining width |
| Images | Transparent logos floated on the page; double border in the picker | White backing; `framed: false` where the parent has a border |

Known, harmless: on recent Android versions the camera logs *"Implicit URI read grant for ImageCapture …
discontinued from Android 18"*. It is a platform warning from `image_picker`, not an error, and
the photo is returned normally.

