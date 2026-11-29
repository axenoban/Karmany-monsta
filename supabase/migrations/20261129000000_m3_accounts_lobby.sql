-- M3 · Cuentas, salas y entrada a partidas de Karmany Monsta.
-- Toda escritura pasa por funciones SECURITY DEFINER con search_path vacío.
-- Los clientes (rol authenticated) solo pueden leer lo permitido por RLS.
-- El servidor de partida usa la clave de servicio (rol service_role).

create extension if not exists pgcrypto with schema extensions;

create schema if not exists karmany_private;
revoke all on schema karmany_private from public;

-- ---------------------------------------------------------------------------
-- Configuración (URL pública del servidor de partida, se rellena al desplegar)
-- ---------------------------------------------------------------------------
create table karmany_private.app_config (
  key text primary key,
  value text not null
);
insert into karmany_private.app_config (key, value) values ('game_server_url', '');

-- ---------------------------------------------------------------------------
-- Perfiles
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null unique
    check (char_length(username) between 3 and 20 and username ~ '^[A-Za-z0-9_]+$'),
  created_at timestamptz not null default now()
);

create function karmany_private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  wanted text := coalesce(new.raw_user_meta_data ->> 'username', '');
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

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function karmany_private.handle_new_user();

-- ---------------------------------------------------------------------------
-- Salas y asientos
-- ---------------------------------------------------------------------------
create table public.rooms (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[A-HJ-NP-Z2-9]{6}$'),
  host_id uuid not null references public.profiles (id) on delete cascade,
  is_public boolean not null default true,
  max_humans int not null check (max_humans between 1 and 4),
  status text not null default 'lobby' check (status in ('lobby', 'playing', 'finished', 'closed')),
  match_seed bigint,
  created_at timestamptz not null default now(),
  started_at timestamptz,
  finished_at timestamptz
);
create index rooms_open_idx on public.rooms (status, is_public, created_at desc);

