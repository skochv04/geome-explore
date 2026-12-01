create or replace function public.save_count(public.posts)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select count(*) from public.saved_posts where post_id = $1.id;
$$;

revoke all on function public.save_count(public.posts) from public;
grant execute on function public.save_count(public.posts) to anon, authenticated;
