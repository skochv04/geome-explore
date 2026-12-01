insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('avatars', 'avatars', true, 5242880, array['image/jpeg', 'image/png', 'image/webp']),
  ('collection-photos', 'collection-photos', true, 10485760, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

create policy "Users upload photos to their own folder"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id in ('avatars', 'collection-photos')
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy "Users delete photos from their own folder"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id in ('avatars', 'collection-photos')
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create or replace function public.set_post_photos(
  p_post_id bigint,
  p_cover_url text,
  p_step_photos jsonb
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_step record;
begin
  if auth.uid() is null then
    raise exception 'You need to log in to save photos.' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.posts where id = p_post_id and author_id = auth.uid()
  ) then
    raise exception 'Collection not found.' using errcode = '42501';
  end if;
  if jsonb_typeof(coalesce(p_step_photos, '[]'::jsonb)) is distinct from 'array' then
    raise exception 'Photos must be a list.' using errcode = '22023';
  end if;

  update public.posts
  set cover_url = nullif(trim(p_cover_url), '')
  where id = p_post_id;

  delete from public.post_place_photos photo
  using public.post_places step
  where photo.post_place_id = step.id and step.post_id = p_post_id;

  for v_step in
    select id, (row_number() over (order by position, id) - 1)::integer as step_index
    from public.post_places
    where post_id = p_post_id
  loop
    insert into public.post_place_photos (post_place_id, url, position)
    select v_step.id, trim(photo.url), (photo.ordinality - 1)::integer
    from jsonb_array_elements_text(
      coalesce(p_step_photos -> v_step.step_index, '[]'::jsonb)
    ) with ordinality as photo(url, ordinality)
    where trim(photo.url) <> '';
  end loop;
end;
$$;

revoke all on function public.set_post_photos(bigint, text, jsonb) from public, anon;
grant execute on function public.set_post_photos(bigint, text, jsonb) to authenticated;
