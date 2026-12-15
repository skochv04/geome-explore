alter table public.post_comments
  add column if not exists parent_id bigint
    references public.post_comments (id) on delete cascade,
  add column if not exists reply_to_author_id uuid
    references public.profiles (id) on delete set null;

create index if not exists post_comments_parent_id_idx
  on public.post_comments (parent_id);

create or replace function public.prepare_post_comment()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.created_at := now();
  new.updated_at := null;

  if new.parent_id is null then
    new.reply_to_author_id := null;
    return new;
  end if;

  if not exists (
    select 1
    from public.post_comments c
    where c.id = new.parent_id
      and c.post_id = new.post_id
      and c.parent_id is null
  ) then
    raise exception 'A reply must answer a comment of the same collection';
  end if;

  if new.reply_to_author_id is not null and not exists (
    select 1
    from public.post_comments c
    where (c.id = new.parent_id or c.parent_id = new.parent_id)
      and c.author_id = new.reply_to_author_id
  ) then
    raise exception 'A reply can only mention someone from the same thread';
  end if;

  return new;
end;
$$;

drop trigger if exists post_comments_prepare on public.post_comments;
create trigger post_comments_prepare
  before insert on public.post_comments
  for each row
  execute function public.prepare_post_comment();

create or replace function public.touch_post_comment()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.post_id := old.post_id;
  new.author_id := old.author_id;
  new.parent_id := old.parent_id;
  new.created_at := old.created_at;
  if new.reply_to_author_id is not null then
    new.reply_to_author_id := old.reply_to_author_id;
  end if;
  if new.content is distinct from old.content then
    new.updated_at := now();
  else
    new.updated_at := old.updated_at;
  end if;
  return new;
end;
$$;

create table if not exists public.post_comment_likes (
  comment_id bigint not null
    references public.post_comments (id) on delete cascade,
  user_id uuid not null default auth.uid()
    references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (comment_id, user_id)
);

create index if not exists post_comment_likes_user_id_idx
  on public.post_comment_likes (user_id);

alter table public.post_comment_likes enable row level security;

grant select on public.post_comment_likes to anon, authenticated;
grant insert, delete on public.post_comment_likes to authenticated;

drop policy if exists "Comment likes are visible with their comment"
  on public.post_comment_likes;
create policy "Comment likes are visible with their comment"
  on public.post_comment_likes
  for select
  to anon, authenticated
  using (
    exists (
      select 1 from public.post_comments c
      where c.id = post_comment_likes.comment_id
    )
  );

drop policy if exists "Users like comments as themselves"
  on public.post_comment_likes;
create policy "Users like comments as themselves"
  on public.post_comment_likes
  for insert
  to authenticated
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.post_comments c
      where c.id = post_comment_likes.comment_id
    )
  );

drop policy if exists "Users remove their own likes"
  on public.post_comment_likes;
create policy "Users remove their own likes"
  on public.post_comment_likes
  for delete
  to authenticated
  using (user_id = (select auth.uid()));

create or replace function public.like_count(public.post_comments)
returns bigint
language sql
stable
set search_path = ''
as $$
  select count(*) from public.post_comment_likes where comment_id = $1.id;
$$;

create or replace function public.liked_by_me(public.post_comments)
returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (
    select 1
    from public.post_comment_likes
    where comment_id = $1.id
      and user_id = (select auth.uid())
  );
$$;

revoke all on function public.like_count(public.post_comments) from public;
revoke all on function public.liked_by_me(public.post_comments) from public;
grant execute on function public.like_count(public.post_comments)
  to anon, authenticated;
grant execute on function public.liked_by_me(public.post_comments)
  to anon, authenticated;
