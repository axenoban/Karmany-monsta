-- Tests M3.1: flujos de sala y abusos. Ejecutar con psql -v ON_ERROR_STOP=1.
\set QUIET on
create function public.t_assert(ok boolean, msg text) returns void language plpgsql as $$
begin
  if ok is not true then raise exception 'FALLO: %', msg; end if;
end $$;
create function public.t_expect_error(stmt text, msg text) returns void language plpgsql as $$
begin
  execute stmt;
  raise exception 'FALLO (se esperaba error): %', msg;
exception when others then
  if sqlerrm like 'FALLO (se esperaba error)%' then raise; end if;
end $$;
grant execute on function public.t_assert(boolean, text), public.t_expect_error(text, text) to anon, authenticated, service_role;

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-00000000000a', 'alice@test', '{"username":"Alice"}'),
  ('00000000-0000-0000-0000-00000000000b', 'bob@test', '{"username":"Bob"}'),
  ('00000000-0000-0000-0000-00000000000c', 'carol@test', '{"username":"Carol"}'),
  ('00000000-0000-0000-0000-00000000000d', 'dave@test', '{"username":"Da ve!"}'),
  ('00000000-0000-0000-0000-00000000000e', 'eve@test', '{"username":"Alice"}');
select t_assert((select count(*) from public.profiles) = 5, 'cada usuario tiene perfil');
select t_assert((select username from public.profiles where id = '00000000-0000-0000-0000-00000000000d') = 'Dave', 'nombre saneado');
select t_assert((select username from public.profiles where id = '00000000-0000-0000-0000-00000000000e') like 'Alice\_%', 'nombre repetido recibe sufijo');

-- Alice crea una sala de 3 humanos.
set role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000a"}', false) \gset
select id as room, code as rcode from public.create_room(3, true) \gset
select t_assert((select seat from public.room_members where room_id = :'room') = 'player_1', 'el anfitrión ocupa player_1');
select t_expect_error('select public.create_room(2, true)', 'no puede tener dos salas activas');
select t_expect_error('select public.create_room(5, true)', 'máximo 4 humanos');

-- Bob y Carol se unen; Dave encuentra la sala llena.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', false) \gset
select public.join_room(lower(:'rcode')) \gset
select t_assert((select seat from public.room_members where room_id = :'room' and user_id = auth.uid()) = 'player_2', 'Bob recibe player_2');
select t_assert((select count(*) from public.room_members where room_id = :'room') = 2, 'Bob ve a los miembros de su sala');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000c"}', false) \gset
select public.join_room(:'rcode') \gset
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000d"}', false) \gset
select t_expect_error(format('select public.join_room(%L)', :'rcode'), 'sala llena');
-- M5: un código inexistente no une y devuelve fila vacía (el intento cuenta para el límite).
select t_assert((select id from public.join_room('ZZZZZZ')) is null, 'código inexistente');

-- Eve (fuera de la sala) ve la sala pública pero no sus miembros.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000e"}', false) \gset
select t_assert((select count(*) from public.rooms where id = :'room') = 1, 'sala pública visible');
select t_assert((select count(*) from public.room_members where room_id = :'room') = 0, 'miembros ocultos a no miembros');
select t_assert((select count(*) from public.list_open_rooms() where id = :'room' and members = 3) = 1, 'lista de salas abiertas');

-- Escrituras directas bloqueadas.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', false) \gset
select t_expect_error(format('update public.rooms set status = %L where id = %L', 'playing', :'room'), 'no se puede cambiar la sala directamente');
select t_expect_error(format('insert into public.room_members (room_id, user_id, seat) values (%L, %L, %L)', :'room', '00000000-0000-0000-0000-00000000000e', 'player_4'), 'no se puede insertar miembros');
select t_expect_error('select * from karmany_private.seat_secrets', 'códigos privados ilegibles');
select t_expect_error('select * from karmany_private.app_config', 'configuración privada ilegible');
select t_expect_error(format('select public.start_room(%L)', :'room'), 'solo el anfitrión inicia');
select t_expect_error(format('select public.server_get_room(%L)', :'room'), 'función de servidor prohibida a clientes');

