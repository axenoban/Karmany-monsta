#!/usr/bin/env bash
# Pila local equivalente a la API de datos de Supabase para pruebas:
# PostgreSQL + migraciones reales + PostgREST con JWT de prueba.
# No incluye Supabase Auth (GoTrue): los tests firman sus propios JWT.
#
# Uso: tools/dev/local_supabase.sh <conexión psql> <puerto REST> <url servidor partida> <binario postgrest>
#   p. ej. tools/dev/local_supabase.sh "host=/tmp port=54329 user=postgres" 54330 ws://127.0.0.1:18930 ./postgrest
# Imprime las variables KARMANY_LOCAL_* para los tests de Godot.
set -euo pipefail
CONN="${1:?conexión psql}"
REST_PORT="${2:-54330}"
GAME_URL="${3:-ws://127.0.0.1:18930}"
POSTGREST="${4:-postgrest}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DB=karmany_local
SECRET="karmany-local-test-secret-0123456789-abcdef"
SERVER_SECRET="karmany-local-server-secret-0123456789-abcdef-0123"
WORK="${KARMANY_LOCAL_WORK:-/var/tmp/karmany_local_supabase}"
mkdir -p "$WORK"

pkill -f "postgrest $WORK/postgrest.conf" 2>/dev/null || true
sleep 0.5
psql "$CONN dbname=postgres" -qc "drop database if exists $DB with (force)" >/dev/null
psql "$CONN dbname=postgres" -qc "create database $DB" >/dev/null
psql "$CONN dbname=$DB" -v ON_ERROR_STOP=1 -q <<'SQL'
do $$ begin
  if not exists (select 1 from pg_roles where rolname = 'anon') then create role anon nologin; end if;
  if not exists (select 1 from pg_roles where rolname = 'authenticated') then create role authenticated nologin; end if;
  if not exists (select 1 from pg_roles where rolname = 'service_role') then create role service_role nologin bypassrls; end if;
  if not exists (select 1 from pg_roles where rolname = 'authenticator') then create role authenticator login noinherit; end if;
end $$;
grant anon, authenticated, service_role to authenticator;
SQL
grep -v '^create role' "$ROOT/supabase/tests/local_supabase_stub.sql" | psql "$CONN dbname=$DB" -v ON_ERROR_STOP=1 -q
for f in "$ROOT"/supabase/migrations/*.sql; do psql "$CONN dbname=$DB" -v ON_ERROR_STOP=1 -q -f "$f"; done
psql "$CONN dbname=$DB" -v ON_ERROR_STOP=1 -q <<SQL
update karmany_private.app_config set value = '$GAME_URL' where key = 'game_server_url';
insert into karmany_private.server_secrets (secret_sha256)
values (encode(extensions.digest('$SERVER_SECRET', 'sha256'), 'hex'));
insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000a1', 'alice@local', '{"username":"Alice"}'),
  ('00000000-0000-0000-0000-0000000000b2', 'bob@local', '{"username":"Bob"}'),
  ('00000000-0000-0000-0000-0000000000c3', 'carol@local', '{"username":"Carol"}'),
  ('00000000-0000-0000-0000-0000000000d4', 'dana@local', '{"username":"Dana"}');
notify pgrst, 'reload schema';
SQL
SOCK=$(echo "$CONN" | sed -n 's/.*host=\([^ ]*\).*/\1/p')
PGPORT=$(echo "$CONN" | sed -n 's/.*port=\([0-9]*\).*/\1/p')
cat > "$WORK/postgrest.conf" <<CONF
db-uri = "postgres://authenticator@/$DB?host=$SOCK&port=$PGPORT"
db-schemas = "public"
db-anon-role = "anon"
jwt-secret = "$SECRET"
server-port = $REST_PORT
server-host = "127.0.0.1"
CONF
nohup "$POSTGREST" "$WORK/postgrest.conf" > "$WORK/postgrest.log" 2>&1 &
# Lista cuando la raíz (OpenAPI) responde 200: el esquema ya está en caché.
ready=0
for _ in $(seq 1 100); do
  if [ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$REST_PORT/")" = "200" ]; then ready=1; break; fi
  sleep 0.2
done
[ "$ready" = 1 ] || { cat "$WORK/postgrest.log"; exit 1; }
echo "KARMANY_LOCAL_REST=http://127.0.0.1:$REST_PORT"
echo "KARMANY_LOCAL_JWT_SECRET=$SECRET"
echo "KARMANY_LOCAL_SERVER_SECRET=$SERVER_SECRET"
