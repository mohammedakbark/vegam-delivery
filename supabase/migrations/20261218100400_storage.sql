-- =============================================================================
-- 0005 · Storage buckets + policies (ADR-0007)
-- Public READ (catalogue images), owner-scoped WRITE: objects must live under
-- "<auth.uid()>/<uuid>.<ext>". Admins may write anywhere in these buckets.
-- =============================================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('shop-photos',    'shop-photos',    true, 5242880, array['image/jpeg', 'image/png', 'image/webp']),
  ('product-images', 'product-images', true, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public             = excluded.public,
      file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

create policy "images: read own folder, admin reads all"
  on storage.objects for select to authenticated
  using (
    bucket_id in ('shop-photos', 'product-images')
    and ((storage.foldername(name))[1] = (select auth.uid())::text or (select public.is_admin()))
  );

create policy "images: upload to own folder, admin anywhere"
  on storage.objects for insert to authenticated
  with check (
    bucket_id in ('shop-photos', 'product-images')
    and ((storage.foldername(name))[1] = (select auth.uid())::text or (select public.is_admin()))
  );

create policy "images: update own folder, admin anywhere"
  on storage.objects for update to authenticated
  using (
    bucket_id in ('shop-photos', 'product-images')
    and ((storage.foldername(name))[1] = (select auth.uid())::text or (select public.is_admin()))
  )
  with check (
    bucket_id in ('shop-photos', 'product-images')
    and ((storage.foldername(name))[1] = (select auth.uid())::text or (select public.is_admin()))
  );

create policy "images: delete own folder, admin anywhere"
  on storage.objects for delete to authenticated
  using (
    bucket_id in ('shop-photos', 'product-images')
    and ((storage.foldername(name))[1] = (select auth.uid())::text or (select public.is_admin()))
  );
