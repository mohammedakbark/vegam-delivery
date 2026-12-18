-- Explicit, least-privilege table grants for the Data API roles.
--
-- The project was created with "Grant API access to new tables automatically"
-- turned OFF, so nothing is exposed by default. Each role gets only the
-- statement types it needs; RLS (migration 3) then decides which ROWS.
--
--   anon           -> nothing (no grants; migration 3 also revokes)
--   authenticated  -> only the operations the apps perform
--   service_role   -> full access, used by tool/seed.dart only (never shipped)

grant usage on schema public to authenticated, service_role;

-- profiles: read-only for clients. The role is server-assigned (handle_new_user)
-- and there is no client write path at all.
grant select on public.profiles to authenticated;

-- shops: owners register (insert) and read their own; admins update (approve,
-- reject, activate, edit). No DELETE: deleting shops is out of scope.
grant select, insert, update on public.shops to authenticated;

-- products: full CRUD for owners of approved+active shops and admins (via RLS).
grant select, insert, update, delete on public.products to authenticated;

-- Seed / maintenance (service-role key lives only in the local tool/.env).
grant all on public.profiles, public.shops, public.products to service_role;