-- Inicio: requiere que todos estén listos.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000a"}', false) \gset
select t_expect_error(format('select public.start_room(%L)', :'room'), 'no se inicia sin todos listos');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', false) \gset
select public.set_ready(:'room', true) \gset
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000c"}', false) \gset
select public.set_ready(:'room', true) \gset
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000a"}', false) \gset
select status as started_status, match_seed as seed from public.start_room(:'room') \gset
select t_assert(:'started_status' = 'playing' and :'seed'::bigint > 0, 'sala en juego con seed positiva');

-- Cada jugador obtiene solo su código.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', false) \gset
select seat as bob_seat, code as bob_code from public.get_my_seat_ticket(:'room') \gset
select t_assert(:'bob_seat' = 'player_2' and length(:'bob_code') = 6, 'Bob recibe su asiento y código');
select t_assert((select count(*) from public.get_my_seat_ticket(:'room')) = 1, 'un único ticket por jugador');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000e"}', false) \gset
select t_assert((select count(*) from public.get_my_seat_ticket(:'room')) = 0, 'no miembro sin ticket');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000d"}', false) \gset
select t_expect_error(format('select public.join_room(%L)', :'rcode'), 'no se entra a una sala en juego');

-- El servidor (service_role) carga la sala y registra el resultado.
reset role;
set role service_role;
select t_assert(jsonb_array_length(public.server_get_room(:'room') -> 'seats') = 3, 'el servidor ve los 3 asientos');
select t_assert((public.server_get_room(:'room') -> 'seats' -> 1 ->> 'code') = :'bob_code', 'el código del servidor coincide con el ticket');
select public.server_finish_room(:'room', '[{"player_id":"player_2","rank":1}]'::jsonb) \gset
reset role;
set role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', false) \gset
select t_assert((select status from public.rooms where id = :'room') = 'finished', 'sala terminada');
select t_assert((select count(*) from public.match_results where room_id = :'room') = 1, 'miembro ve el resultado');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000e"}', false) \gset
select t_assert((select count(*) from public.match_results where room_id = :'room') = 0, 'no miembro no ve el resultado');

-- Salir: un invitado sale; si sale el anfitrión, la sala se cierra.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000d"}', false) \gset
select id as room2, code as rcode2 from public.create_room(2, false) \gset
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000e"}', false) \gset
select t_assert((select count(*) from public.rooms where id = :'room2') = 0, 'sala privada invisible a no miembros');
select public.join_room(:'rcode2') \gset
select public.leave_room(:'room2') \gset
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000d"}', false) \gset
select t_assert((select count(*) from public.room_members where room_id = :'room2') = 1, 'el invitado salió');
select public.leave_room(:'room2') \gset
select t_assert((select status from public.rooms where id = :'room2') = 'closed', 'sala cerrada al salir el anfitrión');

-- Perfil: solo el propio nombre.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', false) \gset
-- M5: el nombre se cambia solo con change_username; la tabla no admite escrituras directas.
select public.change_username('Bobby') \gset
select t_expect_error(format('update public.profiles set username = %L where id = %L', 'Hacker', '00000000-0000-0000-0000-00000000000a'), 'perfil ajeno no editable');
select t_assert((select username from public.profiles where id = '00000000-0000-0000-0000-00000000000a') = 'Alice', 'no se edita el perfil ajeno');
select t_assert((select username from public.profiles where id = auth.uid()) = 'Bobby', 'se edita el propio');

-- Anónimo: nada.
reset role;
set role anon;
select t_expect_error('select public.create_room(2, true)', 'anónimo no crea salas');
select t_expect_error('select * from public.rooms', 'anónimo no lee salas');
reset role;
\echo 'M3.1 SQL OK - salas, asientos, códigos privados, RLS y funciones de servidor verificados.'

-- Secreto del servidor (segunda migración).
insert into karmany_private.server_secrets (secret_sha256)
values (encode(extensions.digest('secreto-de-prueba-del-servidor-0123456789abcdef', 'sha256'), 'hex'));
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000a"}', false) \gset
set role authenticated;
select id as room3, code as rcode3 from public.create_room(1, true) \gset
select public.start_room(:'room3') \gset
reset role;
set role anon;
select set_config('request.jwt.claims', '', false) \gset
select t_expect_error(format('select public.server_get_room_with_secret(%L, %L)', :'room3', 'secreto-incorrecto-secreto-incorrecto-xx'), 'secreto incorrecto rechazado');
select t_expect_error(format('select public.server_get_room_with_secret(%L, NULL)', :'room3'), 'sin secreto rechazado');
select t_assert(jsonb_array_length(public.server_get_room_with_secret(:'room3', 'secreto-de-prueba-del-servidor-0123456789abcdef') -> 'seats') = 1, 'secreto correcto carga la sala');
select public.server_finish_room_with_secret(:'room3', '[]'::jsonb, 'secreto-de-prueba-del-servidor-0123456789abcdef') \gset
select t_expect_error('select * from karmany_private.server_secrets', 'huella del secreto ilegible');
reset role;
select t_assert((select status from public.rooms where id = :'room3') = 'finished', 'el servidor con secreto registra el resultado');
\echo 'M3.1 SQL OK - secreto del servidor verificado (incorrecto, ausente y correcto).'

