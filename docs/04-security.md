# 04 · Security

**Principle:** the database is the security boundary (ADR-0005). Both apps ship only the public
*anon* key, and anyone can call the Supabase API directly with it. So every rule that matters is
enforced in Postgres: RLS, triggers, CHECK constraints, storage policies and a guarded RPC. Route
guards and hidden buttons in the apps are **UX only**.

## 1. Threat model (STRIDE-lite)

| Threat | Example | Mitigation |
|---|---|---|
| **Elevation of privilege** | An owner approves or activates their own shop, sets their role to `admin`, or signs up with `role: admin` metadata | No UPDATE policy for owners on `shops`. `guard_shop_write()` raises `42501` on workflow columns. `profiles` has no client write policy. `handle_new_user()` always assigns `shop_owner`. Admins exist only through the service role. |
| **Information disclosure** | An owner lists other shops or products; an anonymous user reads anything; an owner reads dashboard stats | Automatic API grants are **off** on the project; explicit least-privilege grants (migration 7) give `authenticated` only the statements the apps use and `anon` nothing. RLS limits SELECT to your own rows, or everything for an admin. `admin_dashboard_stats()` raises for non-admins and can't be executed by `anon`. |
| **Tampering** | Adding products before approval; editing another shop's products; a pending shop inserted as `approved` | Product write policies require *your own shop* **and** `approved` **and** `is_active`. The guard trigger forces `pending`/inactive on owner inserts. CHECK constraints keep the data valid. |
| **Spoofing** | Registering a shop for another user | The trigger forces `owner_id = auth.uid()`; `owner_id` is UNIQUE (one shop per account). |
| **Storage abuse** | Overwriting another user's photo; uploading a 50 MB executable | Write policies limit uploads to `{auth.uid()}/…`. Buckets allow 5 MB and jpeg/png/webp only. The client checks the same before uploading. |
| **Injection** | Search text crafted to change a PostgREST `or()` filter | `sanitizeSearchTerm()` strips the filter-syntax characters `, ( ) * % \ "` and caps input at 50 chars (unit-tested). Every query is parameterised by PostgREST. |
| **Secrets leakage** | The service-role key committed or shipped | The key exists only in the git-ignored `tool/.env`, used by the local seed script. `env.json` is git-ignored. CI uses placeholders. |
| **Session theft (mobile)** | Tokens read from app storage | Sessions are stored in the Android Keystore through `flutter_secure_storage`. |
| **Clickjacking / sniffing (web)** | The admin console framed by another site | Firebase Hosting headers: `X-Frame-Options: DENY`, CSP `frame-ancestors 'none'`, `nosniff`, HSTS, `Referrer-Policy`, `Permissions-Policy`. |
| **Weak credentials** | `123456` | Passwords need at least 8 characters with letters and digits (client validator plus the Supabase Auth password policy). |

## 2. Permission matrix (enforced by the database)

| Resource | Anonymous | Shop owner | Admin |
|---|---|---|---|
| `profiles` | ✗ | read **own** | read all |
| `profiles.role` | ✗ | ✗ (no write policy) | via service role / SQL only |
| `shops` read | ✗ | **own** only | all |
| `shops` insert | ✗ | own, forced to `pending` + inactive (one per account) | any (admin-added shops are approved + active) |
| `shops` update | ✗ | ✗ (no policy; the guard trigger also blocks workflow fields) | all fields, including approve, reject and activate |
| `shops` delete | ✗ | ✗ | ✗ (out of scope; no policy) |
| `products` read | ✗ | own shop's | all |
| `products` insert/update/delete | ✗ | own shop **only while approved and active** | all |
| Storage write | ✗ | `{own uid}/…` only | anywhere |
| `admin_dashboard_stats()` | ✗ | ✗ (`42501`) | ✓ |

> Owners can't edit their shop after submitting it. That is a deliberate least-privilege choice
> within the brief: changes go through the admin, who can edit any shop. Re-submitting a rejected
> registration is out of scope.

## 3. Layers of defence

```mermaid
flowchart LR
  U[User input] --> V["1 · Client validators<br/>instant feedback"]
  V --> G["2 · Route guards / hidden actions<br/>UX only"]
  G --> API[(Supabase API)]
  API --> R["3 · RLS policies<br/>who can see/touch which rows"]
  R --> T["4 · guard_shop_write trigger<br/>workflow integrity"]
  T --> C["5 · CHECK constraints<br/>data validity"]
  API --> S["Storage policies<br/>folder + size + MIME"]
```

## 4. Verification: `tool/security_check.dart`

```bash
dart run tool/security_check.dart   # needs tool/.env (URL + anon key), after seeding
```

The script signs in as each seeded user **with the anon key only**, the same key the apps ship
with. It then attempts each forbidden action directly against the API. An action passes only if the
database rejects it or it affects no rows. Positive controls prove the queries themselves work.

| # | Attempt | Expected |
|---|---|---|
| C1 | Owner reads own shop | allowed |
| C2 | Admin reads all shops | allowed |
| C3 | Admin calls stats RPC | allowed |
| C4 | Active-shop owner adds and deletes a product | allowed |
| 1 | Anonymous user reads shops | denied |
| 2 | Anonymous user reads products | denied |
| 3 | Anonymous user calls stats RPC | denied |
| 4 | Owner reads another owner's shop | denied |
| 5 | Owner reads another shop's products | denied |
| 6 | Owner updates another shop's product | denied |
| 7 | Owner reads other users' profiles | denied |
| 8 | Owner approves own shop | denied |
| 9 | Deactivated owner re-activates own shop | denied |
| 10 | Owner sets own role to admin | denied |
| 11 | Owner deletes own shop | denied |
| 12 | Owner calls stats RPC | denied |
| 13 | Pending owner adds a product | denied |
| 14 | Deactivated owner adds a product | denied |
| 15 | Owner adds a product to another shop | denied |
| 16 | Owner uploads into another user's storage folder | denied |
| 17 | Offer price above selling price | denied (CHECK) |

**Results from the live project (2026-12-18): 21/21 passed.** Full output is in `07-testing.md`.

## 5. Known trade-offs and what production would add

- **Public image buckets** (ADR-0007). Production would use signed URLs if any images were private.
- **The web session lives in `localStorage`**, the Supabase default. That is acceptable with the
  CSP and frame protection. A stricter setup would use an auth proxy with httpOnly cookies.
- **Release APK signing** uses the debug key (production signing is out of scope).
- **Not built (out of scope):** rate limiting beyond Supabase defaults, audit history of status
  changes, MFA for admins, email verification (turned off for the demo; documented in setup).
