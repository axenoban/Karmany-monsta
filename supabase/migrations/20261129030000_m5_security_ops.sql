-- M5 · Seguridad y operación: límites de uso, retención de registros (90 días,
-- decisión del propietario 2026-11-29), moderación de nombres, reportes de
-- jugadores y borrado de la propia cuenta.

-- ---------------------------------------------------------------------------
-- Límites de uso por usuario y acción
-- ---------------------------------------------------------------------------
create table karmany_private.rate_events (
  id bigserial primary key,
  user_id uuid not null,
  action text not null,
  at timestamptz not null default now()
);
create index rate_events_lookup on karmany_private.rate_events (user_id, action, at);
alter table karmany_private.rate_events enable row level security;

-- Cuenta el intento y lo rechaza si supera p_max en la ventana. El intento solo
-- queda registrado si la transacción termina bien; por eso las funciones que
-- deben contar fallos (unirse con código) no lanzan error en ese caso.
create function karmany_private.rate_limit(p_user uuid, p_action text, p_max int, p_window interval) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from karmany_private.rate_events e
      where e.user_id = p_user and e.action = p_action and e.at > now() - p_window) >= p_max then
    raise exception 'Demasiados intentos; espera un momento y vuelve a probar.' using errcode = '54000';
  end if;
  insert into karmany_private.rate_events (user_id, action) values (p_user, p_action);
end;
$$;

-- ---------------------------------------------------------------------------
-- Retención: el registro jugada a jugada dura 90 días; el historial (puesto y
-- PL en match_results) se conserva. Se ejecuta de forma perezosa al crear salas.
-- ---------------------------------------------------------------------------
create function karmany_private.purge_expired() returns void
language sql security definer set search_path = '' as $$
  delete from karmany_private.match_records where updated_at < now() - interval '90 days';
  delete from karmany_private.rate_events where at < now() - interval '2 days';
$$;

-- ---------------------------------------------------------------------------
-- Moderación de nombres
-- ---------------------------------------------------------------------------
-- Términos prohibidos en minúsculas y sin acentos; se buscan como subcadena
-- tras normalizar números parecidos a letras. El propietario puede ampliar la
-- lista desde el panel de Supabase (tabla karmany_private.banned_name_terms).
create table karmany_private.banned_name_terms (term text primary key check (term = lower(term) and char_length(term) >= 4));
alter table karmany_private.banned_name_terms enable row level security;
insert into karmany_private.banned_name_terms (term) values
  ('puta'), ('puto'), ('mierda'), ('pendejo'), ('cabron'), ('maricon'), ('verga'), ('culero'),
  ('gilipollas'), ('joder'), ('zorra'), ('chinga'), ('nazi'), ('hitler'),
  ('fuck'), ('shit'), ('bitch'), ('cunt'), ('nigger'), ('nigga'), ('faggot'), ('whore'),
  ('pussy'), ('asshole'), ('retard');

create function karmany_private.name_allowed(p_name text) returns boolean
language sql stable security definer set search_path = '' as $$
  select not exists (
    select 1 from karmany_private.banned_name_terms t
    where position(t.term in translate(lower(replace(coalesce(p_name, ''), '_', '')), '013457@$', 'oieastas')) > 0
  );
$$;

-- Ningún nombre prohibido entra en perfiles, por ninguna vía.
create function karmany_private.check_username() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if not karmany_private.name_allowed(new.username) then
    raise exception 'Ese nombre no está permitido.' using errcode = '22023';
  end if;
  return new;
end;
$$;
create trigger profiles_check_username
  before insert or update of username on public.profiles
  for each row execute function karmany_private.check_username();

-- Alta de cuenta: un nombre pedido o de Google que no esté permitido se
-- sustituye por 'jugador' con sufijo único (el alta no falla por el nombre).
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
  if char_length(base) < 3 or not karmany_private.name_allowed(base) then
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

-- El cambio de nombre pasa solo por esta función (mensajes claros y límite).
drop policy profiles_update_own on public.profiles;
revoke update (username) on public.profiles from authenticated;

create function public.change_username(p_username text) returns text
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
  wanted text := trim(coalesce(p_username, ''));