create table public.room_members (
  room_id uuid not null references public.rooms (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  seat text not null check (seat in ('player_1', 'player_2', 'player_3', 'player_4')),
  ready boolean not null default false,
  joined_at timestamptz not null default now(),
  primary key (room_id, user_id),
  unique (room_id, seat)
);
create index room_members_user_idx on public.room_members (user_id);

-- Códigos secretos de asiento: nunca legibles por los clientes de forma directa.
create table karmany_private.seat_secrets (
  room_id uuid not null references public.rooms (id) on delete cascade,
  seat text not null,
  code text not null,
  primary key (room_id, seat)
);

create table public.match_results (
  room_id uuid primary key references public.rooms (id) on delete cascade,
  ranking jsonb not null,
  finished_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- Funciones auxiliares
-- ---------------------------------------------------------------------------
-- Solo responde por el usuario actual: no sirve para sondear a otros.
create function karmany_private.is_room_member(p_room uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.room_members m where m.room_id = p_room and m.user_id = auth.uid());
$$;

create function karmany_private.random_code() returns text
language plpgsql volatile set search_path = '' as $$
declare
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  bytes bytea := extensions.gen_random_bytes(6);
  result text := '';
  i int;
begin
  for i in 0..5 loop
    result := result || substr(alphabet, (get_byte(bytes, i) % 32) + 1, 1);
  end loop;
  return result;
end;
$$;

create function karmany_private.require_user() returns uuid
language plpgsql stable set search_path = '' as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'Debes iniciar sesión.' using errcode = '28000';
  end if;
  if not exists (select 1 from public.profiles p where p.id = uid) then
    raise exception 'Perfil inexistente.' using errcode = '28000';
  end if;
  return uid;
end;
$$;

-- ---------------------------------------------------------------------------
-- Funciones de sala (clientes autenticados)
-- ---------------------------------------------------------------------------
create function public.create_room(p_max_humans int, p_is_public boolean default true)
returns public.rooms
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
  new_room public.rooms;
  new_code text;
begin
  if p_max_humans is null or p_max_humans < 1 or p_max_humans > 4 then
    raise exception 'La sala admite de 1 a 4 humanos.' using errcode = '22023';
  end if;
  if exists (
    select 1 from public.room_members m join public.rooms r on r.id = m.room_id
    where m.user_id = uid and r.status in ('lobby', 'playing')
  ) then
    raise exception 'Ya estás en una sala activa.' using errcode = '23505';
  end if;
  loop
    new_code := karmany_private.random_code();
    exit when not exists (select 1 from public.rooms r where r.code = new_code);
  end loop;
  insert into public.rooms (code, host_id, is_public, max_humans)
  values (new_code, uid, coalesce(p_is_public, true), p_max_humans)
  returning * into new_room;
  insert into public.room_members (room_id, user_id, seat) values (new_room.id, uid, 'player_1');
  return new_room;
end;
$$;

create function public.join_room(p_code text) returns public.rooms
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
  target public.rooms;
  free_seat text;
begin
  select * into target from public.rooms r where r.code = upper(trim(p_code)) for update;
  if not found then
    raise exception 'No existe una sala con ese código.' using errcode = 'P0002';
  end if;
  if exists (select 1 from public.room_members m where m.room_id = target.id and m.user_id = uid) then
    return target;
  end if;
  if target.status <> 'lobby' then
    raise exception 'La sala ya no admite jugadores.' using errcode = '55000';
  end if;
  if exists (
    select 1 from public.room_members m join public.rooms r on r.id = m.room_id
    where m.user_id = uid and r.status in ('lobby', 'playing')
  ) then
    raise exception 'Ya estás en una sala activa.' using errcode = '23505';
  end if;
  select s.seat into free_seat
  from (values (1, 'player_1'), (2, 'player_2'), (3, 'player_3'), (4, 'player_4')) as s(n, seat)
  where s.n <= target.max_humans
    and not exists (select 1 from public.room_members m where m.room_id = target.id and m.seat = s.seat)
  order by s.n limit 1;
  if free_seat is null then
    raise exception 'La sala está llena.' using errcode = '53400';
  end if;
  insert into public.room_members (room_id, user_id, seat) values (target.id, uid, free_seat);
  return target;
end;
$$;

create function public.set_ready(p_room uuid, p_ready boolean) returns void
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
begin
  update public.room_members m set ready = coalesce(p_ready, false)
  from public.rooms r
  where m.room_id = p_room and m.user_id = uid and r.id = m.room_id and r.status = 'lobby';
  if not found then
    raise exception 'No estás en esa sala o ya empezó.' using errcode = '42501';
  end if;
end;
$$;

create function public.leave_room(p_room uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
  target public.rooms;
begin
  select * into target from public.rooms r where r.id = p_room for update;
  if not found or not karmany_private.is_room_member(p_room) then
    raise exception 'No estás en esa sala.' using errcode = '42501';
  end if;
  if target.status = 'lobby' then
    if target.host_id = uid then
      update public.rooms set status = 'closed' where id = p_room;
    else
      delete from public.room_members where room_id = p_room and user_id = uid;
    end if;
  end if;
  -- En una partida en juego el asiento se conserva para poder reconectar.
end;
$$;

create function public.start_room(p_room uuid) returns public.rooms
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
  target public.rooms;
  member record;
begin
  select * into target from public.rooms r where r.id = p_room for update;
  if not found or target.host_id <> uid then
    raise exception 'Solo el anfitrión puede iniciar la sala.' using errcode = '42501';
  end if;
  if target.status <> 'lobby' then
    raise exception 'La sala no está en espera.' using errcode = '55000';
  end if;
  if exists (select 1 from public.room_members m where m.room_id = p_room and m.user_id <> uid and not m.ready) then
    raise exception 'Todos los jugadores deben estar listos.' using errcode = '55000';
  end if;
  update public.rooms
  set status = 'playing',
      started_at = now(),
      match_seed = (('x' || encode(extensions.gen_random_bytes(4), 'hex'))::bit(32)::int::bigint & 2147483647) + 1
  where id = p_room
  returning * into target;
  for member in select m.seat from public.room_members m where m.room_id = p_room loop
    insert into karmany_private.seat_secrets (room_id, seat, code)
    values (p_room, member.seat, karmany_private.random_code());
  end loop;
  return target;
end;
$$;

-- El jugador obtiene solo su propio código y la URL del servidor.
create function public.get_my_seat_ticket(p_room uuid)
returns table (room_id uuid, seat text, code text, server_url text)
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
begin
  return query
  select m.room_id, m.seat, s.code, (select c.value from karmany_private.app_config c where c.key = 'game_server_url')
  from public.room_members m
  join public.rooms r on r.id = m.room_id and r.status = 'playing'
  join karmany_private.seat_secrets s on s.room_id = m.room_id and s.seat = m.seat
  where m.room_id = p_room and m.user_id = uid;
end;
$$;

-- Salas públicas abiertas con anfitrión y ocupación.
create function public.list_open_rooms()
returns table (id uuid, code text, host text, max_humans int, members int, created_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select r.id, r.code, p.username, r.max_humans,
         (select count(*)::int from public.room_members m where m.room_id = r.id), r.created_at
  from public.rooms r join public.profiles p on p.id = r.host_id
  where r.status = 'lobby' and r.is_public
  order by r.created_at desc
  limit 50;
$$;

-- ---------------------------------------------------------------------------
-- Funciones del servidor de partida (solo service_role)
-- ---------------------------------------------------------------------------
create function public.server_get_room(p_room uuid) returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'room_id', r.id,
    'status', r.status,
    'seed', r.match_seed,
    'seats', coalesce((
      select jsonb_agg(jsonb_build_object('seat', m.seat, 'code', s.code) order by m.seat)
      from public.room_members m
      join karmany_private.seat_secrets s on s.room_id = m.room_id and s.seat = m.seat
      where m.room_id = r.id), '[]'::jsonb))
  from public.rooms r where r.id = p_room and r.status = 'playing';
$$;

create function public.server_finish_room(p_room uuid, p_ranking jsonb) returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.rooms set status = 'finished', finished_at = now() where id = p_room and status = 'playing';
  if found then
    insert into public.match_results (room_id, ranking) values (p_room, coalesce(p_ranking, '[]'::jsonb))
    on conflict (room_id) do nothing;
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- RLS y permisos
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.rooms enable row level security;
alter table public.room_members enable row level security;
alter table public.match_results enable row level security;
alter table karmany_private.app_config enable row level security;
alter table karmany_private.seat_secrets enable row level security;

create policy profiles_read on public.profiles for select to authenticated using (true);
create policy profiles_update_own on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
create policy rooms_read on public.rooms for select to authenticated
  using (is_public or host_id = auth.uid() or karmany_private.is_room_member(id));
create policy members_read on public.room_members for select to authenticated
  using (karmany_private.is_room_member(room_id));
create policy results_read on public.match_results for select to authenticated
  using (karmany_private.is_room_member(room_id));

revoke all on public.profiles, public.rooms, public.room_members, public.match_results from anon, authenticated;
grant select on public.profiles, public.rooms, public.room_members, public.match_results to authenticated;
grant update (username) on public.profiles to authenticated;

revoke all on all functions in schema public from public, anon;
grant execute on function public.create_room(int, boolean), public.join_room(text), public.set_ready(uuid, boolean),
  public.leave_room(uuid), public.start_room(uuid), public.get_my_seat_ticket(uuid), public.list_open_rooms()
  to authenticated;
revoke execute on function public.server_get_room(uuid), public.server_finish_room(uuid, jsonb) from authenticated;
grant execute on function public.server_get_room(uuid), public.server_finish_room(uuid, jsonb) to service_role;
revoke all on all functions in schema karmany_private from public, anon, authenticated;
-- Las políticas RLS se evalúan con el rol del cliente: solo necesitan esta función.
grant usage on schema karmany_private to authenticated;
grant execute on function karmany_private.is_room_member(uuid) to authenticated;
