# M0 — Base remota

> Estado: **READY_FOR_VALIDATION**, pendiente de «prueba correcta».
> Rama: `feature/m0-remote-base`, creada desde `origin/dev/karmany-core` = `a92e7e6`.
> Motor: Godot `4.7.1.stable.official.a13da4feb` (Linux headless; Web con Compatibility/WebGL 2).
> Contexto: primer bloque del camino hacia partidas en línea (M0–M6) aprobado por el propietario: Web + Windows, partidas en vivo con temporizador, cuentas email + Google, Supabase.

## 1. Objetivo y alcance

Poder probar cada cambio en remoto, sin el PC de Axe: tests automáticos en cada push, builds Web y Windows descargables, prueba de humo en navegador con capturas y una URL jugable. Además, que el jugador vea el HUD F46 aprobado en el flujo real del menú (antes solo existía en su escena de prototipo).

No cambia reglas, balance, contenido ni la autoridad de `KarmanyFullMatchSession`.

## 2. Cambios

| Archivo | Cambio |
|---|---|
| `scripts/ui/phase_46_alpha_hud_controller.gd` | El puente F38/F41 puede inyectarse con `attach_to_bridge()`; si no se inyecta, se busca el hijo `Phase38FullMatchPrototype` como antes (la escena F46 no cambia). |
| `scenes/app/shell_match_hud.tscn` | Controlador F46 con compuerta visual + presenters de feedback y contexto, sin una segunda escena F38. |
| `scripts/app/main.gd` | Al entrar en PLAYING monta el HUD F46 (diferido al cierre del frame) como hijo de la raíz de partida; comparte su teardown. `get_active_match_hud()`. |
| `scripts/board/map_41_tile_pools.gd`, `scripts/content/phase_37_alpha_content_catalog.gd` | `ResourceLoader.list_directory()` en lugar de `DirAccess`: en builds exportadas los `.tres` quedan como `.remap` y el listado salía vacío (la partida no podía crearse fuera del editor). |
| `export_presets.cfg` | Presets «Web» (sin hilos, no exige cabeceras COOP/COEP) y «Windows Desktop» x86_64 con PCK embebido. Excluye `tests/*`. La web usa Compatibility por defecto de Godot; escritorio sigue en Forward+. |
| `tools/ci/run_tests.sh` | Ejecuta todas las escenas de `tests/` y clasifica PASS/FAIL/TIMEOUT/NO_MARKER (ver criterio en el script). |
| `tools/ci/known_failures.txt`, `tools/ci/excluded_scenes.txt` | Fallos preexistentes documentados y escenas manuales. |
| `tools/ci/web_smoke.cjs` | Chromium: menú → setup → PLAYING con clics reales; falla con cualquier `ERROR` en consola o si no aparece `FASE 46 HUD READY`. |
| `.github/workflows/ci.yml` | Jobs: tests headless, builds + humo web (artefactos `karmany-web`, `karmany-windows`, `smoke-screenshots`, `test-logs`) y publicación en GitHub Pages en cada push. |
| `tests/m0_shell_hud_test.{gd,tscn}` | Nuevo test del shell con HUD F46. |

## 3. Evidencia reproducida

- **Línea base** en `a92e7e6` (89 escenas, `--quit-after 3600`): 89 exit 0, pero 7 no son PASS por su propio diagnóstico: 6 fallos reales preexistentes y la sonda manual F42. El runner (`--quit-after 600`) reproduce exactamente la misma clasificación en 1 min 36 s.
- **Tras M0:** 89 escenas (88 previas sin la sonda + `m0_shell_hud_test`) → **83 PASS · 6 preexistentes documentados · 0 nuevos**. Las escenas F42 y F46 siguen pasando con el controlador modificado.
- **`m0_shell_hud_test`**: un único controlador F46 en PLAYING, ligado al puente F41 y a la FullMatchSession autoritativa; controles Alpha ocultos; seis paneles dentro del viewport y sin solapes a 1152×648, 1280×720 y 1920×1080; RESULT=FINISHED; HUD liberado al volver al menú. Control negativo: el mismo test sobre `a92e7e6` no llega a ejecutarse (API inexistente) y agota el tiempo.
- **Exportación:** Web (`index.wasm` 39,5 MB, `index.pck` 1,3 MB) y Windows (`KarmanyMonsta.exe` 110 MB) sin errores. Antes del cambio de cargador, la web mostraba `FASE 32 ERROR: Pool N1 sin recursos .tres` y no creaba la partida; después, el navegador recorre menú → setup → PLAYING con HUD F46 y sin errores.
- **No verificado aquí:** ejecutar el `.exe` en Windows (no hay Windows en este entorno). Debe probarlo Axe con el artefacto `karmany-windows`.