begin
  if char_length(wanted) < 3 or char_length(wanted) > 20 or wanted !~ '^[A-Za-z0-9_]+$' then
    raise exception 'El nombre debe tener de 3 a 20 letras, números o _.' using errcode = '22023';
  end if;
  if not karmany_private.name_allowed(wanted) then
    raise exception 'Ese nombre no está permitido.' using errcode = '22023';
  end if;
  if exists (select 1 from public.profiles p where p.username = wanted and p.id <> uid) then
    raise exception 'Ese nombre ya está en uso.' using errcode = '23505';
  end if;
  perform karmany_private.rate_limit(uid, 'change_username', 5, interval '1 day');
  update public.profiles set username = wanted where id = uid;
  return wanted;
end;
$$;

-- ---------------------------------------------------------------------------
-- Reportes de jugadores (solo entre quienes compartieron sala)
-- ---------------------------------------------------------------------------
create table karmany_private.player_reports (
  id bigserial primary key,
  reporter uuid not null references public.profiles (id) on delete cascade,
  reported uuid not null references public.profiles (id) on delete cascade,
  room_id uuid references public.rooms (id) on delete set null,
  reason text not null check (char_length(reason) between 3 and 300),
  created_at timestamptz not null default now(),
  unique (reporter, reported, room_id)
);
alter table karmany_private.player_reports enable row level security;

create function public.report_player(p_user uuid, p_room uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
begin
  if p_user is null or p_user = uid then
    raise exception 'No puedes reportarte a ti mismo.' using errcode = '22023';
  end if;
  if char_length(trim(coalesce(p_reason, ''))) < 3 or char_length(p_reason) > 300 then
    raise exception 'Describe el motivo (de 3 a 300 caracteres).' using errcode = '22023';
  end if;
  if not exists (select 1 from public.room_members a join public.room_members b on b.room_id = a.room_id
                 where a.room_id = p_room and a.user_id = uid and b.user_id = p_user) then
    raise exception 'Solo puedes reportar a jugadores de tus salas.' using errcode = '42501';
  end if;
  perform karmany_private.rate_limit(uid, 'report_player', 10, interval '1 day');
  insert into karmany_private.player_reports (reporter, reported, room_id, reason)
  values (uid, p_user, p_room, trim(p_reason))
  on conflict (reporter, reported, room_id) do update set reason = excluded.reason, created_at = now();
end;
$$;

-- ---------------------------------------------------------------------------
-- Borrar la propia cuenta
-- ---------------------------------------------------------------------------
-- No se permite con una partida en juego. Las salas que anfitrionaba y tienen
-- otros jugadores pasan a otro miembro para no borrar su historial.
create function public.delete_my_account() returns void
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
begin
  if exists (select 1 from public.room_members m join public.rooms r on r.id = m.room_id
             where m.user_id = uid and r.status = 'playing') then
    raise exception 'Termina o abandona tu partida en juego antes de borrar la cuenta.' using errcode = '55000';
  end if;
  update public.rooms r set host_id = (
      select m.user_id from public.room_members m where m.room_id = r.id and m.user_id <> uid order by m.seat limit 1)
  where r.host_id = uid
    and exists (select 1 from public.room_members m where m.room_id = r.id and m.user_id <> uid);
  delete from public.rooms r where r.host_id = uid;
  delete from auth.users where id = uid;
end;
$$;

-- ---------------------------------------------------------------------------
-- Límites en crear sala y unirse (versión M5 de las funciones de M3)
-- ---------------------------------------------------------------------------
create or replace function public.create_room(p_max_humans int, p_is_public boolean default true)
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
  perform karmany_private.rate_limit(uid, 'create_room', 10, interval '1 hour');
  perform karmany_private.purge_expired();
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

-- Un código inexistente devuelve una fila vacía (no un error) para que el
-- intento quede contado: 30 intentos cada 10 minutos frenan la adivinación.
create or replace function public.join_room(p_code text) returns public.rooms
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := karmany_private.require_user();
  target public.rooms;
  free_seat text;
begin
  perform karmany_private.rate_limit(uid, 'join_room', 30, interval '10 minutes');
  select * into target from public.rooms r where r.code = upper(trim(p_code)) for update;
  if not found then
    return null;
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

-- ---------------------------------------------------------------------------
-- Permisos
-- ---------------------------------------------------------------------------
revoke all on function karmany_private.rate_limit(uuid, text, int, interval), karmany_private.purge_expired(),
  karmany_private.name_allowed(text), karmany_private.check_username() from public, anon, authenticated;
revoke all on function public.change_username(text), public.report_player(uuid, uuid, text), public.delete_my_account() from public, anon;
grant execute on function public.change_username(text), public.report_player(uuid, uuid, text), public.delete_my_account() to authenticated;
