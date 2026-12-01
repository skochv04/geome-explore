create table public.post_place_photos (
  id bigint generated always as identity primary key,
  post_place_id bigint not null references public.post_places (id) on delete cascade,
  url text not null check (length(trim(url)) > 0),
  position integer not null default 0 check (position >= 0),
  created_at timestamptz not null default now(),
  unique (post_place_id, position)
);

create index post_place_photos_post_place_id_position_idx
  on public.post_place_photos (post_place_id, position);

alter table public.post_place_photos enable row level security;

grant select on public.post_place_photos to anon, authenticated;
grant insert, update, delete on public.post_place_photos to authenticated;

create policy "Photos are visible with their place"
  on public.post_place_photos
  for select
  to anon, authenticated
  using (
    exists (
      select 1
      from public.post_places pp
      where pp.id = post_place_photos.post_place_id
    )
  );

create policy "Authors manage photos of their posts"
  on public.post_place_photos
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.post_places pp
      join public.posts p on p.id = pp.post_id
      where pp.id = post_place_photos.post_place_id
        and p.author_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1
      from public.post_places pp
      join public.posts p on p.id = pp.post_id
      where pp.id = post_place_photos.post_place_id
        and p.author_id = (select auth.uid())
    )
  );
