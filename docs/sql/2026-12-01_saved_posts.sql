grant select, insert, delete on public.saved_posts to authenticated;

alter table public.saved_posts enable row level security;

create policy "saved_posts_select_own" on public.saved_posts
  for select to authenticated using (auth.uid() = user_id);

create policy "saved_posts_insert_own" on public.saved_posts
  for insert to authenticated with check (auth.uid() = user_id);

create policy "saved_posts_delete_own" on public.saved_posts
  for delete to authenticated using (auth.uid() = user_id);
