-- ============================================================================
-- OloomAmooz (علوم‌آموز) — Supabase Storage Buckets & Policies
-- ============================================================================

insert into storage.buckets (id, name, public, file_size_limit) values
  ('textbooks-pdf',   'textbooks-pdf',   true, 104857600), -- 100 MB
  ('chapter-videos',  'chapter-videos',  true, 524288000), -- 500 MB
  ('chapter-images',  'chapter-images',  true, 10485760),  -- 10 MB
  ('models-3d',       'models-3d',       true, 52428800),  -- 50 MB
  ('avatars',         'avatars',         true, 5242880),   -- 5 MB
  ('community-media', 'community-media', true, 10485760)   -- 10 MB
on conflict (id) do nothing;

-- Public read access for educational media
create policy "Public read educational storage"
  on storage.objects for select
  using (bucket_id in ('textbooks-pdf', 'chapter-videos', 'chapter-images', 'models-3d', 'avatars', 'community-media'));

-- Admin-only uploads for official educational buckets
create policy "Admins upload official content"
  on storage.objects for insert
  with check (
    bucket_id in ('textbooks-pdf', 'chapter-videos', 'chapter-images', 'models-3d')
    and public.has_admin_role(array['super_admin', 'content_editor'])
  );

create policy "Admins delete official content"
  on storage.objects for delete
  using (
    bucket_id in ('textbooks-pdf', 'chapter-videos', 'chapter-images', 'models-3d')
    and public.has_admin_role(array['super_admin', 'content_editor'])
  );

-- Authenticated users can upload only to their own folder in avatars / community-media
create policy "Users upload own avatar"
  on storage.objects for insert
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "Users upload own community media"
  on storage.objects for insert
  with check (
    bucket_id = 'community-media'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