-- M4: registro en la base e historial.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', false) \gset
set role authenticated;
select id as room4, code as rcode4 from public.create_room(1, true) \gset
select public.start_room(:'room4') \gset
select t_expect_error(format('select public.server_save_record_with_secret(%L, %L::jsonb, %L)', :'room4', '{"a":1}', 'secreto-de-prueba-del-servidor-0123456789abcdef'), 'un jugador no guarda registros');
reset role;
set role anon;
select set_config('request.jwt.claims', '', false) \gset
select t_expect_error(format('select public.server_save_record_with_secret(%L, %L::jsonb, %L)', :'room4', '{"a":1}', 'secreto-incorrecto-secreto-incorrecto-xx'), 'registro con secreto incorrecto');
select public.server_save_record_with_secret(:'room4', '{"commands":[1,2]}'::jsonb, 'secreto-de-prueba-del-servidor-0123456789abcdef') \gset
select public.server_save_record_with_secret(:'room4', '{"commands":[1,2,3]}'::jsonb, 'secreto-de-prueba-del-servidor-0123456789abcdef') \gset
select t_assert(jsonb_array_length(public.server_get_room_with_secret(:'room4', 'secreto-de-prueba-del-servidor-0123456789abcdef') -> 'record' -> 'commands') = 3, 'la carga de sala devuelve el último registro');
select public.server_finish_room_with_secret(:'room4', '[{"player_id":"player_1","rank":1,"legacy_points":12},{"player_id":"player_2","rank":2,"legacy_points":5}]'::jsonb, 'secreto-de-prueba-del-servidor-0123456789abcdef') \gset
select t_expect_error(format('select public.server_save_record_with_secret(%L, %L::jsonb, %L)', :'room4', '{"a":1}', 'secreto-de-prueba-del-servidor-0123456789abcdef'), 'no se guarda registro de una sala terminada');
reset role;
set role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', false) \gset
select t_assert((select count(*) from public.my_match_history() where room_id = :'room4' and won and legacy_points = 12) = 1, 'Bob ve su victoria con sus PL en el historial');
select t_assert((select count(*) from public.my_match_history() where room_id = :'room') = 1, 'Bob ve también la partida anterior');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000e"}', false) \gset
select t_assert((select count(*) from public.my_match_history()) = 0, 'Eve no ve partidas ajenas en su historial');
select t_expect_error('select * from karmany_private.match_records', 'registros privados ilegibles');
reset role;
-- Cuentas de Google: nombre tomado de la cuenta, sin símbolos; único.
insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000f1', 'g1@example.com', '{"name":"Ana María","full_name":"Ana María"}'),
  ('00000000-0000-0000-0000-0000000000f2', 'g2@example.com', '{"full_name":"Ana María"}'),
  ('00000000-0000-0000-0000-0000000000f3', 'g3@example.com', '{"name":"Lú"}');
select t_assert((select username from public.profiles where id = '00000000-0000-0000-0000-0000000000f1') = 'AnaMara', 'nombre de Google sin símbolos');
select t_assert((select username from public.profiles where id = '00000000-0000-0000-0000-0000000000f2') like 'AnaMara\_%', 'nombre de Google repetido recibe sufijo');
select t_assert((select username from public.profiles where id = '00000000-0000-0000-0000-0000000000f3') like 'jugador%', 'nombre de Google demasiado corto usa jugador');
\echo 'M4 SQL OK - registro de partida en la base e historial por jugador verificados.'

