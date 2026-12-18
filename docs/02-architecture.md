# 02 · Architecture

## 1. System overview

```mermaid
flowchart LR
  subgraph Clients["One Flutter codebase"]
    A["Admin Panel<br/>lib/main_admin.dart<br/>(Flutter Web)"]
    S["Shop Owner App<br/>lib/main_shop.dart<br/>(Android)"]
  end
  subgraph Supabase
    AUTH["Auth<br/>email + password"]
    PG[("Postgres<br/>RLS · triggers · CHECKs · RPC")]
    ST["Storage<br/>shop-photos · product-images"]
    RT["Realtime<br/>postgres_changes"]
  end
  A -- "HTTPS (anon key + user JWT)" --> AUTH & PG & ST
  S -- "HTTPS (anon key + user JWT)" --> AUTH & PG & ST
  RT -- "WebSocket: change events" --> A & S
  PG --> RT
```

- **There is no custom server.** The apps only have the public *anon* key plus the user's JWT.
  Postgres enforces every rule: RLS, triggers, CHECK constraints and an admin-only RPC. So
  forging a request against the API gains nothing (ADR-0002, ADR-0005).
- **Two apps, one codebase** (ADR-0001). Both entry points call the shared `bootstrap()`. They share
  the domain, data, design system and core code. Only presentation and routing differ by role.

## 2. Layers (feature-first, ADR-0003)

```mermaid
flowchart TB
  subgraph presentation["presentation/ (admin · owner · shared)"]
    W[Widgets / Pages] --> C["Controllers<br/>Notifier · AsyncNotifier"]
    W --> P["StreamProvider<br/>(live reads)"]
  end
  subgraph domain["domain/ (pure Dart)"]
    E[Entities<br/>Shop · Product · AppUser · DashboardStats]
    I[Repository interfaces]
  end
  subgraph data["data/"]
    R[Supabase*Repository] --> M["error_mapper<br/>→ AppFailure"]
  end
  C --> I
  P --> I
  R -. implements .-> I
  R --> SB[(Supabase client)]
```

| Layer | May import | Must not import |
|---|---|---|
| `domain/` | Dart, `package:meta` | Flutter, Supabase, Riverpod |
| `data/` | domain, Supabase, core | presentation |
| `presentation/` | domain, providers, design system | `Supabase.instance` (uses repository providers) |

**There is deliberately no use-case layer.** The business rules live in the database, and the
client-side logic is thin orchestration (for example "upload the photo, then insert the shop"). A
use-case class per call would be ceremony with no behaviour. Controllers call repository interfaces
directly, so tests replace repositories through Riverpod overrides.

## 3. Folder map

```
lib/
  main_admin.dart · main_shop.dart · bootstrap.dart
  app/            admin_app · shop_app · splash/gate pages · router/{admin_router, shop_router, routes, shells}
  core/
    config/       env (dart-define, fail fast) · app_flavor
    constants/    shop/product categories, units, delivery zones (value ↔ label ↔ DB CHECK)
    design_system/ tokens · theme · components (see 05-design-system.md)
    errors/       AppFailure (sealed) · error_mapper (Postgrest/Auth/Storage → AppFailure)
    network/      supabase_providers · realtime_watch
    storage/      secure_session_storage (flutter_secure_storage on mobile)
    utils/        validators (mirror DB CHECKs) · formatters (₹, +91, dates) · input formatters · logger
  features/
    auth/        domain(AppUser, AuthRepository) · data · presentation/{admin,owner,shared}
    shops/       domain(Shop, ShopDraft, ShopFilter, ShopStatus, ShopRepository) · data · presentation/{admin,owner,shared}
    products/    domain(Product, ProductDraft, ProductRepository) · data · presentation/{owner,shared}
    dashboard/   domain(DashboardStats) · data · presentation/admin
    media/       domain(PickedImage, ImageRepository) · data (pick → validate → upload to {uid}/)
    location/    domain(GeoPoint, LocationRepository) · data (geolocator + permission states)
supabase/migrations/   schema · auth/profile trigger · RLS · guard trigger · storage · realtime + stats RPC
tool/                  seed.dart · security_check.dart (local only, use tool/.env)
```

## 4. State management (Riverpod 3, no codegen: ADR-0004)

| Need | Provider type | Examples |
|---|---|---|
| Dependencies | `Provider` | `supabaseClientProvider`, `shopRepositoryProvider` |
| Live reads | `StreamProvider` (`.family`, `.autoDispose`) | `currentUserProvider`, `myShopProvider`, `dashboardStatsProvider`, shop list page |
| Mutations | `AsyncNotifier` returning `bool` | `AuthController`, registration, product and admin actions |
| Form / UI state | `Notifier` | shop list filters |

