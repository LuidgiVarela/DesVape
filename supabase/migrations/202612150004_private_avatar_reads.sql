-- Deploy private-avatar and its client before closing direct downloads.
-- Keep the owner and live-session policies in force. Storage.remove() needs
-- SELECT as well as DELETE. No download, list or signing needs client SELECT.
create policy "avatar select only during removal" on storage.objects
  as restrictive for select to authenticated
  using (
    bucket_id <> 'avatars' or
    storage.allow_only_operation('storage.object.delete_many')
  );

-- The app uploads a new flat PNG on every change. Keep deletion enumerable
-- and prevent signed uploads from surviving the session that issued them.
create policy "avatar direct upload only" on storage.objects
  as restrictive for insert to authenticated
  with check (
    bucket_id <> 'avatars' or (
      storage.allow_only_operation('storage.object.upload')
      and name ~ '^[0-9a-f-]+/[A-Za-z0-9_-]+[.]png$'
    )
  );
