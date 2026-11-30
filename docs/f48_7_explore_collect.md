# F48.7 · Estado tras explorar y recolección (G4/G5)

Rama `feature/f48-canonical-coverage`. Estado: **validado internamente**.

## Qué estaba mal
Estos cinco efectos no hacían nada: no existía el evento de «recolectar» ni el estado temporal «tras explorar».

## Qué hace ahora
| Componente | Regla (texto canónico) | Cómo funciona |
|---|---|---|
| **K-25 Zephyr** | Tras explorar una loseta oculta, +2 Poder en tu próximo combate esta ronda; si no combates este turno, roba 1 al final del turno | El +2 se aplica en el próximo combate de la ronda: Bestia, PvP (también defendiendo), Aeterna o vínculo. Si no combatió en su turno, roba 1 Resonancia al final, antes del límite de mano |
| **EQ-03 Báculo de Bruma** | Después de Explorar, +2 Poder en tu próximo combate de ese turno | Se aplica solo en el turno en que exploró |
| **K-05 Floravia** | Una vez por ronda, al recolectar MN, +2 MN | Automático |
| **EQ-19 Pico Rúnico** | Al recolectar MR, +2 MR, máximo una vez por ronda | Automático. No está en el mercado actual, pero queda probado |
| **K-27 Gemmir** | La primera vez por ronda que recolectes MN o MR, puedes convertir 1 recurso obtenido en otro básico | Humano: elige convertir o no. IA: convierte hacia el básico que menos tiene |

**Definición usada de «recolectar»:** los recursos básicos que una loseta te da al **Interactuar** con ella. Por ejemplo, «Uso posterior: Recolectar 2 MN» o «Interactuar · Obtén +2 MN».
- No cuenta como recolección el bono de Entrada ni los premios de combate.
- Si prefieres otra interpretación, se ajusta en un solo punto (`_on_collect`).

El estado es transitorio, de turno y ronda: se reconstruye al rehacer el registro de partida y no se guarda como estado persistente.

## Contratos
K-05, K-25, K-27, EQ-03 y EQ-19 pasan a **FULLY**.

**Global: 33 FULLY · 136 PARTIAL · 36 DATA_ONLY.**

## Validación interna
- `f48_7_explore_collect_test`, por el camino real (el humano explora, combate e interactúa con las opciones del router):
  - K-25 y EQ-03: explorar y luego combatir da +2.
  - K-25 sin combatir: roba al final del turno.
  - K-05: recolectar MN da +2, solo una vez por ronda.
  - K-27: se ofrece la conversión y se aplica.
  - Unidades: EQ-19 una vez por ronda, K-27 de la IA y K-25 al defender.
- El e2e de 80 partidas (80 restauradas idénticas) y todas las pruebas de F48.2 a F48.6 siguen en verde.
- Suite completa sin fallos nuevos y tests en línea en verde.
