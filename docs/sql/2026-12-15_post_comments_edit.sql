alter table public.post_comments
  add column if not exists updated_at timestamptz;

create or replace function public.touch_post_comment()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.content is distinct from old.content then
    new.updated_at := now();
  end if;
  return new;
end;
$$;

drop trigger if exists post_comments_touch on public.post_comments;
create trigger post_comments_touch
  before update on public.post_comments
  for each row
  execute function public.touch_post_comment();

grant update (content) on public.post_comments to authenticated;

drop policy if exists "Users edit their own comments" on public.post_comments;
create policy "Users edit their own comments"
  on public.post_comments
  for update
  to authenticated
  using (author_id = (select auth.uid()))
  with check (author_id = (select auth.uid()));
