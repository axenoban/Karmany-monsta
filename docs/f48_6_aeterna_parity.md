# F48.6 · Aeterna: paridad de combate

Rama `feature/f48-canonical-coverage`. Estado: **validado internamente**.

## Qué cambia en el combate contra Aeterna
- **Dado de Riesgo**: ahora lo autoriza también el Karmany activo (K-03/K-11/K-16/K-20), no solo una Resonancia con `risk_authorization`. K-28 queda fuera porque su texto dice solo Bestias.
  - El humano decide si lanza tras el Instinto y la Resonancia; la IA lanza siempre.
- **Antes del combate**: EQ-05 y K-04, con el mismo flujo que contra Bestias.
- **Condiciones**: R-03 (loseta explorada este turno) y R-06 (Libro II+; contra Aeterna siempre se cumple, porque exige Libro III).
- **Después del combate**: caras 2/4/6, K-11 y descartes posteriores (R-02), con la misma secuencia de decisiones, además de las decisiones propias de Aeterna (premio o descartes).
- **R-13** ya evitaba el retroceso contra Aeterna desde F48.5.

Corrección encontrada al probar: un descarte de carta del Riesgo tras perder contra Aeterna chocaba con el descarte pendiente propio de Aeterna.
- Ahora los descartes de estas secuencias son directos.
- Los descartes pendientes se ajustan a las cartas que quedan en la mano, para que el turno no quede bloqueado.

## Contratos
| Componente | Ahora |
|---|---|
| K-03, K-11, K-04 | **FULLY** (Bestias, PvP y Aeterna) |
| EQ-05 | **FULLY** |
| R-02, R-03, R-06 | **FULLY** |

**Global: 28 FULLY · 141 PARTIAL · 36 DATA_ONLY** (al empezar F48: 14 · 155 · 36).

## Validación interna
- `f48_6_aeterna_parity_test`: 9 escenarios más la política de la IA.
  - K-03 con cara 6 ganando y cara 2 perdiendo.
  - K-11 con +1 PL.
  - R-02 con Karmany sin Riesgo.
  - R-03 con loseta explorada y R-06.
  - K-04 y EQ-05 antes de Aeterna.
  - R-13: el perdedor no retrocede.
  - IA con K-03: lanza el dado y recibe las etiquetas de situación.
- Todos los tests de F48.2 a F48.5 y el e2e de 80 partidas (80 restauradas idénticas) siguen en verde.
- Suite completa sin fallos nuevos y tests en línea en verde.
