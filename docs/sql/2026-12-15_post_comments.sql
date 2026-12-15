create table public.post_comments (
  id bigint generated always as identity primary key,
  post_id bigint not null references public.posts (id) on delete cascade,
  author_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  content text not null check (length(trim(content)) between 1 and 1000),
  created_at timestamptz not null default now()
);

create index post_comments_post_id_created_at_idx
  on public.post_comments (post_id, created_at);

alter table public.post_comments enable row level security;

grant select on public.post_comments to anon, authenticated;
grant insert, delete on public.post_comments to authenticated;

create policy "Comments are visible with their collection"
  on public.post_comments
  for select
  to anon, authenticated
  using (
    exists (select 1 from public.posts p where p.id = post_comments.post_id)
  );

create policy "Users add comments as themselves"
  on public.post_comments
  for insert
  to authenticated
  with check (
    author_id = (select auth.uid())
    and exists (select 1 from public.posts p where p.id = post_comments.post_id)
  );

create policy "Users delete their own comments"
  on public.post_comments
  for delete
  to authenticated
  using (author_id = (select auth.uid()));
