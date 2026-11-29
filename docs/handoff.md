# Traspaso de trabajo (para Codex, ChatGPT u otra sesión)

Fecha: 2026-11-29. Último baseline de gameplay validado: `868eae2` (M0–M5 integrados con «prueba correcta» del propietario).

## 1. Cómo se trabaja (obligatorio)
1. **Contrato:** leer `AGENTS.md` (contrato del proyecto) y respetarlo. Resumen:
   - Al empezar: `git fetch origin --prune` y verificar el HEAD de `origin/dev/karmany-core`.
   - Crear `feature/<bloque>` desde ese HEAD.
   - Commits semánticos por checkpoint estable, siempre con push a la feature.
   - Nunca force-push, rebase ni reescritura de historia.
   - **No integrar en `dev` sin que el propietario diga «prueba correcta».** No publicar en `main` sin pedirlo.
   - No inventar reglas, contenido, nombres ni balance.
   - `KarmanyFullMatchSession` / `KarmanyMatchAuthority` son la verdad del juego; la UI es solo proyección.
   - No debilitar asserts ni tests. Si un test aprobado cambia por una decisión aprobada, documentarlo.
   - Clasificar los `.uid` de Godot (los scripts nuevos llevan su `.uid`).
   - Ante una decisión de producto o algo irreversible, preguntar con opciones y una recomendada.
2. **Skills:** guías en `.claude/skills/` (Godot Code Generation, Scene Design, Shader, Live Edit). Antes, leer `.claude/skills/README.md`, que explica cómo se subordinan a las reglas del proyecto.
3. **Propietario:** escribe en español y prefiere respuestas breves (a veces desde el móvil). Cada bloque se cierra con:
   - qué incluye;
   - pruebas ejecutadas;
   - cómo probarlo;
   - y la espera de su «prueba correcta».

## 2. Entorno y comandos
- **Motor:** Godot **4.7.1-stable**, GDScript con avisos tratados como error. Trampas conocidas:
  - no inferir tipo desde Variant;
  - `as` tiene precedencia sobre `==`;
  - las lambdas capturan locales por copia;
  - no usar el nombre `rpc` en Nodes (`call_rpc` en el cliente Supabase).
- **Tests headless (como el CI):**
  - Comando: `tools/ci/run_tests.sh <godot>`.
  - Va en paralelo y **sin** las variables `KARMANY_LOCAL_*`.
  - Resultado esperado: 105 escenas, 100 PASS y 5 fallos preexistentes documentados en `tools/ci/known_failures.txt`.
- **Tests SQL:** `tools/ci/run_sql_tests.sh "host=... port=... user=postgres"` (Postgres 16).
- **Tests en línea, en secuencia y sobre una pila recién creada:**
  1. Arrancar la pila local: `tools/dev/local_supabase.sh "<conexión psql>" 54330 ws://127.0.0.1:18930 <binario postgrest>`. Imprime las variables `KARMANY_LOCAL_REST`, `KARMANY_LOCAL_JWT_SECRET` y `KARMANY_LOCAL_SERVER_SECRET`.
  2. Correr `m3_online_e2e_test` y después `m3_online_lobby_ui_test`.
  3. Comparten puerto y base: no correrlos en paralelo.
- **CI** (`.github/workflows/ci.yml`):
  - Jobs: tests, SQL, integración en línea, builds Web/Windows/servidor Linux, Pages y release `server-latest`.
  - El release se publica desde `dev/karmany-core` y `feature/m3*`, `m4*` y `m5*`. **Añadir el patrón de cada bloque nuevo** a esa condición si hace falta desplegar el servidor.
  - `health.yml`: salud cada 6 h, solo activa desde `main`.

## 3. Despliegue actual
- **Web:** https://axenoban.github.io/Karmany-monsta/. GitHub Pages se publica en cada push que pasa el CI.
- **Supabase:**
  - Proyecto `zygilmwrifybfksngrpq` (sa-east-1).
  - Migraciones en `supabase/migrations/`, todas aplicadas hasta `20261129030000_m5_security_ops.sql`.
  - El cliente lleva la clave pública. La clave de servicio **nunca** va en el cliente ni en el repo.
- **Servidor de partidas:**
  - Render gratuito, `wss://karmany-server.onrender.com` (servicio `srv-dc661hl6e07s73cubhs0`).
  - Imagen `deploy/Dockerfile.render`, que descarga el binario del release `server-latest`.
  - Variables: `SUPABASE_URL`, `SUPABASE_ANON_KEY` y `KARMANY_SERVER_SECRET`. El secreto solo vive en Render; en Supabase solo se guarda su SHA-256.
  - Duerme tras 15 min sin uso (~1 min en despertar) y no tiene disco: las partidas se guardan en la base y se restauran desde ahí.
- **Pendiente del propietario** (`docs/m4_online_complete.md`): Site URL/Redirect URLs y Google OAuth en Supabase. Correo propio con Resend: opcional.

## 4. Qué está hecho
Detalle en `docs/roadmap_online.md` y en cada `docs/mN_*.md`.

