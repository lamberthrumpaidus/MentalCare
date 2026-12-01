-- Private per-account avatar storage. One fixed object per account.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('mentalcare-avatars','mentalcare-avatars',false,2097152,array['image/png'])
on conflict (id) do nothing;
create policy mc_avatar_select on storage.objects for select to authenticated
using (bucket_id='mentalcare-avatars' and name=(select auth.uid())::text || '/avatar.png');
create policy mc_avatar_insert on storage.objects for insert to authenticated
with check (bucket_id='mentalcare-avatars' and name=(select auth.uid())::text || '/avatar.png');
create policy mc_avatar_update on storage.objects for update to authenticated
using (bucket_id='mentalcare-avatars' and name=(select auth.uid())::text || '/avatar.png')
with check (bucket_id='mentalcare-avatars' and name=(select auth.uid())::text || '/avatar.png');
create policy mc_avatar_delete on storage.objects for delete to authenticated
using (bucket_id='mentalcare-avatars' and name=(select auth.uid())::text || '/avatar.png');
create policy mc_avatar_guard on storage.objects as restrictive for all to authenticated
using (bucket_id<>'mentalcare-avatars' or (name=(select auth.uid())::text || '/avatar.png' and (select mc_private.verified_email())))
with check (bucket_id<>'mentalcare-avatars' or (name=(select auth.uid())::text || '/avatar.png' and (select mc_private.verified_email())));
