-- =============================================================================
-- 0002 · Auth → profiles, and the is_admin() helper used by every policy
-- =============================================================================

-- Every new auth user gets a profile with role 'shop_owner'.
-- SECURITY: the role is NEVER taken from client-supplied signup metadata, so a
-- user cannot sign up as an admin. Admins are promoted via SQL / seed script only.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, role, email)
  values (new.id, 'shop_owner', new.email);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- True when the calling user is an admin.
-- SECURITY DEFINER so it can read profiles regardless of the caller's RLS view;
-- empty search_path prevents search-path hijacking.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles
    where id = (select auth.uid())
      and role = 'admin'
  );
$$;

revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated, service_role;