- **Reads** render through `AsyncValueView`: a skeleton, then data, or an error with retry. While
  a refetch is running the previous data stays on screen.
- **Mutations** set `AsyncLoading`/`AsyncError`. `listenForMutationErrors` turns errors into toasts.
  Buttons are disabled while loading, so a double tap can't submit twice.
- **Retry policy:** `ProviderScope(retry:)` retries only `NetworkFailure`, with backoff of 1s, 2s and 4s
  for at most 3 attempts. Permission and validation errors are never retried.

## 5. Live updates (ADR-0006)

```mermaid
sequenceDiagram
  participant UI as Widget
  participant SP as StreamProvider
  participant RW as realtimeWatch()
  participant DB as Postgres (+RLS)
  participant RT as Realtime
  UI->>SP: watch
  SP->>RW: listen
  RW->>DB: fetch() (RLS-filtered query)
  DB-->>RW: rows
  RW-->>UI: data
  RW->>RT: subscribe postgres_changes(shops, products)
  Note over RT: owner registers / admin approves …
  RT-->>RW: change event (used only as a signal)
  RW->>RW: debounce 300 ms
  RW->>DB: fetch() again
  DB-->>UI: fresh rows
```

Realtime events are treated **only as a signal** to refetch. Every event triggers the same
RLS-filtered query. A client never builds state from event payloads it might not be allowed to
read, and filtered/paged queries (counts, pagination, the stats RPC) stay correct without
client-side patching. Bursts of events are collapsed by the debounce. After a reconnect the data is
refetched, so nothing is missed.

## 6. Routing and guards

Each app has its own `GoRouter`. A Riverpod listener on the auth state (and, in the shop app, on
`myShopProvider`) calls `refreshListenable`, which re-runs `redirect`.

**Admin router.** It only accepts admins.
- While auth loads it shows the splash and keeps the deep link (`?from=`), so refreshing the
  browser keeps the user on the page they were on.
- A signed-in user who isn't an admin is signed out.

**Shop router: the owner's journey as a state machine.**

```mermaid
stateDiagram-v2
  [*] --> Splash
  Splash --> Login: signed out
  Login --> SignUp
  SignUp --> Register: new account
  Login --> Register: no shop yet
  Login --> Status: pending / rejected / deactivated
  Login --> Home: approved + active
  Register --> Status: submitted (pending)
  Status --> Home: admin approves (live)
  Home --> Status: admin deactivates (live)
  state Home {
    [*] --> Dashboard
    Dashboard --> Products
    Products --> Profile
  }
```

Route guards are **UX only**. If a user bypassed them, the database would still deny the actions
(see `04-security.md`).

## 7. Errors

All repository calls go through `guard()`, which maps every failure to a sealed `AppFailure`:

| Source | Becomes |
|---|---|
| Postgrest `42501` (RLS or guard trigger) | `PermissionFailure` (the trigger's message is passed through) |
| `23505` on `shops_owner_id_key` | `ValidationFailure("You have already registered a shop.")` |
| `23514` / `23502` / `22P02` (CHECK, NOT NULL, bad input) | `ValidationFailure` |
| `PGRST116` | `NotFoundFailure` |
| Auth `invalid_credentials`, `user_already_exists`, `weak_password`, … | `AuthFailure` with a friendly message |
| Storage 413 / 415 / 403 | `StorageFailure` (too large / wrong type / not allowed) |
| Socket or timeout errors | `NetworkFailure` (the only failure that is retried) |

The UI never shows raw exceptions. `AsyncValueView.messageFor` and the toasts only ever show the
`AppFailure` message. Unexpected errors are logged through `AppLogger`, and the user sees a generic
message.

## 8. Platform notes

- **Image handling uses bytes** (`Uint8List`, `PickedImage`), never `dart:io File`, because the admin
  app runs on the web. Images are resized when picked (1280 px wide, 80% quality), and their MIME type
  and size (5 MB or less) are checked before upload. The storage bucket enforces the same limits.
- **Sessions on mobile** are stored in the Android Keystore (`flutter_secure_storage`). On web,
  Supabase's default `localStorage` is used, which is acceptable for an admin console on HTTPS with a
  `frame-ancestors 'none'` CSP.
- **Configuration** comes in through `--dart-define-from-file=env.json`. `Env.ensureConfigured()`
  stops start-up with a clear message if it is missing.
