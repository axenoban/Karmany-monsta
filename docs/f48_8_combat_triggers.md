# F48.8 · Disparadores de combate (G6) y Equipo Legendario/PvP (G7)

Rama `feature/f48-canonical-coverage`. Estado: **validado internamente**.

## Qué cambia
| Componente | Regla | Ahora |
|---|---|---|
| **EQ-08 Prisma Ancestral** | La Resonancia que juegues en combate gana +2 | Se activa al jugar una Resonancia en un combate PvE: Bestia, vínculo o Aeterna |
| **EQ-02 Guante Rúnico** | La primera Resonancia +0 de cada ronda gana +2 | Se activa con la primera Resonancia de poder impreso 0 de la ronda |
| **R-07 Golpe Certero** | Si esta carta te hace igualar exactamente la Defensa, roba 1 | Roba si el poder total iguala la Defensa efectiva y la Resonancia aportó poder (solo hay una por combate) |
| **R-37 Instinto de Caza** | En un combate contra Bestia, gana +2 | Sus datos ya lo hacían; ahora queda comprobado. El texto no prohíbe jugarla en otros combates, donde simplemente no suma |
| **EQ-09 Catalizador de Aeterna** | Contra Jefes o Legendarios, +4 | Antes, Aeterna no aplicaba ningún Equipo. Ahora usa el mismo traductor de Equipo como objetivo Legendario |
| **EQ-34 Sello del Santuario** | Contra Legendarios, +4 | Datos estructurados desde su texto canónico; se aplica contra Aeterna |
| **EQ-04 Daga de Resonancia** | Después de un PvP, roba 1 | Cada lado que la lleve roba al terminar el PvP |

Nota: EQ-02 y EQ-08 tienen en el catálogo reconciliado `target_tags = any_pve`, así que no se aplican en PvP. Se respeta el catálogo.

## Bloqueo canónico: K-24 Aeterna Draconis
«Una vez por partida, puedes repetir una carta de Resonancia usada en combate.» Admite dos lecturas:
- **(A)** volver a jugar en ese mismo combate la carta que acabas de usar, de modo que su efecto cuenta dos veces;
- **(B)** recuperar del descarte una Resonancia que usaste en otro combate y jugarla.

**Decisión del propietario: lectura A.** Implementado en F48.9 (`f48_9_k24_test`): una vez por partida, el humano decide antes del combate (Bestia, PvP o Aeterna) y la IA lo usa en cuanto puede; el Poder de la Resonancia cuenta doble. K-24 → **FULLY** (global 41 · 128 · 36).

## Contratos
EQ-02, EQ-04, EQ-08, EQ-09, EQ-34, R-07 y R-37 pasan a **FULLY**.

**Global: 40 FULLY · 129 PARTIAL · 36 DATA_ONLY.**

## Validación interna
- `f48_8_combat_triggers_test`, con el controlador de combate y el coordinador reales:
  - EQ-08: +2 con Resonancia y 0 sin ella.
  - EQ-02: +2 la primera vez en la ronda y 0 la segunda.
  - R-37: aporta +2 contra Bestia.
  - R-07: roba al igualar exacto y no roba sin igualar.
  - EQ-09 y EQ-34: +8 contra Aeterna.
  - EQ-04: roba tras el PvP.
- El e2e de 80 partidas (80 restauradas idénticas) y todas las pruebas de F48.2 a F48.7 siguen en verde.
- Suite completa sin fallos nuevos y tests en línea en verde.
