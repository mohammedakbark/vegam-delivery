-- =============================================================================
-- 0004 · Shop guard trigger
-- RLS decides WHICH ROWS a user may touch; it cannot compare OLD vs NEW values.
-- This BEFORE trigger enforces the approval workflow at column level:
--   * non-admin INSERT  → forced to pending / inactive / owned by the caller
--   * non-admin UPDATE  → may not touch workflow columns (defence in depth; the
--                         current RLS gives owners no UPDATE at all)
--   * status changes    → stamped with reviewed_at / reviewed_by
--   * invariants        → only approved shops can be active; reason only when rejected
-- =============================================================================

create or replace function public.guard_shop_write()
returns trigger
language plpgsql
-- SECURITY INVOKER on purpose: current_user must be the real caller role.
set search_path = ''
as $$
declare
  -- postgres = SQL editor / migrations, service_role = seed script (server-side only)
  v_privileged boolean := current_user in ('postgres', 'service_role') or public.is_admin();
begin
  if tg_op = 'INSERT' and not v_privileged then
    new.owner_id         := auth.uid();
    new.status           := 'pending';
    new.is_active        := false;
    new.rejection_reason := null;
    new.reviewed_at      := null;
    new.reviewed_by      := null;
  end if;

  if tg_op = 'UPDATE' and not v_privileged then
    if new.owner_id         is distinct from old.owner_id
       or new.status           is distinct from old.status
       or new.is_active        is distinct from old.is_active
       or new.rejection_reason is distinct from old.rejection_reason
       or new.reviewed_at      is distinct from old.reviewed_at
       or new.reviewed_by      is distinct from old.reviewed_by then
      raise exception 'Only an admin can change the approval status of a shop'
        using errcode = '42501';
    end if;
  end if;

  -- Review stamp whenever an admin decides on a shop.
  if (tg_op = 'INSERT' and new.status <> 'pending')
     or (tg_op = 'UPDATE' and new.status is distinct from old.status) then
    new.reviewed_at := now();
    new.reviewed_by := auth.uid();
  end if;

  -- Invariants: rejecting or re-pending a shop always deactivates it, and a
  -- rejection reason only makes sense on a rejected shop.
  if new.status <> 'approved' then
    new.is_active := false;
  end if;
  if new.status <> 'rejected' then
    new.rejection_reason := null;
  end if;

  return new;
end;
$$;

create trigger shops_guard_write
  before insert or update on public.shops
  for each row execute function public.guard_shop_write();
