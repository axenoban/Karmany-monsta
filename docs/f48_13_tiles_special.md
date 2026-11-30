# F48.13 · Losetas, tanda 2: opciones especiales

Rama `feature/f48-canonical-coverage`. Validado internamente; pendiente de «prueba correcta».

## Decisiones del propietario
- **B-07 Terranuk entra al mazo de Bestias Medias** (`phase_29_content_catalog.gd`, `EXECUTABLE_IDS`). Antes no había Medias en partida; B-08 a B-14 siguen apartadas.
- **N1-02 «mira 2 Equipos, deja 1 visible»:** la carta elegida sustituye a una visible a elección del jugador. La que sale y la no elegida se mezclan en el mazo.
- **N2-05 «mira 1 carta del mercado»:** se roba 1 Equipo del mazo y se cambia por uno visible; el que sale se mezcla en el mazo.

## Hallazgo y corrección: el mapa solo usaba 13 losetas
El mapa cargaba solo `data/tiles`, así que las 8 losetas aprobadas bajo `canonical_pending` (F44.1A) nunca aparecían. Ahora también entran:
- N1-06, N1-10, N1-11, N1-16, N1-18
- N2-03, N2-07, N2-11

Pools del mapa: N1 4→9, N2 2→5, N3 2. Sigue habiendo repeticiones hasta la tanda 3.

## Qué se hizo
- **Revelar Bestia y combatirla al explorar** (N2-01, N2-03, N2-07, N2-11: Media; N3-03: Compleja):
  - aparece la Bestia y se concede una acción extra que paga el combate, así que no se gasta una del turno;
  - el humano elige Resonancia, Riesgo y demás ventanas como en «Combatir Bestia»;
  - solo se ofrece si hay cartas en el mazo de ese nivel;
  - si el combate se rechaza, la acción extra se retira.
- **Premios por vencer:** N2-03 roba 2 y conserva 1; N3-03 da +1 FA.
- **Mercado de Equipo:**
  - N1-02 mira 2 y deja 1;
  - N2-05 da 2 MR y cambia 1;
  - Entrada de N1-04 y N2-05: mira 1 y lo deja arriba o abajo.
  - Las cartas miradas solo se muestran al jugador; el registro público no las nombra.
- **Craftear al explorar** (N1-04, N2-05): 1 Equipo básico pagando su costo, sin gastar acción. Si tienes 3 Equipos, eliges cuál descartas.
- **N3-03 «Recolecta 1 FA»:** comparte el límite de la Cueva (1 por jugador y ronda).
- **L-01 Santuario:**
  - «Al explorar» no aplica, porque la loseta está revelada desde el inicio.
  - **Entrada:** si aún no usaste Sintonizar, la Entrada la hace gratis (roba 3, conserva 1, cuenta como tu uso único). Si ya la usaste, o Aeterna ya fue derrotada, robas 1 y descartas 1.
- **IA:** revela y combate si puede; si no, sigue la política de la tanda 1. En las elecciones del mercado toma la primera.

## Certificadas FULLY (9 nuevas, 20 en total)
N1-02, N1-04, N2-01, N2-03, N2-05, N2-07, N2-11, N3-03, L-01.

Cobertura global: **79 FULLY · 90 PARTIAL · 36 DATA_ONLY**. Losetas: 20 · 1 · 20.

## Pendiente
- **N3-02 Forja:** «preparación de Forja según v0.74» necesita definición del propietario.
- **Tanda 3:** las 20 losetas DATA_ONLY (vínculo guiado, mirar loseta oculta, Duelo desde loseta, Bestia Básica, Libro, FA por descarte, conservar 2 de 3).

## Otras correcciones
- **Modo automático:** las etapas humanas de loseta solo se abren en una decisión explícita del humano (router). El bucle automático (relevo y pruebas legadas) usa la política de la IA; antes se quedaba esperando una elección que nadie resolvía.
- **IA anti-farming (F36):** alternar opciones de «Interactuar» en la misma loseta ya cuenta como repetición. Con el nuevo mapa, una IA se quedaba en N3-03 alternando MR y FA.
- **Contratos actualizados por estas decisiones:** `phase_39` (13 → 21 losetas en el mapa) y `phase_43_3` (pool de Bestias con B-07).

## Pruebas
- `f48_13_tiles_special_test`: mercado (mirar 2, cambiar 1, mirar arriba o abajo), crafteo sin acción, revelar y combatir B-07 y B-15 con premio de FA, FA de la Cueva una vez por ronda, Entrada de L-01 y mazo de Medias.
- e2e de 80 partidas: 2109 cláusulas de loseta, 197 combates contra Bestias reveladas y 80 registros restaurados idénticos. Se corrigió el arnés para registrar combates revelados y el robo del filtro de Riesgo 4.
- Suite completa sin fallos nuevos (solo los 5 preexistentes documentados). Online: `m3_online_e2e_test` y `m3_online_lobby_ui_test` OK.