## 4. Fallos preexistentes detectados (no introducidos por M0)

| Escena | Observación | Bloque |
|---|---|---|
| `phase_25_ai_system_test` | La IA obtiene un valor distinto según el contenido de una loseta **oculta**: la evaluación IA usa información privada. Relevante para el juego en línea. | M1 |
| `phase_36_responsive_layout_test` | Espera viewport 1280×720 y headless reporta 1152×648; sin override de `content_scale` (el test F46 sí lo tiene). | M0 seguimiento / F51 |
| `phase_43_1_tiles_*` (4) | Esperan losetas marcadas `pending_f44`; F44 automatizó después ese contenido. Expectativa histórica superada. | F48 |

No se modificaron sus asserts. El job de tests falla ante cualquier fallo nuevo y también si uno de estos empieza a pasar, para que la lista se mantenga exacta.

## 4.1 Corrección tras la prueba de Axe en Windows (2026-11-29)

**Reporte:** la build de Windows crea la partida y P1 juega unas acciones, pero la partida se queda esperando a un jugador IA.

**Causa (preexistente en F38, destapada al usar ese flujo en el juego real):** el conductor de IA de `KarmanyPhase38FullMatchBridge` espera la presentación de cada turno con `wait_for_presentation_idle()`, limitada a 360 *frames*. A 144–400 fps ese límite dura menos que la animación de un turno IA; la espera devuelve `false`, el conductor lo interpreta como fin y sale. El siguiente turno IA ya no tiene quien lo ejecute (`_on_turn_started` lo había descartado porque el conductor seguía ocupado).

**Reproducción:** `m0_shell_ai_turns_test` juega 3 partidas en el shell real: P1 pulsa la primera opción del HUD F46 y la IA avanza en tiempo real a 400 fps. Sin la corrección se detiene en R1 con `activo=player_3 ai_busy=false` tras `PLAYER_2: Explorar (0, 2)`; a 60 fps o acelerado no aparece.

**Corrección:** `KarmanyPhase35FourPlayerVisualBridge.wait_until_presentation_idle()` espera hasta que la presentación termina y solo devuelve `false` si la partida se destruye. Los tres puntos de F38 que abortaban (conductor IA, autopartida visual y reconciliación visual) la usan. No se alarga ningún tiempo ni se añade watchdog: se elimina un límite que dependía de los fps. `wait_for_presentation_idle()` se conserva para F36.

**Resultado:** las 3 partidas llegan a RESULT (8 rondas, 16 decisiones de P1 cada una). Suite: 90 escenas · 84 PASS · 6 preexistentes · 0 nuevos. El runner ya no aplica `--quit-after` a los tests que se cierran solos.

## 5. Acciones del propietario

1. **Activar GitHub Pages:** *Settings → Pages → Build and deployment → Source: GitHub Actions*.
2. **Permitir despliegues desde ramas de trabajo:** *Settings → Environments → github-pages → Deployment branches*: añadir `dev/karmany-core` y `feature/*` (por defecto solo `main`).
3. Probar el `.exe` del artefacto `karmany-windows` y la URL de Pages; dar «prueba correcta» o reportar.
4. Sigue pendiente el dato del viewport de Axe de F47.1 (tamaño de ventana y modo incrustado/separado).

## 6. Siguiente bloque

M1 · Núcleo multijugador: F47-A (estado completo, validado y atómico), cualquier asiento humano o IA, vista privada por asiento (incluida la corrección de la IA que lee información oculta) y registro de comandos.
