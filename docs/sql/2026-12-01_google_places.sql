create unique index if not exists places_google_place_id_key
  on public.places (google_place_id)
  where google_place_id is not null;

create or replace function public.import_google_place(
  p_city_id bigint,
  p_google_place_id text,
  p_name text,
  p_address text,
  p_latitude numeric,
  p_longitude numeric
)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_place_id bigint;
  v_city_id bigint;
begin
  if auth.uid() is null then
    raise exception 'You need to log in to add a place.' using errcode = '42501';
  end if;
  if coalesce(trim(p_google_place_id), '') = '' then
    raise exception 'Missing Google place id.' using errcode = '22023';
  end if;
  if coalesce(trim(p_name), '') = '' or length(trim(p_name)) > 200 then
    raise exception 'Place name must be between 1 and 200 characters.' using errcode = '22023';
  end if;
  if not exists (select 1 from public.cities where id = p_city_id) then
    raise exception 'City not found.' using errcode = '22023';
  end if;

  select id, city_id into v_place_id, v_city_id
  from public.places
  where google_place_id = trim(p_google_place_id);

  if v_place_id is null then
    insert into public.places (city_id, name, address, latitude, longitude, google_place_id)
    values (
      p_city_id,
      trim(p_name),
      nullif(trim(p_address), ''),
      p_latitude,
      p_longitude,
      trim(p_google_place_id)
    )
    returning id, city_id into v_place_id, v_city_id;
  end if;

  if v_city_id <> p_city_id then
    raise exception 'This place belongs to another city.' using errcode = '22023';
  end if;

  return v_place_id;
end;
$$;

revoke all on function public.import_google_place(bigint, text, text, text, numeric, numeric) from public, anon;
grant execute on function public.import_google_place(bigint, text, text, text, numeric, numeric) to authenticated;
