# F48.4 · Robar y elegir Resonancias en combate (G3)

Rama `feature/f48-canonical-coverage`. Estado: **validado internamente**.

## Qué estaba mal
- **K-04 Lumirra** y **EQ-05 Núcleo Lumínico** no tenían flujo: no robaban ni dejaban elegir.
- **R-03 Corte de Bruma**: su condición («loseta revelada o explorada este turno») nunca llegaba al combate. El indicador de exploración existía, pero nunca se activaba, así que su robo no ocurría.
- **R-06 Chispa del Libro**: no tenía estructurado su efecto de robo.

## Qué hace ahora (combates contra Bestia)
| Componente | Humano | IA |
|---|---|---|
| **EQ-05**: una vez por ronda, antes de combatir, roba 2 y conserva 1 | Tras declarar el combate, elige cuál conserva; luego sigue el Instinto y la elección de Resonancia (puede jugar la conservada) | Conserva la de más poder |
| **K-04**: una vez por combate, descarta 1, roba 2 y elige 1 para el combate | Opción de usarlo; elige qué descartar y cuál jugar. Después de su Instinto, la elección de Resonancia solo le ofrece esa | Si no lleva Resonancia elegida: descarta la de menor poder y juega la de más poder de las robadas |
| **R-03**: con la loseta explorada este turno, roba 2 y descarta 1 | Elige el descarte justo después del combate | La de menor poder |
| **R-06**: con Libro II o III, roba 2 y descarta 1 | Igual que R-03 | Igual que R-03 |

Cómo funciona:
- La sesión ahora registra qué losetas exploró cada jugador en su turno.
- Antes de cada combate pasa al controlador las etiquetas de situación (`tile_revealed_or_explored_this_turn`, `book_level_2_plus`), que activan los efectos de datos de las Resonancias.
- R-06 recibió su bloque de efectos (roba 2 y descarta 1, condicionado a Libro II+), materializado desde su texto canónico.

**R-22 Mirada del Sendero** se aplaza: su efecto principal es mirar losetas ocultas antes de explorar, que es información privada y otro mecanismo.

## Contratos
K-04, EQ-05, R-03 y R-06 siguen **PARTIAL**, con motivo actualizado: están completos contra Bestias, pero falta su aplicación en **PvP**.

Hallazgo transversal: en PvP no se lanza el Dado de Riesgo, no se pasan estas condiciones y no hay ventanas de elección humanas. Eso deja parciales a K-03, K-11, R-02, K-04, EQ-05, R-03, R-06, K-26 y R-13. Se propone un bloque **«PvP: paridad de combate»** que los cerraría juntos.

Global sin cambios: 20 FULLY · 149 PARTIAL · 36 DATA_ONLY.

## Validación interna
- `f48_4_draw_filters_test`: 7 escenarios por el camino real más la política de la IA.
  - EQ-05: conserva la elegida y sigue el flujo normal.
  - K-04: usar, con Instinto y luego solo la carta elegida; y no usar.
  - R-03: con loseta explorada y sin explorar.
  - R-06: con Libro II y con Libro I.
  - IA: EQ-05 y K-04 una sola vez.
- El e2e de 80 partidas (ahora con las etapas previas) y los tests de F48.2 y F48.3 siguen en verde.
- Suite completa sin fallos nuevos y tests en línea en verde.
- Durante las pruebas se detectó y corrigió que el atajo de K-04 se saltaba el Dado de Instinto del humano.
