#!/usr/bin/env bash
# Ejecuta las escenas de tests Godot en modo headless y clasifica cada una.
#
# Criterio PASS (los tests históricos no siempre llaman quit(), por eso el
# código de salida por sí solo no basta):
#   1. exit code 0 y sin timeout;
#   2. stdout contiene un marcador "OK" del propio test;
#   3. stderr sin "SCRIPT ERROR"/"Parse Error" ni líneas "ERROR:", salvo el
#      diagnóstico de lifecycle "resources still in use at exit", que se
#      registra como métrica (deuda F47-C), no como fallo funcional.
#
# Los fallos preexistentes documentados en tools/ci/known_failures.txt se
# informan aparte: no rompen el job, pero si uno empieza a pasar el job falla
# para obligar a retirarlo de la lista (la lista nunca oculta regresiones).
#
# Uso: tools/ci/run_tests.sh <godot> [salida] [paralelo]
set -uo pipefail

GODOT="${1:?ruta al ejecutable de Godot}"
OUT="${2:-test-results}"
JOBS="${3:-4}"
QUIT_AFTER="${QUIT_AFTER:-600}"
TIMEOUT_S="${TIMEOUT_S:-300}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
KNOWN="$ROOT/tools/ci/known_failures.txt"
EXCLUDED="$ROOT/tools/ci/excluded_scenes.txt"

mkdir -p "$OUT/logs"
: > "$OUT/results.tsv"

list_tests() {
  for f in "$ROOT"/tests/*.tscn; do
    n="$(basename "$f" .tscn)"
    grep -qxF "$n" <(grep -v '^#' "$EXCLUDED" 2>/dev/null | cut -d'|' -f1 | tr -d ' ') && continue
    echo "$n"
  done
}

run_one() {
  local n="$1" start end ex status leaks
  start=$(date +%s)
  # Solo los tests historicos que no llaman quit() reciben --quit-after; los que
  # se cierran solos (partidas completas en tiempo real) no deben cortarse.
  local cap=(--quit-after "$QUIT_AFTER")
  grep -q "get_tree().quit(" "$ROOT/tests/$n.gd" 2>/dev/null && cap=()
  timeout "$TIMEOUT_S" "$GODOT" --headless --path "$ROOT" "res://tests/$n.tscn" \
    "${cap[@]}" >"$OUT/logs/$n.out" 2>"$OUT/logs/$n.err"
  ex=$?
  end=$(date +%s)
  status=PASS
  if [ "$ex" -eq 124 ]; then status=TIMEOUT
  elif [ "$ex" -ne 0 ]; then status=FAIL
  elif grep -qE "SCRIPT ERROR|Parse Error" "$OUT/logs/$n.err"; then status=FAIL
  elif grep -E "^ERROR:" "$OUT/logs/$n.err" | grep -vq "resources still in use at exit"; then status=FAIL
  elif ! grep -qE "(^|[^A-Za-z])OK([^A-Za-z]|$)" "$OUT/logs/$n.out"; then status=NO_MARKER
  fi
  leaks=$(grep -oE "^ERROR: [0-9]+ resources still in use" "$OUT/logs/$n.err" | grep -oE "[0-9]+" || true)
  printf "%s\t%s\t%s\t%ss\t%s\n" "$n" "$status" "$ex" "$((end - start))" "${leaks:-0}" >> "$OUT/results.tsv"
}
export -f run_one
export GODOT OUT QUIT_AFTER TIMEOUT_S ROOT

list_tests | xargs -P "$JOBS" -I{} bash -c 'run_one "$@"' _ {}
sort -o "$OUT/results.tsv" "$OUT/results.tsv"

known() { grep -v '^#' "$KNOWN" 2>/dev/null | cut -d'|' -f1 | tr -d ' ' | grep -qxF "$1"; }
new_fail=0; fixed=0; known_fail=0; pass=0
{
  echo "| Test | Estado | Exit | Duración | Recursos retenidos |"
  echo "|---|---|---|---|---|"
} > "$OUT/summary.md"
while IFS=$'\t' read -r n status ex dur leaks; do
  label="$status"
  if [ "$status" = PASS ]; then
    pass=$((pass + 1))
    if known "$n"; then fixed=$((fixed + 1)); label="PASS (retirar de known_failures)"; fi
  elif known "$n"; then
    known_fail=$((known_fail + 1)); label="$status (preexistente documentado)"
  else
    new_fail=$((new_fail + 1)); label="**$status (NUEVO)**"
  fi
  echo "| $n | $label | $ex | $dur | $leaks |" >> "$OUT/summary.md"
done < "$OUT/results.tsv"
total=$(wc -l < "$OUT/results.tsv")
header="**Tests Godot:** $total escenas · $pass PASS · $known_fail fallos preexistentes documentados · $new_fail fallos nuevos · $fixed preexistentes que ya pasan"
printf "%s\n\n%s\n" "$header" "$(cat "$OUT/summary.md")" > "$OUT/summary.md"
echo "$header"
[ "$new_fail" -eq 0 ] && [ "$fixed" -eq 0 ]
