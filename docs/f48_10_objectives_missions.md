# F48.10 · Objetivos y Misiones jugables certificados (G9)

Rama `feature/f48-canonical-coverage`. Estado: **validado internamente**.

## Qué se revisó
Para cada uno de los **8 Objetivos** y **9 Misiones** jugables:
1. Que el evento de su condición **se emite** en el runtime, con los campos que la condición filtra:
   - `tile_revealed`, con `tile_id`/`tile_level`;
   - `entered_n2_or_higher`;
   - `beast_defeated`, con `beast_tier`;
   - `pvp_won`;
   - `karmany_linked`, con `rank` (INITIAL=0, N1=1, N2=2);
   - `tile_visited`, con `coord_key`;
   - `combat_won_with_risk`, emitido desde F48.3.
2. Que los estados (`book_level`, `equipment_count`, `linked_karmany_count`, `fa`) se sincronizan.
   - `book_level` se actualiza al mejorar el Libro.
   - Los demás, en cada evento y al final del turno.
3. Una **prueba de comportamiento** con el gestor real y el cierre de turno real: cada uno **no** se cumple antes de su última condición (o con la variante que no vale) y **sí** al completarla. Variantes que no valen:
   - ME-D1: PvP y Bestia en la misma ronda;
   - ME-K1: solo Bestias básicas;
   - ME-L2: vínculo de nivel N1;
   - OP-C03: PvP en ronda 1.

Resultado: **17/17 certificados** (`f48_10_objectives_missions_test`). No hizo falta corregir el runtime: estaban bien conectados, pero la auditoría los contaba como PARTIAL por la regla de carpeta.

## Cómo se registra
`phase_44_final_runtime_audit.gd` incorpora `CERTIFIED_FULLY_IDS`: componentes de familias sin servicio de contratos (Objetivos, Misiones y, más adelante, Losetas) que pasan a FULLY porque los respalda una prueba de comportamiento (`CERTIFICATION_TESTS`).

## Resultado global
**58 FULLY · 111 PARTIAL · 36 DATA_ONLY** (al empezar F48: 14 · 155 · 36).

Jugables aún no FULLY (32):

| Componentes | Situación |
|---|---|
| 21 Losetas | Siguiente bloque |
| 8 Entrenadores | Siguiente bloque |
| K-26 | Su cláusula de rival no tiene fuente en el contenido jugable |
| R-22 | Mirar losetas ocultas |

## Validación
- `f48_10_objectives_missions_test` en verde.
- Suite completa sin fallos nuevos (112 PASS y los 5 preexistentes).

## F48.11 · R-05 «Solo PvP legal»
Se encontró que R-05 podía jugarse contra Bestias. Ahora lleva la etiqueta `pvp_only` en sus datos:
- el resolutor de Resonancias la rechaza fuera de PvP;
- ni la elección humana ni la IA la ofrecen en combates PvE.

En PvP ya autorizaba el dado y descartaba 1 adicional al perder (F48.5). Probado en `f48_4_draw_filters_test` y `f48_5_pvp_parity_test`. R-05 → **FULLY**.

**Global: 59 FULLY · 110 PARTIAL · 36 DATA_ONLY.**