| Bloque | Contenido |
|---|---|
| M0 | CI, builds y Pages |
| M1 | Núcleo multijugador: asientos, vistas privadas, registro de comandos y restauración por rejuego |
| M2 | Servidor WebSocket, protocolo, reconexión |
| M3 | Cuentas Supabase, lobby, salas, servidor multi-sala |
| M4 | Temporizador (90 s), IA de relevo, registro en la base, historial MIS PARTIDAS, Google OAuth+PKCE |
| M5 | Límites, retención de 90 días, filtro de nombres, reportes, borrar cuenta, registros y salud |

## 5. Qué falta (orden aprobado en `docs/roadmap_online.md`)
1. **UX-1 · Interacción directa con componentes** (siguiente). Ver el plan abajo.
2. **F48 · Cobertura canónica:**
   - Cerrar o justificar los componentes `PARTIAL` y `DATA_ONLY` (14 FULLY, 155 PARTIAL, 36 DATA_ONLY).
   - Bloques de 8–15 componentes con tests por componente.
   - Sin inventar reglas: fuente canónica y catálogo reconciliado.
3. **M6 · Beta cerrada** con jugadores reales.
4. Después: F49–F55 según `docs/roadmap_to_1_0.md`; el arte va en F50 (skill `godot-shader`).

Decisiones del propietario vigentes:
- sin copias de seguridad por ahora;
- el servidor gratuito se deja dormir;
- retención de 90 días;
- filtro de nombres con reporte.

## 6. UX-1 · Inventario completado sobre dev 529f236
Objetivo, pedido del propietario: actuar **sobre los componentes** en lugar de elegir en una lista.
- **Inventario del contrato real.** En preparación, `get_seat_view` entrega candidatos con `karmany_id`, nombre y poder. En juego, el puente del HUD obtiene la decisión del router solo para el asiento autorizado. Cada fila lleva `option_id`, `label` y `detail`. La decisión agrupa las filas con `kind`, `prompt` y `required_count`.

| Decisión | Información que recibe el asiento |
|---|---|
| ACTION | El request interno conoce tipo, destino e índice. El router solo conserva el destino dentro de `detail`. Faltan destino tipado, tipo, vínculo al origen y coste estructurado. Esto afecta losetas, mercado, Equipo, Libro y Karmany según la acción. |
| COMBAT_RESONANCE | Opciones de carta y de pasar. Nombre y texto para mostrar, sin vínculo explícito entre opción y copia de mano. |
| HAND_DISCARD / AETERNA_RESONANCE_DISCARD | Identificadores de opción y cantidad exigida. Falta una referencia a cada carta seleccionable. |
| INSTINCT | Una opción explícita para lanzar el dado. |
| AETERNA_REWARD | Recompensa de Resonancias o Equipo. Hay IDs de reemplazo y bandera a nivel de decisión. La fila de Equipo carece de campo separado de carta o posición de mercado. |
| AETERNA_RESOURCE_DISCARD | Tipo de recurso en el identificador, cantidad disponible por opción y repetición permitida. |

El tablero en red dibuja celdas y ocupantes. La pantalla presenta mano, Equipo, Libro y Karmany como texto y resuelve decisiones con botones de lista y confirmación. La vista incluye el mercado visible con IDs, pero la pantalla no ofrece interacción sobre sus cartas. El nombre, el orden visual y el texto de destino no son contratos de identidad.

**Punto de decisión antes de implementar UI:** autorizar campos opcionales de presentación en la vista por asiento para relacionar opciones legales con componentes visibles (requiere actualizar el servidor), o conservar la vista exacta y reducir el alcance y el criterio de prueba a los componentes inequívocos.
  - Se sigue enviando `option_id` por el protocolo M2.
  - No cambian las reglas.
  - La lista actual se mantiene como alternativa accesible.
- **Pasos** (seguir `godot-scene-design` y `godot-code-generation`):
  1. **Inventario:**
     - qué opciones llegan en la vista por asiento (`KarmanyMatchAuthority.get_seat_view`);
     - qué datos traen;
     - qué pinta hoy `scripts/net/online_board.gd` y `online_match_screen.gd`.
  2. **Losetas:**
     - al pulsar una loseta del tablero en red, mostrar solo las opciones legales con ese `target_coord`, con su coste y su información pública;
     - confirmar envía el `option_id`.
  3. **Mano, Equipo, mercado, Karmany, Libro:**
     - cada panel muestra sus componentes y ofrece las opciones cuyo origen es ese componente.
     - Si la opción no identifica su componente, **detenerse y documentar** qué falta. No adivinar.
  4. **Decisiones forzadas** (descarte por límite, Instinto, consecuencias Aeterna): siguen siendo modales explícitos.
  5. **Tests:**
     - test de UI que juegue una partida completa en red solo con clics sobre componentes (como `m3_online_lobby_ui_test`);
     - test de que cada opción legal es alcanzable desde algún componente o desde la lista.
  6. **Capturas reales** para el propietario: `xvfb-run` con Vulkan lavapipe, `--rendering-driver vulkan`.
- **Criterio de cierre:** toda acción disponible desde su componente; la lista sigue como respaldo; suite y CI en verde.

## 7. Si algo falla
- **Postgres local tras reiniciar el contenedor:** borrar `postmaster.pid` y arrancar con `pg_ctl` (puerto 54329, socket `/tmp`).
- **Render:** los errores «Not enough response headers» en los logs son sondas HTTP del propio Render. Son inofensivos.
- **Web:** `HTTPRequest.accept_gzip` está desactivado a propósito, porque el navegador ya descomprime.
