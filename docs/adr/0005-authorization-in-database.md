# ADR-0005: Authorisation is enforced in the database

- **Status:** Accepted · 2026-12-18

## Context
Both apps talk to Supabase directly with the public anon key. Anyone can read the key from the
APK or the web bundle, so **client-side checks cannot be trusted**.

## Decision
All authorisation is enforced in Postgres:
1. **RLS on every table.** Policies use `auth.uid()` and an `is_admin()` helper
   (`SECURITY DEFINER`, `search_path = ''`).
2. **Roles come from the server.** A trigger creates every new `profiles` row as `shop_owner`.
   It never reads a role from signup metadata. Admins are promoted only with SQL or the seed script.
3. **Guard trigger on `shops`.** A non-admin INSERT is forced to `status='pending'`,
   `is_active=false`, `owner_id=auth.uid()`. A non-admin UPDATE that changes `status`,
   `is_active`, `owner_id`, `rejection_reason` or `reviewed_*` raises an exception.
   (RLS `WITH CHECK` can't compare old and new values, so a trigger is used.)
4. **Products are writable only while the owner's shop is approved and active.**
5. **Storage policies** allow uploads only under the caller's own `{uid}/` folder.
6. **The admin stats RPC** raises an exception for non-admins.

The UI role gates (e.g. the admin app signing out a shop owner) are **UX only**.

## Consequences
- ✅ A modified client, or raw REST calls with the anon key, still can't escalate privileges.
- ✅ The rules are reviewable SQL and are proven by `tool/security_check.dart`.
- ⚠️ Business rules live in two places (DB for enforcement, UI for UX). Validation is mirrored on
  purpose: DB CHECK constraints are the source of truth and the Dart validators give instant feedback.
