-- =============================================================================
-- 0006 · Realtime publication + admin dashboard stats RPC (ADR-0006)
-- =============================================================================

-- Clients receive change events for these tables (RLS-filtered per subscriber)
-- and use them as "something changed → refetch" signals.
alter publication supabase_realtime add table public.shops, public.products;

-- All dashboard numbers in ONE round trip. Admin only.
create or replace function public.admin_dashboard_stats()
returns json
language plpgsql
stable
set search_path = ''
as $$
declare
  v_result json;
begin
  if not public.is_admin() then
    raise exception 'Not authorised' using errcode = '42501';
  end if;

  select json_build_object(
    'total_shops',    (select count(*) from public.shops),
    'active_shops',   (select count(*) from public.shops where status = 'approved' and is_active),
    'pending_shops',  (select count(*) from public.shops where status = 'pending'),
    'rejected_shops', (select count(*) from public.shops where status = 'rejected'),
    'total_products', (select count(*) from public.products),
    'shops_by_zone',  (
      select coalesce(json_object_agg(zone, shop_count), '{}'::json)
      from (select zone, count(*) as shop_count from public.shops group by zone) z
    )
  ) into v_result;

  return v_result;
end;
$$;

revoke execute on function public.admin_dashboard_stats() from public, anon;
grant execute on function public.admin_dashboard_stats() to authenticated;
