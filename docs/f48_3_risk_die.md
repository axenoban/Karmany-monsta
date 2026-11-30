# F48.3 · Dado de Riesgo contra Bestias

Rama `feature/f48-canonical-coverage`. Estado: **validado internamente**. Grupo G2 de `docs/f48_1_reaudit.md`.

## Qué estaba mal
- El Dado de Riesgo **nunca se lanzaba** contra Bestias: los Karmany que lo autorizan no tenían dónde decidirlo.
- Las caras con consecuencia (2, 4 y 6) no se resolvían.
- Por eso la misión ME-O1 («gana 2 combates lanzando el Dado de Riesgo») era imposible de cumplir.

## Qué hace ahora
**Antes del combate.** Si hay autorización, el jugador decide si lanza el dado. Autorizan:
- Pyrox (K-03), Rauk (K-11), K-16, K-20 y Vulkai (K-28);
- jugar Golpe Salvaje (R-02).

La IA lanza siempre que puede (valor esperado +2,3 de Poder). La tirada usa el RNG determinista de la partida, así que se reproduce igual al rehacer el registro.

**Después del combate**, con la tabla 2.0 que ya existía:

| Cara | Efecto | Humano | IA |
|---|---|---|---|
| 1 | −3 Poder | — | — |
| 2 | Descarta 1 carta | Elige la carta | La de menor poder |
| 3 | Sin efecto | — | — |
| 4 | Roba 1 Resonancia y descarta 1 | Elige la carta | La de menor poder |
| 5 | +7 Poder | — | — |
| 6 | +10 Poder; si ganas, +1 PL o 2 recursos básicos | Elige el premio | +1 PL |

Efectos de Karmany y Resonancias:
- **K-11 Rauk**: con un 6 y victoria, +1 PL adicional, una vez por partida.
- **K-28 Vulkai**: si gana con un 5 o un 6, +1 recurso básico a elección (la IA toma el que menos tiene).
- **R-02 Golpe Salvaje**: autoriza el dado si tu Karmany no lo tiene. Su descarte «después del combate» se pide **en el momento**, ya no al final del turno.

Todo usa la misma secuencia de decisiones obligatorias de F48.2, así que funciona igual en local, en red, en el registro de partida y con la IA de relevo.

## Contratos
| Componente | Ahora |
|---|---|
| K-28 | **FULLY** (su texto limita el dado a Bestias) |
| K-03, K-11, R-02 | PARTIAL: completos contra Bestias; falta el Dado de Riesgo en PvP, que hoy no se lanza en ningún combate PvP |

**Global:** **20 FULLY · 149 PARTIAL · 36 DATA_ONLY**.

Fuera del bloque:
- R-05: solo PvP.
- B-23: sin mazo en las partidas actuales.

## Validación interna
- `f48_3_risk_scenarios_test`: 10 casos por el camino real, con la cara del dado fijada y la victoria o derrota forzada.
  - Caras 1, 2, 4, 5 y 6.
  - Premio PL y premio de 2 recursos.
  - K-11: +1 PL extra.
  - K-28: +1 recurso.
  - R-02: descarte inmediato.
  - Sin autorización: no se ofrece el dado.
  - Omitir el dado.
- `f48_2_beast_defeat_e2e_test` (ampliado): 80 partidas reales con decisiones de Riesgo humanas al azar y tiradas de la IA; 80 registros restaurados idénticos.
- F48.2 sigue en verde (unitario, escenarios y e2e).
- Suite completa sin fallos nuevos y tests en línea en verde.
