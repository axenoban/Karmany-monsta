-- M4 · Registro de partidas en curso en la base (el plan gratuito del
-- alojamiento no conserva disco) e historial de partidas por jugador.

create table karmany_private.match_records (
  room_id uuid primary key references public.rooms (id) on delete cascade,
  record jsonb not null,
  updated_at timestamptz not null default now()
);
alter table karmany_private.match_records enable row level security;

-- El servidor guarda el registro (seed + asientos + comandos) tras cada jugada.
create function public.server_save_record_with_secret(p_room uuid, p_record jsonb, p_secret text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform karmany_private.check_server_secret(p_secret);
  if not exists (select 1 from public.rooms r where r.id = p_room and r.status = 'playing') then
    raise exception 'La sala no está en juego.' using errcode = '55000';
  end if;
  if p_record is null or jsonb_typeof(p_record) <> 'object' or octet_length(p_record::text) > 2000000 then
    raise exception 'Registro no válido.' using errcode = '22023';
  end if;
  insert into karmany_private.match_records (room_id, record, updated_at) values (p_room, p_record, now())
  on conflict (room_id) do update set record = excluded.record, updated_at = now();
end;
$$;

-- La carga de sala incluye el último registro, si existe.
create or replace function public.server_get_room(p_room uuid) returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'room_id', r.id,
    'status', r.status,
    'seed', r.match_seed,
    'seats', coalesce((
      select jsonb_agg(jsonb_build_object('seat', m.seat, 'code', s.code) order by m.seat)
      from public.room_members m
      join karmany_private.seat_secrets s on s.room_id = m.room_id and s.seat = m.seat
      where m.room_id = r.id), '[]'::jsonb),
    'record', (select mr.record from karmany_private.match_records mr where mr.room_id = r.id))
  from public.rooms r where r.id = p_room and r.status = 'playing';
$$;

-- Historial del jugador: una fila por partida terminada en la que participó.
create function public.my_match_history()
returns table (room_id uuid, code text, finished_at timestamptz, seat text, rank int, legacy_points int, humans int, won boolean)
language sql stable security definer set search_path = '' as $$
  select r.id, r.code, mr.finished_at, m.seat,
         coalesce((row ->> 'rank')::int, 0),
         coalesce((row ->> 'legacy_points')::int, 0),
         (select count(*)::int from public.room_members x where x.room_id = r.id),
         coalesce((row ->> 'rank')::int, 0) = 1
  from public.room_members m
  join public.rooms r on r.id = m.room_id and r.status = 'finished'
  join public.match_results mr on mr.room_id = r.id
  left join lateral (
    select e as row from jsonb_array_elements(mr.ranking) e where e ->> 'player_id' = m.seat limit 1
  ) ranked on true
  where m.user_id = auth.uid()
  order by mr.finished_at desc
  limit 100;
$$;

revoke all on function public.server_save_record_with_secret(uuid, jsonb, text) from public, authenticated;
grant execute on function public.server_save_record_with_secret(uuid, jsonb, text) to anon, service_role;
revoke all on function public.my_match_history() from public, anon;
grant execute on function public.my_match_history() to authenticated;

-- Cuentas de Google: no traen 'username'; se toma el nombre de la cuenta
-- (sin espacios ni símbolos) y, si no sirve, 'jugador' con sufijo único.
create or replace function karmany_private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  wanted text := coalesce(nullif(new.raw_user_meta_data ->> 'username', ''),
                          nullif(new.raw_user_meta_data ->> 'name', ''),
                          nullif(new.raw_user_meta_data ->> 'full_name', ''), '');
  base text;
  candidate text;
  attempt int := 0;
begin
  base := regexp_replace(wanted, '[^A-Za-z0-9_]', '', 'g');
  if char_length(base) < 3 then
    base := 'jugador';
  end if;
  base := left(base, 14);
  candidate := base;
  while exists (select 1 from public.profiles p where p.username = candidate) loop
    attempt := attempt + 1;
    candidate := base || '_' || substr(md5(new.id::text || attempt::text), 1, 5);
  end loop;
  insert into public.profiles (id, username) values (new.id, candidate);
  return new;
end;
$$;
