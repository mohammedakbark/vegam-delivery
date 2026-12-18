# 06 · Setup and Deployment

## Prerequisites
| Tool | Version used |
|---|---|
| Flutter / Dart | 3.38.8 / 3.10.7 (stable) |
| Android SDK | 36 (licences accepted: `flutter doctor --android-licenses`) |
| Node.js | 22 (for `npx supabase` and the Firebase CLI) |
| Supabase CLI | 3.7 via `npx supabase` |
| Firebase CLI | 14 (web hosting) |

## 1. Supabase project
1. Create a project at supabase.com and note the **Project URL** and the **anon / publishable key**
   (Settings → API).
2. **Auth → Providers → Email:**
   - Email + password is on.
   - **"Confirm email" is turned off** for the demo, so owners can sign up and continue straight away.
   - Minimum password length is **8**, with the requirement **letters and digits**. This mirrors
     `Validators.newPassword` and `supabase/config.jsonc`.
3. Apply the schema:
   ```bash
   npx supabase login
   npx supabase link --project-ref <project-ref>     # prompts for the database password
   npx supabase db push                              # applies supabase/migrations/*
   ```
4. Seed the demo data (sample data only):
   ```bash
   cp tool/.env.example tool/.env    # fill SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY
   dart run tool/seed.dart
   dart run tool/security_check.dart # proves RLS denies the forbidden actions
   ```
   > **The service-role key bypasses RLS.** It goes **only** in `tool/.env`, which is git-ignored
   > and used by the local seed script. Never put it in `env.json`, in `lib/`, in CI, or in chat.

## 2. App configuration
```bash
cp env.example.json env.json   # git-ignored
```
```json
{ "SUPABASE_URL": "https://<ref>.supabase.co", "SUPABASE_ANON_KEY": "<anon/publishable key>" }
```
Both apps read these values at compile time with `--dart-define-from-file=env.json`. If they are
missing, the app stops at start-up with a clear message (`Env.ensureConfigured`).

## 3. Run
```bash
flutter pub get
flutter run -d chrome -t lib/main_admin.dart --dart-define-from-file=env.json   # Admin panel (web)
flutter run -t lib/main_shop.dart --dart-define-from-file=env.json              # Shop app (Android)
```

## 4. Quality gates (also run in CI)
```bash
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze        # very_good_analysis, must be 0 issues
flutter test
```

## 5. Build and deploy

### Admin panel → Firebase Hosting
```bash
flutter build web -t lib/main_admin.dart --release --dart-define-from-file=env.json
firebase login
firebase use --add                 # choose/create the Firebase project (this repo: vegam-delivery, in .firebaserc)
firebase deploy --only hosting     # serves build/web with the security headers from firebase.json
```
Live at **https://vegam-delivery.web.app** (first deployed 18 Dec 2026). Login on the hosted site
fails in a non-interactive shell; run `firebase login --reauth` in a normal terminal.

`firebase.json` sets these headers:
- SPA rewrite to `index.html`
- HSTS
- `X-Frame-Options: DENY`
- CSP `frame-ancestors 'none'`
- `nosniff`
- `Referrer-Policy`
- `Permissions-Policy` (geolocation is allowed for "Use my location" in the shop form)
- `no-cache` for `index.html` and the bootstrap files, so new deployments are picked up straight away

### Shop app → APK
```bash
flutter build apk -t lib/main_shop.dart --release --dart-define-from-file=env.json
# → build/app/outputs/flutter-apk/app-release.apk
```
- The release build is signed with the debug key so it installs on any device. Production signing
  is out of scope.
- Attach the APK to a GitHub Release so testers can download it.

### Continuous integration
`.github/workflows/ci.yml` runs on every push and pull request to `main`:
1. Format, then analyze, then test.
2. If those pass, build the admin web app and the release APK.

The builds use placeholder configuration, so CI needs no secrets.

## 6. Troubleshooting
| Symptom | Fix |
|---|---|
| "Missing SUPABASE_URL" at start-up | Run with `--dart-define-from-file=env.json` |
| Owner sign-up says "check your email" / fails | Turn off "Confirm email" in Supabase Auth |
| Location stuck or denied on the emulator | Set a location in the emulator's Extended Controls → Location; allow the permission |
| Images don't upload | Use jpeg/png/webp up to 5 MB (bucket limits) |
| `db push` asks for a password | That is the database password set when the project was created |
