# F48.12 · Losetas, tanda 1: «Al explorar» y «Entrada»

Rama `feature/f48-canonical-coverage`. Validado internamente; pendiente de «prueba correcta».

## Qué faltaba
- Ninguna loseta traía `on_explore_effects`: las cláusulas «Al explorar: Elige…» no se aplicaban.
- Solo 5 losetas tenían `entry_effects`; el resto registraba «ENTRY AUTOMATION PENDING».

## Qué se hizo
- `scripts/content/tile_clause_catalog.gd` (`KarmanyTileClauseCatalog`): transcribe del texto canónico las opciones de «Al explorar» y «Entrada». Solo se usa si el Resource no trae ya los efectos estructurados, así que no hay doble aplicación.
- Opciones de esta tanda: recolectar o obtener recurso, cambiar recursos, robar N y descartar M, y +1 Poder contra la próxima Bestia de cierto nivel en este turno.
- **Al explorar:** tras Explorar, en la loseta revelada.
  - Humano: con varias opciones legales, etapa `tile:<i>`; con una sola, se aplica directa.
  - IA: roba si tiene menos de 3 Resonancias; si no, toma el primer recurso.
- **Entrada:** en el mismo punto donde se aplican los `entry_effects` (movimiento, y entrada tras vencer una Bestia). Respeta las reglas F43: no cuenta la loseta de inicio de turno, máximo 2 por turno, una vez por loseta.
- **Descarte:** «roba y descarta» pide el descarte en el momento (etapa `hand`); la IA lo resuelve sola.
- **+1 Poder de Entrada** (N2-01, N2-07, N2-11: Media o superior; N3-03: Compleja o superior):
  - se aplica en el siguiente combate contra una Bestia válida, incluida la que se revela desde la loseta, y contra Aeterna;
  - se consume al usarse y caduca al empezar el turno.
- **Persistencia:** el estado es transitorio y se rehace al rejugar comandos; el e2e de 80 partidas restaura cada partida idéntica.

## Corrección encontrada
Si el mazo de Bestias de un nivel estaba vacío, se seguía ofreciendo «Enfrentar Bestia de …» desde la loseta. La IA quedaba con 3 acciones rechazadas y la partida se cortaba. Ahora ese candidato no se ofrece (`full_match_special_session.gd`).

## Certificadas FULLY (11)
I-01, I-02, I-03, I-04, N1-01, N1-03, N1-06, N1-10, N1-11, N1-16, N1-18.

Las 11 cubren «Al explorar», «Entrada» y «Uso posterior» estructurado (F39). La certificación vive en `CERTIFIED_FULLY_IDS["tiles"]` y la prueba es `tests/f48_12_tiles_test`. Las losetas aprobadas bajo `canonical_pending` se certifican sin mover archivos.

Cobertura global: **70 FULLY · 99 PARTIAL · 36 DATA_ONLY**. Losetas: 11 · 10 · 20.

## Tanda 2 (pendiente)
- **Revelar Bestia y combatir** como opción de «Al explorar»: N2-01, N2-03, N2-07, N2-11, N3-03. Su Entrada ya está hecha.
- **Mirar Equipo:** N1-02, N1-04, N2-05.
- **Craftear:** N1-04, N2-05.
- **L-01.**
- **N3-02 Forja:** el texto «preparación de Forja según v0.74» es ambiguo y necesita decisión del propietario.

## Pruebas
- `f48_12_tiles_test`: 15 escenarios por el camino real, política de la IA y catálogo.
- Fixtures adaptados, sin tocar sus asserts:
  - `f48_7`: el drenaje respeta `required_count`;
  - `phase_45_2`: resuelve antes la elección de loseta con una opción sin robo;
  - el e2e acepta la etapa `tile`.
- Suite: 118 escenas, 113 PASS, 5 fallos preexistentes documentados, 0 nuevos.
- Online: `m3_online_e2e_test` y `m3_online_lobby_ui_test` OK.
