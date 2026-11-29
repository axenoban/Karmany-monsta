-- M3 · Secreto propio del servidor de partidas (mínimo privilegio).
-- En lugar de la clave de servicio de Supabase, el servidor presenta un
-- secreto aleatorio de 256 bits. La base solo guarda su huella SHA-256 y el
-- secreto solo permite cargar salas en juego y registrar su resultado.

create table karmany_private.server_secrets (
  id smallint primary key default 1 check (id = 1),
  secret_sha256 text not null check (secret_sha256 ~ '^[0-9a-f]{64}$'),
  updated_at timestamptz not null default now()
);
alter table karmany_private.server_secrets enable row level security;

create function karmany_private.check_server_secret(p_secret text) returns void
language plpgsql stable security definer set search_path = '' as $$
begin
  if p_secret is null or length(p_secret) < 32 or not exists (
    select 1 from karmany_private.server_secrets s
    where s.secret_sha256 = encode(extensions.digest(p_secret, 'sha256'), 'hex')
  ) then
    raise exception 'Servidor no autorizado.' using errcode = '42501';
  end if;
end;
$$;

create function public.server_get_room_with_secret(p_room uuid, p_secret text) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
begin
  perform karmany_private.check_server_secret(p_secret);
  return public.server_get_room(p_room);
end;
$$;

create function public.server_finish_room_with_secret(p_room uuid, p_ranking jsonb, p_secret text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform karmany_private.check_server_secret(p_secret);
  perform public.server_finish_room(p_room, p_ranking);
end;
$$;

revoke all on function karmany_private.check_server_secret(text) from public, anon, authenticated;
revoke all on function public.server_get_room_with_secret(uuid, text), public.server_finish_room_with_secret(uuid, jsonb, text) from public, authenticated;
grant execute on function public.server_get_room_with_secret(uuid, text), public.server_finish_room_with_secret(uuid, jsonb, text) to anon, service_role;
