# ADR-0002: Supabase as the backend

- **Status:** Accepted · 2026-12-18

## Context
The brief needs: authentication for two roles, a real database, image uploads, automatic
(live) dashboard updates and secure data access. The deadline is tight (≈1.5 working days of build).

## Decision
Use **Supabase**:
- **Postgres** for relational data (shop 1→N products) with CHECK constraints for validation.
- **Row-Level Security (RLS)** + triggers for authorisation (ADR-0005).
- **Supabase Auth** (email + password) for both roles.
- **Storage** for shop photos and product images.
- **Realtime** (Postgres changes) for live dashboard updates.

Schema changes are versioned SQL migrations in `supabase/migrations/`.

## Consequences
- ✅ Security rules live in SQL next to the data, so they are reviewable and testable.
- ✅ Counts and filters (category, zone, status) are plain SQL with indexes.
- ✅ The free tier includes Storage without a credit card.
- ⚠️ Free projects pause after 7 days of inactivity. The project must be kept active during evaluation.
- ⚠️ Business rules that need privileged access would need Edge Functions (none needed here).

## Alternatives considered
- **Firebase (Firestore + Auth + Storage):** very common with Flutter, but new projects need the
  paid Blaze plan for Cloud Storage, and aggregate counts and relational filters are awkward in NoSQL.
- **Custom Node/NestJS API + Postgres:** shows more backend code but is about twice the work, needs
  hosting, and re-implements auth and storage.
