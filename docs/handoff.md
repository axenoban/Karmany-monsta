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
  - Resultado esperado: 106 escenas, 101 PASS y 5 fallos preexistentes documentados en `tools/ci/known_failures.txt`.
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
1. **UX-1 · Interacción directa con componentes** en validación de la feature. Ver la sección 6.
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

## 6. UX-1 · Interacción directa en red

El inventario de `91d936f` identificó una pérdida de información entre el request de la sesión y el router de presentación. El propietario autorizó la opción A: ampliar la vista privada por asiento. Rama `feature/ux1-component-interaction`, derivada de `529f236`; pendiente de «prueba correcta».

| Decisión | Asociación y uso |
|---|---|
| Preparación | Cada candidato identifica su Karmany. Pulsar y confirmar utiliza el comando de preparación existente. |
| Acción | El router presenta el tipo y el destino de los candidatos de loseta. El Libro se identifica por separado porque su candidato global usa una coordenada predeterminada. Crafteo y sus variantes de Interactuar conservan el ID del Equipo visible y su coste. El Karmany activo ofrece las opciones de combate asociadas. |
| Combate y descartes de Resonancia | El request valida la unicidad de los IDs de carta. El asiento autorizado recibe ese ID junto a la opción. «Sin Resonancia» conserva su propia opción. |
| Instinto y consecuencias | La decisión obligatoria abre un panel modal. Aeterna identifica los Equipos del mercado y presenta el reemplazo cuando corresponde. Los descartes de recursos respetan repetición y cantidad disponible. |

Solo se presentan campos escogidos. El payload de ejecución, los resultados aleatorios y la mano rival permanecen en la autoridad. La red serializa coordenadas como pares. La elección de turno sigue enviando los IDs de opción existentes. Las referencias de presentación son opcionales: la lista completa permite operar con un servidor anterior.

**Validación.** Ejecutar `tools/ci/run_tests.sh <godot-4.7.1>`. La nueva escena `res://tests/ux1_component_ui_test.tscn` aloja una partida WebSocket y envía eventos de puntero al viewport hasta el resultado, comprueba la cobertura de las opciones recibidas y ejercita descartes y reemplazos. La regresión `m2_online_ui_test` cubre la lista con dos clientes. Para las pruebas con base de datos seguir la secuencia de la sección 2.

**Prueba del propietario.** En la web entrar a una partida en línea, elegir el Karmany inicial, tocar una loseta resaltada y confirmar. Activar «Lista completa» para comparar sus opciones. La rama está incluida en la publicación del binario del servidor. Si el servidor de Render todavía sirve el anterior, la lista seguirá disponible. Capturas de Godot 4.7.1 en [preparación](capturas/ux1_preparacion.webp) y [tablero](capturas/ux1_tablero.webp).

## 7. Si algo falla
- **Postgres local tras reiniciar el contenedor:** borrar `postmaster.pid` y arrancar con `pg_ctl` (puerto 54329, socket `/tmp`).
- **Render:** los errores «Not enough response headers» en los logs son sondas HTTP del propio Render. Son inofensivos.
- **Web:** `HTTPRequest.accept_gzip` está desactivado a propósito, porque el navegador ya descomprime.

