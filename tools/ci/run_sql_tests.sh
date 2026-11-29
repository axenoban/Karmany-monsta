#!/usr/bin/env bash
# Aplica las migraciones de supabase/ sobre un PostgreSQL limpio con el
# sustituto local de Supabase y ejecuta los tests SQL.
# Uso: tools/ci/run_sql_tests.sh "<cadena de conexión psql al servidor>"
set -euo pipefail
CONN="${1:?conexión psql, p. ej. 'host=/tmp port=54329 user=postgres'}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DB="karmany_m3_test_$$"
psql "$CONN dbname=postgres" -qc "create database $DB" >/dev/null
trap 'psql "$CONN dbname=postgres" -qc "drop database if exists $DB" >/dev/null' EXIT
# Los roles son globales del servidor: se crean solo si faltan.
psql "$CONN dbname=$DB" -v ON_ERROR_STOP=1 -q <<'SQL'
do $$ begin
  if not exists (select 1 from pg_roles where rolname = 'anon') then create role anon nologin; end if;
  if not exists (select 1 from pg_roles where rolname = 'authenticated') then create role authenticated nologin; end if;
  if not exists (select 1 from pg_roles where rolname = 'service_role') then create role service_role nologin bypassrls; end if;
end $$;
SQL
grep -v '^create role' "$ROOT/supabase/tests/local_supabase_stub.sql" | psql "$CONN dbname=$DB" -v ON_ERROR_STOP=1 -q
for f in "$ROOT"/supabase/migrations/*.sql; do
  psql "$CONN dbname=$DB" -v ON_ERROR_STOP=1 -q -f "$f"
done
for f in "$ROOT"/supabase/tests/*_test.sql; do
  # -o descarta los resultados de las consultas; \echo sigue mostrándose.
  psql "$CONN dbname=$DB" -v ON_ERROR_STOP=1 -q -o /dev/null -f "$f"
done
