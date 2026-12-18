-- =============================================================================
-- 0003 · Row-Level Security
-- Permission matrix (docs/04-security.md):
--   profiles : admin read all        | owner read own            | nobody writes via API
--   shops    : admin read/insert/upd | owner read own, insert own | no deletes
--   products : admin read all        | owner read own; write ONLY while own shop
--                                      is approved AND active
-- anon (not signed in) has no policies → denied everywhere.
-- =============================================================================

alter table public.profiles enable row level security;
alter table public.shops    enable row level security;
alter table public.products enable row level security;

-- Defence in depth: anon has no business with these tables at all.
revoke all on public.profiles, public.shops, public.products from anon;

-- profiles -------------------------------------------------------------------
create policy "profiles: read own, admin reads all"
  on public.profiles for select to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()));
-- No insert/update/delete policies: rows are created by handle_new_user(),
-- and roles can never be changed through the API.

-- shops ----------------------------------------------------------------------
create policy "shops: read own, admin reads all"
  on public.shops for select to authenticated
  using (owner_id = (select auth.uid()) or (select public.is_admin()));

-- Owners may register exactly their own shop (owner_id is UNIQUE → one per owner).
-- The guard trigger (0004) additionally forces status = pending for non-admins.
create policy "shops: owner inserts own, admin inserts any"
  on public.shops for insert to authenticated
  with check (owner_id = (select auth.uid()) or (select public.is_admin()));

-- Only admins edit shops (details, approve/reject, activate/deactivate).
-- Owners cannot modify a registration after submitting it.
create policy "shops: admin updates"
  on public.shops for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));
-- No delete policy: shops are never deleted through the API.

-- products -------------------------------------------------------------------
create policy "products: read own shop's, admin reads all"
  on public.products for select to authenticated
  using (
    (select public.is_admin())
    or exists (
      select 1 from public.shops s
      where s.id = products.shop_id
        and s.owner_id = (select auth.uid())
    )
  );

create policy "products: owner inserts while shop approved and active"
  on public.products for insert to authenticated
  with check (
    exists (
      select 1 from public.shops s
      where s.id = products.shop_id
        and s.owner_id = (select auth.uid())
        and s.status = 'approved'
        and s.is_active
    )
  );

create policy "products: owner updates while shop approved and active"
  on public.products for update to authenticated
  using (
    exists (
      select 1 from public.shops s
      where s.id = products.shop_id
        and s.owner_id = (select auth.uid())
        and s.status = 'approved'
        and s.is_active
    )
  )
  with check (
    exists (
      select 1 from public.shops s
      where s.id = products.shop_id
        and s.owner_id = (select auth.uid())
        and s.status = 'approved'
        and s.is_active
    )
  );

create policy "products: owner deletes while shop approved and active"
  on public.products for delete to authenticated
  using (
    exists (
      select 1 from public.shops s
      where s.id = products.shop_id
        and s.owner_id = (select auth.uid())
        and s.status = 'approved'
        and s.is_active
    )
  );
