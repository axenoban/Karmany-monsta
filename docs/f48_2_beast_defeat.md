# F48.2 · Consecuencias de derrota contra Bestia

Rama `feature/f48-canonical-coverage`. Estado: **listo para validar**. Grupo G1 de `docs/f48_1_reaudit.md`.

## Qué cambia
Antes, al perder contra una Bestia se aplicaba el retroceso, pero el descarte de recursos quedaba pendiente y **nadie lo resolvía**: nadie perdía recursos. Tampoco había descarte de carta ni efectos de K-02, K-26 o R-13.

Ahora, tras la derrota, se resuelve en este orden:

| Paso | Regla (texto canónico) | Humano | IA |
|---|---|---|---|
| 1 | **K-02 Aquaris**: evita el retroceso o reduce en 2 la pérdida | Elige si aplican las dos; si solo aplica una, se aplica sola | Reduce la pérdida si la hay; si no, evita el retroceso |
| 2 | **B-01 / B-07 / B-15**: descarta 2 recursos básicos de tu elección. **B-22**: 3 | Elige cuáles (puede repetir un tipo) | Descarta del más abundante |
| 3 | **K-26 Umbrio**: una vez por ronda, paga 1 recurso básico para evitar un descarte de carta forzado | Elige pagar (y con qué) o descartar | Paga si le quedan al menos 2 básicos |
| 4 | **B-15**: descarta 1 carta de la mano | Elige la carta | La de menor poder |
| 5 | Retroceso; **R-13** («si pierdes, no retrocedes») lo cancela si la jugaste en ese combate | — | — |

Detalles:
- Si la pérdida supera los recursos que tienes, pierdes solo lo que tienes.
- Mientras haya una consecuencia pendiente no se ofrecen acciones ni se termina el turno, igual que en Aeterna.
- Las decisiones viajan por el router (tipo `BEAST_DEFEAT`), así que funcionan igual en local, en red, en el registro de partida y con la IA de relevo.
- Datos: B-07 recibe su consecuencia `discard_2_basic_resources_choice`, materializada desde su texto canónico de derrota.

## Contratos
| Componente | Antes | Ahora |
|---|---|---|
| B-01, B-07, B-15, B-22 | PARTIAL | **FULLY** |
| K-02 | PARTIAL | **FULLY** |
| K-26 | PARTIAL | PARTIAL: cubierto el descarte forzado por Bestia; falta el forzado por un rival |
| R-13 | PARTIAL | PARTIAL: cubierto contra Bestias; faltan PvP y Legendario |

**Global:** 14 → **19 FULLY**, 155 → **150 PARTIAL**, 36 DATA_ONLY.

Las aserciones de recuento de `phase_44_2`, `phase_44_3` y `phase_44_8` se actualizaron por esta promoción aprobada.

B-23 queda fuera de este bloque: su derrota dice «pierdes» y su recompensa elige un Equipo ancestral. Va con el grupo del Dado de Riesgo (G2).

## Pruebas
- `f48_2_beast_defeat_test` (nuevo):
  - datos de las 4 Bestias;
  - R-13;
  - política de la IA (incluido limitar la pérdida a lo disponible);
  - secuencia humana completa por el router: K-02 → recursos → carta, con bloqueo de acciones mientras hay algo pendiente;
  - K-26: pagar y no repetir en la misma ronda.
- Suite completa sin fallos nuevos (solo los 5 preexistentes). Tests en línea en verde.

## Validación interna de punta a punta (pedida por el propietario)
- `f48_2_beast_defeat_e2e_test`: 80 partidas completas reales, 1 humano y 3 IA, por la autoridad de red.
  - El humano busca combatir Bestias y responde las decisiones de derrota al azar entre las legales; cada etapa se valida contra el texto canónico.
  - Resultado: 15 derrotas humanas y 14 de la IA, todas con sus consecuencias, y **80 registros restaurados con huella idéntica**.
- `f48_2_beast_defeat_scenarios_test`: 10 derrotas forzadas por el camino real (autoridad → router → sesión → ejecutor → combate).
  - Cada Bestia se coloca con defensa 99 para garantizar la derrota, conservando su consecuencia canónica.
  - Casos cubiertos, con resultados exactos:
    - B-01, B-07, B-15 y B-22 sin efectos especiales;
    - Aquaris evitando el retroceso y Aquaris reduciendo la pérdida;
    - Umbrio pagando y Umbrio declinando;
    - Defensa Instintiva;
    - derrota sin recursos suficientes.
- **Hallazgo:** Terranuk (B-07, nivel medio) no está en ningún mazo de las partidas actuales (solo hay mazos básico, complejo y jefe), así que hoy no aparece en una partida normal. Su escenario crea el mazo solo dentro del test. La columna «Jugable» del inventario para Bestias sigue al contrato, no a los mazos reales; se corregirá al revisar los pools.

## Cómo probarlo
Juega hasta perder contra una Bestia (Garravol, Terranuk, Vermis de Cristal o Custodio):
1. Al perder, el juego te pide elegir qué recursos descartar.
2. Contra Vermis, además, te pide la carta de la mano.
3. Con Aquaris o Umbrio aparecen sus opciones.
4. Si jugaste Defensa Instintiva y pierdes, no retrocedes.