-- M5: límites, nombres, reportes, borrado de cuenta y retención.
insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-000000000051', 'm1@test', '{"username":"Mara"}'),
  ('00000000-0000-0000-0000-000000000052', 'm2@test', '{"username":"Nico"}'),
  ('00000000-0000-0000-0000-000000000053', 'm3@test', '{"username":"xX_PuT4_Xx"}'),
  ('00000000-0000-0000-0000-000000000054', 'm4@test', '{"username":"Otto"}');
select t_assert((select username from public.profiles where id = '00000000-0000-0000-0000-000000000053') like 'jugador%', 'nombre ofensivo al alta usa jugador');
set role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000051"}', false) \gset
select t_expect_error('select public.change_username(''shit_lord'')', 'nombre prohibido');
select t_expect_error('select public.change_username(''Fuck3r'')', 'nombre prohibido con mayúsculas y números');
select t_expect_error('select public.change_username(''Bobby'')', 'nombre en uso');
select t_expect_error('select public.change_username(''a b'')', 'formato inválido');
select t_assert(public.change_username('Marita') = 'Marita', 'cambio de nombre válido');
select public.change_username('Mara2') \gset
select public.change_username('Mara3') \gset
select public.change_username('Mara4') \gset
select public.change_username('Mara5') \gset
select t_expect_error('select public.change_username(''Mara6'')', 'límite de cambios de nombre');
-- Adivinar códigos: 30 intentos cada 10 minutos.
select count(*) from generate_series(1, 30) g, lateral public.join_room('QQQQQ' || (g % 10)::text) j \gset
select t_expect_error('select public.join_room(''QQQQQQ'')', 'límite de intentos de unirse');
-- Crear salas: 10 por hora.
do $$ begin for i in 1..10 loop perform public.create_room(1, false); perform public.leave_room((select r.id from public.rooms r where r.host_id = auth.uid() and r.status = 'lobby')); end loop; end $$;
select t_expect_error('select public.create_room(1, false)', 'límite de salas por hora');
-- Reportes: solo a jugadores con quienes compartiste sala.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000052"}', false) \gset
select id as room5, code as rcode5 from public.create_room(2, true) \gset
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000054"}', false) \gset
select public.join_room(:'rcode5') \gset
select public.report_player('00000000-0000-0000-0000-000000000052', :'room5', 'Insultos en el nombre') \gset
select t_expect_error(format('select public.report_player(%L, %L, %L)', '00000000-0000-0000-0000-000000000051', :'room5', 'sin sala común'), 'reporte sin sala compartida');
select t_expect_error(format('select public.report_player(%L, %L, %L)', '00000000-0000-0000-0000-000000000054', :'room5', 'yo mismo'), 'auto reporte');
select t_expect_error('select * from karmany_private.player_reports', 'reportes privados');
-- Borrar cuenta: Nico (anfitrión con Otto en la sala) borra; la sala pasa a Otto.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000052"}', false) \gset
select public.delete_my_account() \gset
reset role;
select t_assert(not exists (select 1 from auth.users where id = '00000000-0000-0000-0000-000000000052'), 'cuenta borrada');
select t_assert(not exists (select 1 from public.profiles where id = '00000000-0000-0000-0000-000000000052'), 'perfil borrado');
select t_assert((select host_id from public.rooms where id = :'room5') = '00000000-0000-0000-0000-000000000054', 'la sala pasa a otro miembro');
select t_assert((select count(*) from karmany_private.player_reports where reported = '00000000-0000-0000-0000-000000000052') = 0, 'reportes del borrado eliminados');
-- No se borra con partida en juego.
set role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000054"}', false) \gset
select public.start_room(:'room5') \gset
select t_expect_error('select public.delete_my_account()', 'no se borra con partida en juego');
reset role;
-- Retención: registros de más de 90 días se purgan; el resultado queda.
update karmany_private.match_records set updated_at = now() - interval '91 days' where room_id = :'room4';
select karmany_private.purge_expired() \gset
select t_assert(not exists (select 1 from karmany_private.match_records where room_id = :'room4'), 'registro de más de 90 días purgado');
select t_assert(exists (select 1 from public.match_results where room_id = :'room4'), 'el resultado se conserva tras la purga');
set role anon;
select t_expect_error('select public.delete_my_account()', 'anónimo no borra cuentas');
select t_expect_error('select public.change_username(''Anon'')', 'anónimo no cambia nombres');
reset role;
\echo 'M5 SQL OK - límites, filtro de nombres, reportes, borrado de cuenta y retención de 90 días verificados.'
