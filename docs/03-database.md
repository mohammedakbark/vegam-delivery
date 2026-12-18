# 03 · Database (Supabase Postgres)

The schema is versioned in `supabase/migrations/` and applied with `npx supabase db push`.
Each migration covers one concern. **An applied migration is never edited.** Changes go in a new
file (rule in `CLAUDE.md`).

| # | Migration | Contents |
|---|---|---|
| 1 | `20261218100000_init_schema.sql` | Enums, `profiles`, `shops`, `products`, CHECK constraints, indexes, `updated_at` triggers |
| 2 | `20261218100100_auth_profiles.sql` | `handle_new_user()` trigger (role is always `shop_owner`); `is_admin()` |
| 3 | `20261218100200_rls_policies.sql` | RLS on every table; per-role policies; nothing for `anon` |
| 4 | `20261218100300_shop_guards.sql` | `guard_shop_write()`: approval workflow integrity |
| 5 | `20261218100400_storage.sql` | Buckets (5 MB, jpeg/png/webp) and per-user folder policies |
| 6 | `20261218100500_realtime_and_stats.sql` | Realtime publication; `admin_dashboard_stats()` RPC |
| 7 | `20261218100600_explicit_api_grants.sql` | Least-privilege table grants (the project was created with automatic API grants **off**): `authenticated` gets only the statements the apps use; `service_role` for the seed; `anon` nothing |

## ER diagram

```mermaid
erDiagram
  AUTH_USERS ||--|| PROFILES : "trigger creates"
  PROFILES ||--o| SHOPS : "owns (0..1)"
  PROFILES ||--o{ SHOPS : "reviewed_by"
  SHOPS ||--o{ PRODUCTS : "has (cascade)"

  PROFILES {
    uuid id PK "= auth.users.id"
    user_role role "admin | shop_owner (server-assigned)"
    text email
  }
  SHOPS {
    uuid id PK
    uuid owner_id UK "nullable: admin-created shops"
    text owner_name "2-80"
    text shop_name "2-100"
    text mobile "+91[6-9]XXXXXXXXX"
    text email
    text category "8 values"
    text address "10-300"
    smallint zone "1-6"
    text photo_url
    float latitude "-90..90, required"
    float longitude "-180..180, required"
    shop_status status "pending | approved | rejected"
    bool is_active "only when approved"
    text rejection_reason
    timestamptz reviewed_at
    uuid reviewed_by FK
  }
  PRODUCTS {
    uuid id PK
    uuid shop_id FK
    text name "2-100"
    text image_url
    text category "12 values"
    numeric selling_price "0 < x <= 1,000,000"
    numeric offer_price "null or 0 < x <= selling"
    text unit "kg gram litre ml piece dozen packet"
    numeric quantity ">= 0"
    text description "<= 1000"
    bool is_available
  }
```

## Shop lifecycle

```mermaid
stateDiagram-v2
  [*] --> pending: owner registers (trigger forces pending, inactive)
  [*] --> approved: admin adds shop (active)
  pending --> approved: admin approves (activates)
  pending --> rejected: admin rejects (+ optional reason)
  rejected --> approved: admin approves later
  approved --> approved: admin activates / deactivates (is_active)
```

**What the dashboard counts:**

| Figure | Definition |
|---|---|
| Total registered shops | `count(*)` |
| Active shops | `status = 'approved' AND is_active` |
| Pending approvals | `status = 'pending'` |
| Rejected shops | `status = 'rejected'` |
| Total products | `count(*)` from products |

`shops_active_requires_approval` (CHECK) means a shop can't be active unless it is approved.

## Constraints mirror the client validators

The rules in `lib/core/utils/validators.dart` match the CHECK constraints exactly: same lengths,
same mobile regex, same zone range, and offer price ≤ selling price. The client gives instant
feedback, and the database is the final authority. Rule 8 in `CLAUDE.md`: always change both together.

## Functions and triggers

| Object | Type | Purpose |
|---|---|---|
| `set_updated_at()` | BEFORE UPDATE trigger | Keeps `updated_at` current |
| `handle_new_user()` | AFTER INSERT on `auth.users`, SECURITY DEFINER | Creates the profile with role **always `shop_owner`**. Sign-up metadata is never trusted. Admins are promoted only with the service role (seed script or SQL). |
| `is_admin()` | SECURITY DEFINER, `search_path = ''`, STABLE | Checked by the policies. EXECUTE is revoked from `public`/`anon`. |
| `guard_shop_write()` | BEFORE INSERT/UPDATE on `shops`, security invoker | See below |
| `admin_dashboard_stats()` | RPC, SECURITY DEFINER | The 5 counts plus shops per zone in one round trip. Raises `42501` unless `is_admin()`. |

**`guard_shop_write()`** protects the approval workflow, which RLS `WITH CHECK` can't express on
its own because it can't compare the old row with the new one:
- **Insert by a non-privileged user:** forces `status = 'pending'`, `is_active = false` and
  `owner_id = auth.uid()`, and clears the review fields. A crafted request can't register an
  already-approved shop or a shop for someone else.
- **Update by a non-privileged user** that touches `status`, `is_active`, `owner_id`,
  `rejection_reason` or `reviewed_*`: raises `42501` "Only an admin can change the approval status of
  a shop". (Owners also have no UPDATE policy; this guard is defence in depth.)
- **Any status change:** stamps `reviewed_at`/`reviewed_by`, forces `is_active = false` unless the
  shop is approved, and clears `rejection_reason` unless the shop is rejected.
- **Privileged callers:** `is_admin()`, the `service_role` (seed), and `postgres` (migrations).

## Indexes

- `shops(status)` for dashboard counts and the status filter.
- `shops(category, zone)` for the admin list filters.
- `shops(created_at desc)` for the default sort.
- `products(shop_id)` for product lists and RLS sub-queries.
- `shops(owner_id)` is unique and indexed. It enforces one shop per account and speeds up the
  owner's own-shop lookups.

## Realtime

`shops` and `products` are in the `supabase_realtime` publication. Realtime applies the subscriber's
RLS, so an owner receives events only for rows they can read. Clients use events only as a refetch
signal (ADR-0006).

## Storage

| Bucket | Public read | Limit | Types | Write policy |
|---|---|---|---|---|
| `shop-photos` | yes | 5 MB | jpeg, png, webp | path starts with `{auth.uid()}/`, or admin |
| `product-images` | yes | 5 MB | jpeg, png, webp | path starts with `{auth.uid()}/`, or admin |

Public read is a deliberate trade-off (ADR-0007). Shop and product photos are meant to be seen by
customers, and object names are random UUIDs.

## Seed data (`tool/seed.dart`, sample data only)

The script can be run any number of times: each run removes everything on the `@vegham.test`
domain, then recreates it. It creates:
- **5 accounts:** 1 admin, plus owners whose shops are active, pending, rejected and deactivated.
- **10 shops** in Kochi. They cover every zone (1–6) and the main categories, and include shops
  the admin added with no owner login.
- **About 23 products** with realistic units and prices, some on offer and some out of stock.