## 8. F48 en curso (rama `feature/f48-canonical-coverage`)
- F48.1 (re-auditoría) y F48.2 (derrota contra Bestia, `docs/f48_2_beast_defeat.md`) hechos y validados internamente: tests `f48_2_*`, incluido un e2e de 80 partidas reales. Pendientes de integrar en `dev`.
- **F48.3 = G2 Dado de Riesgo contra Bestias: HECHO** (`docs/f48_3_risk_die.md`). F48.4 = G3 robar y elegir: HECHO (`docs/f48_4_draw_filters.md`). Siguiente propuesto: «PvP: paridad de combate» (Riesgo, condiciones y ventanas humanas en PvP), que cerraría K-03/K-11/R-02/K-04/EQ-05/R-03/R-06/K-26/R-13. Lo que sigue es el plan original del bloque. Hallazgo: hoy el dado nunca se lanza contra Bestias y sus consecuencias 2/4/6 no se resuelven, así que ME-O1 es imposible. Plan:
  1. Decisión antes del combate si hay autorización:
     - quién autoriza: Karmany K-03/K-11/K-16/K-20/K-28, o Resonancia jugada con tag `risk_authorization` (R-02);
     - humano: elige lanzar o no; IA: lanza siempre (valor esperado +2,3 de Poder);
     - tirada con el RNG determinista de la sesión, guardada en `combat_context.risk_roll`.
  2. Tras el combate:
     - 2 → descartar 1 carta (elección);
     - 4 → robar 1 Resonancia y descartar 1 (elección);
     - 6 con victoria → +1 PL o 2 recursos básicos (ya existen resolutores en `combat_consequence_resolver.gd`);
     - K-11 → 6 y victoria: +1 PL, una vez por partida;
     - K-28 → victoria con 5-6: +1 recurso básico (elección).
  3. Reutilizar la secuencia de decisiones de `full_match_human_beast_defeat_session.gd` (tipo `BEAST_DEFEAT`) ampliándola con etapas de Riesgo.
  4. Validar como F48.2: test unitario, escenarios forzados por el camino real y e2e de partidas con registro restaurado.
  - R-05 es solo PvP y B-23 no tiene mazo: quedan fuera del bloque.
- **F48.5 = PvP: HECHO** (`docs/f48_5_pvp_parity.md`). F48.6 Aeterna: HECHO (`docs/f48_6_aeterna_parity.md`). F48.7 G4/G5: HECHO (`docs/f48_7_explore_collect.md`). F48.8 G6/G7, F48.9 K-24 (lectura A) y F48.10 Objetivos/Misiones: HECHO. F48.1–F48.10 integrados en `dev`. **F48.12 Losetas tanda 1: HECHO** (`docs/f48_12_tiles.md`, 11 losetas FULLY; global 70/99/36). F48.12 integrada. **F48.13 Losetas tanda 2: HECHO** (`docs/f48_13_tiles_special.md`; B-07 en el mazo de Medias; las 8 losetas aprobadas ya entran al mapa; 20 losetas FULLY; global 79/90/36). F48.13 integrada. **Tanda 3: HECHO** (`docs/f48_14_tiles_batch3.md`): las 41 losetas en el mapa sin repetir, 40 FULLY, mazos ordenados de Karmany; global 99/90/16. N3-02 hecha con el reglamento v0.74 (41/41 losetas, global 100/89/16). El reglamento completo está en el .docx que aportó el propietario (no versionado; pedirlo si hace falta). **Entrenadores: HECHO** (`docs/f48_18_trainers.md`, 8/8 FULLY, con 4 adaptaciones pendientes de confirmar; global 108/86/11). Entrenadores integrados en `dev`. **R-22 y K-26: HECHO** (`docs/f48_19_r22_k26.md`); ya no queda ningún componente jugable sin completar (global 110/84/11). R-22/K-26 integrados. **Karmany 28/28 + reserva visible: HECHO** (`docs/f48_20_karmany.md`; global 122/72/11). Siguiente: Bestias apartadas (B-03, B-05, B-06, B-08..B-14, B-16..B-21, B-24), Equipos y Resonancias apartados, Objetivos/Misiones DATA_ONLY y la tanda visual UX-2. Antes: G8/G9 (losetas, objetivos, misiones) y G10 (entrenadores). Lo que sigue es el plan original del bloque. Criterio (precedente F45.3): el atacante humano decide; el defensor, humano o IA, usa la política automática, porque las decisiones de red son del jugador activo. Plan:
  1. Etiquetas de situación por lado para R-03/R-06 (`resolve_pvp` acepta etiquetas extra).
  2. Dado de Riesgo en PvP para ambos lados: K-03/K-11/K-16/K-20 o Resonancia `risk_authorization` (R-02, R-05). K-28 queda fuera: solo Bestias.
  3. Consecuencias 2/4/6, K-11, descartes posteriores (R-02/R-05) y R-13 (sin retroceso del perdedor) en PvP. R-13 también en Aeterna.
  4. EQ-05/K-04 del atacante antes de su elección de Resonancia, y del defensor en automático.
  - K-26: hoy ningún contenido jugable obliga a un rival a descartar carta; su cláusula de rival no tiene fuente todavía.
