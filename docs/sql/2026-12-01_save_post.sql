create or replace function public.save_post(
  p_post_id bigint,
  p_city_id bigint,
  p_title text,
  p_description text,
  p_duration_minutes integer,
  p_category_ids bigint[],
  p_steps jsonb
)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_post_id bigint := p_post_id;
  v_step jsonb;
  v_index integer := 1;
  v_place_id bigint;
  v_step_id bigint;
  v_kept bigint[] := '{}';
  v_name text;
begin
  if v_user is null then
    raise exception 'You need to log in to save a collection.' using errcode = '42501';
  end if;
  if coalesce(trim(p_title), '') = '' or length(trim(p_title)) > 200 then
    raise exception 'Title must be between 1 and 200 characters.' using errcode = '22023';
  end if;
  if p_duration_minutes is null or p_duration_minutes <= 0 then
    raise exception 'Choose how long the route takes.' using errcode = '22023';
  end if;
  if coalesce(array_length(p_category_ids, 1), 0) = 0 then
    raise exception 'Choose at least one category.' using errcode = '22023';
  end if;
  if jsonb_typeof(p_steps) is distinct from 'array' or jsonb_array_length(p_steps) = 0 then
    raise exception 'Add at least one place.' using errcode = '22023';
  end if;
  if not exists (select 1 from public.cities where id = p_city_id) then
    raise exception 'City not found.' using errcode = '22023';
  end if;

  if v_post_id is null then
    insert into public.posts (
      author_id, city_id, title, description, duration_minutes, updated_at
    )
    values (
      v_user,
      p_city_id,
      trim(p_title),
      nullif(trim(p_description), ''),
      p_duration_minutes,
      now()
    )
    returning id into v_post_id;
  else
    update public.posts
    set city_id = p_city_id,
        title = trim(p_title),
        description = nullif(trim(p_description), ''),
        duration_minutes = p_duration_minutes,
        updated_at = now()
    where id = v_post_id and author_id = v_user;
    if not found then
      raise exception 'Collection not found.' using errcode = '42501';
    end if;
  end if;

  delete from public.post_categories where post_id = v_post_id;
  insert into public.post_categories (post_id, category_id)
  select distinct v_post_id, category_id
  from unnest(p_category_ids) as category_id
  where exists (select 1 from public.categories c where c.id = category_id);

  delete from public.post_places
  where post_id = v_post_id
    and id not in (
      select (value ->> 'id')::bigint
      from jsonb_array_elements(p_steps)
      where nullif(value ->> 'id', '') is not null
    );

  update public.post_places
  set position = position + 100000
  where post_id = v_post_id;

  for v_step in select value from jsonb_array_elements(p_steps)
  loop
    v_place_id := nullif(v_step ->> 'place_id', '')::bigint;
    if v_place_id is null then
      v_name := trim(coalesce(v_step -> 'new_place' ->> 'name', ''));
      if v_name = '' or length(v_name) > 200 then
        raise exception 'Every new place needs a name.' using errcode = '22023';
      end if;
      insert into public.places (city_id, name, address)
      values (p_city_id, v_name, nullif(trim(v_step -> 'new_place' ->> 'address'), ''))
      returning id into v_place_id;
    elsif not exists (
      select 1 from public.places where id = v_place_id and city_id = p_city_id
    ) then
      raise exception 'Every place must be in the selected city.' using errcode = '22023';
    end if;

    v_step_id := nullif(v_step ->> 'id', '')::bigint;
    if v_step_id is not null then
      update public.post_places
      set place_id = v_place_id,
          position = v_index,
          description = nullif(trim(v_step ->> 'description'), '')
      where id = v_step_id and post_id = v_post_id;
      if not found then
        v_step_id := null;
      end if;
    end if;
    if v_step_id is null then
      insert into public.post_places (post_id, place_id, position, description)
      values (v_post_id, v_place_id, v_index, nullif(trim(v_step ->> 'description'), ''))
      returning id into v_step_id;
    end if;

    v_kept := v_kept || v_step_id;
    v_index := v_index + 1;
  end loop;

  delete from public.post_places
  where post_id = v_post_id and not (id = any (v_kept));

  return v_post_id;
end;
$$;

create or replace function public.delete_post(p_post_id bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'You need to log in to delete a collection.' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.posts where id = p_post_id and author_id = auth.uid()
  ) then
    raise exception 'Collection not found.' using errcode = '42501';
  end if;

  delete from public.saved_posts where post_id = p_post_id;
  delete from public.post_categories where post_id = p_post_id;
  delete from public.post_places where post_id = p_post_id;
  delete from public.posts where id = p_post_id;
end;
$$;

revoke all on function public.save_post(bigint, bigint, text, text, integer, bigint[], jsonb) from public, anon;
grant execute on function public.save_post(bigint, bigint, text, text, integer, bigint[], jsonb) to authenticated;

revoke all on function public.delete_post(bigint) from public, anon;
grant execute on function public.delete_post(bigint) to authenticated;
