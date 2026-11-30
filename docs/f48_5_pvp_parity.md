# F48.5 · PvP: paridad de combate

Rama `feature/f48-canonical-coverage`. Estado: **validado internamente**.

## Criterio aprobado
Sigue el precedente de F45.3:
- **El atacante humano** decide todo (efectos previos, Dado de Riesgo y consecuencias), con las mismas etapas que contra Bestias.
- **El defensor**, humano o IA, usa la política automática. En red, las decisiones las toma el jugador activo; pedírselas al defensor fuera de su turno sería un cambio de arquitectura aparte.

## Qué cambia en PvP
| Tema | Antes | Ahora |
|---|---|---|
| Dado de Riesgo | Nunca se lanzaba | Ambos lados con autorización: K-03/K-11/K-16/K-20, o R-02/R-05 jugada. K-28 queda fuera porque su texto dice solo Bestias. El atacante humano decide; atacante IA y defensor lanzan siempre |
| Caras 2/4/6, K-11 | Sin resolver | Se resuelven por lado: el atacante humano elige; el defensor, automático |
| Descartes posteriores (R-02, R-05) | Al final del turno | Al momento |
| R-03 / R-06 | Sin condición | Etiquetas por lado: loseta explorada este turno (solo el jugador activo) y Libro II+ |
| EQ-05 / K-04 | Sin flujo | Atacante: antes de su elección de Resonancia. Defensor: automático |
| R-13 | Solo contra Bestias | Si el perdedor la jugó, no retrocede. También contra Aeterna |

Corrección encontrada al probar: robar y elegir no detectaba como robada una carta con el mismo ID que otra de la mano (copias en el mazo). Ahora se detecta por posición.

## Contratos
- **R-13 pasa a FULLY**: cubre Bestias, PvP y Aeterna.
- **K-03, K-11, K-04, EQ-05, R-02, R-03 y R-06** quedan PARTIAL por un único motivo: falta el combate contra Aeterna (Legendario). Allí el dado solo lo autoriza una Resonancia y no llegan las condiciones.
- **K-26** sigue PARTIAL: ningún contenido jugable obliga hoy a un rival a hacerte descartar, así que su cláusula de rival no tiene fuente.
- **Global: 21 FULLY · 148 PARTIAL · 36 DATA_ONLY.**

## Validación interna
- `f48_5_pvp_parity_test`: 9 escenarios. El candidato PvP se construye como lo hace el generador y entra por el mismo punto que usa el router. Casos:
  - K-03 con cara 6 (premio) y cara 2 (carta);
  - K-11 con +1 PL extra;
  - R-02: dado y descarte inmediato;
  - R-13: el perdedor no retrocede;
  - R-03 con loseta explorada y R-06 con Libro II;
  - K-04 antes del PvP;
  - defensor automático con K-03, R-02 y EQ-05.
- Los tests de F48.2 a F48.4 y el e2e de 80 partidas (80 restauradas idénticas) siguen en verde.
- Suite completa sin fallos nuevos y tests en línea en verde.

## Siguiente propuesto
**«Aeterna: paridad de combate»**: dado del Karmany y condiciones en el combate contra Aeterna. Con eso, los 7 componentes parciales de arriba pasarían a FULLY.
