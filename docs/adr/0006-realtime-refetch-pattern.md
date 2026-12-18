# ADR-0006: Realtime as change-notification + debounced refetch

- **Status:** Accepted · 2026-12-18

## Context
"Automatic dashboard updates" are required. The counts are aggregates, and the shop list is a
filtered, paginated query. Supabase Realtime sends row-level change events.

## Decision
One core helper, `realtimeWatch(tables, fetch)`:
1. Subscribes to `postgres_changes` on the given tables (RLS still applies to what is sent).
2. Treats each event only as a **"something changed" signal**.
3. Debounces the events (300 ms) and **re-runs the original query** (an RPC, or a filtered select).
4. Exposes the results as a `Stream<T>` consumed by a Riverpod `StreamProvider`, and closes the
   channel on dispose.

## Consequences
- ✅ The data on screen always comes from the server (correct counts, filters, pagination).
- ✅ One reusable pattern for the dashboard, shop list, shop detail, owner status and owner products.
- ✅ A burst of changes (e.g. seeding) causes one refetch, not N.
- ⚠️ There is one extra query per change. That is negligible at this scale; a larger system would
  maintain counters in SQL or use a materialised view.

## Alternatives considered
- **Applying row events to local state:** fragile with filters and pagination, and wrong counts are easy to get.
- **Polling:** simpler, but not truly live and it wastes requests.
