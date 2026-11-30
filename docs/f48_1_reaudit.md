# F48.1 · Re-auditoría inicial

Rama: `feature/f48-canonical-coverage` (desde `dev/karmany-core` = `a4b0076`). Bloque **solo de auditoría**: no cambia reglas, datos ni runtime.

## Cómo se obtuvo
- `tools/f48/component_inventory.gd` genera `docs/f48_component_inventory.md`, con una fila por cada uno de los 205 componentes.
  - Comando: `godot --headless --path . -s res://tools/f48/component_inventory.gd`.
  - Estado, hook y «hueco declarado» salen de los contratos runtime vigentes (`*_ability_runtime_service.gd`).
  - Para Losetas, Objetivos y Misiones aplica la misma regla que la auditoría F44.8.
  - «Jugable» indica si el componente entra hoy en los pools **reales** de una partida normal (catálogo runtime y Karmany iniciales). Corrección tras F48.2: antes seguía el contrato y contaba como jugables a B-07 y B-23, que no tienen mazo. Ahora son **68** jugables no FULLY, frente a 77.
- Cuadra con la auditoría oficial F44.8: **14 FULLY · 155 PARTIAL · 36 DATA_ONLY**.

## Prioridad
Orden del roadmap (§8): primero lo alcanzable en una partida MAP41 normal.

| Familia | Jugables no FULLY | No jugables (canonical_pending) |
|---|---:|---:|
| Losetas | 21 | 20 |
| Karmany | 10 | 12 |
| Bestias | 5 | 17 |
| Equipos | 8 | 27 |
| Resonancias | 8 | 27 |
| Objetivos | 8 | 4 |
| Misiones | 9 | 7 |
| Entrenadores | 8 | 0 |
| **Total** | **77** | **114** |

## Grupos de arquitectura (jugables)
Agrupados por el hueco que ya declaran sus contratos, para no duplicar mecanismos.

| # | Grupo | Componentes | Mecanismo que falta |
|---|---|---|---|
| G1 | **Consecuencias de derrota contra Bestia** | B-01, B-07, B-15, B-22, B-23 (descartes), K-02, K-26, R-13 | Selector humano/IA de recursos o carta a descartar al perder. K-02 elige entre evitar retroceso o reducir la pérdida. K-26 ofrece una ventana de pago para cancelar el descarte. R-13 consume la prevención de retroceso. Reutiliza el selector de descarte de recursos ya existente (`AETERNA_RESOURCE_DISCARD`). |
| G2 | Decisión del Dado de Riesgo | K-03, K-11, K-28, R-02, R-05, B-23 (bloqueo) | Decisión de lanzar, con autorización y exclusividad; recompensa única (K-11, K-28). |
| G3 | Filtros de robo de Resonancia | K-04, EQ-05, R-03, R-06, R-22 | Roba N / conserva M, con límite por ronda. |
| G4 | Estado temporal tras Explorar | K-25, EQ-03 | +Poder en el próximo combate y ciclo de vida del trigger. |
| G5 | Eventos de recolección | K-05, K-27, EQ-19 | Evento central de recolección con «una vez por ronda» y elección de conversión. |
| G6 | Disparadores de combate | EQ-02, EQ-08, R-07, R-37, K-24 | Primera +0 por ronda, `resonance_played`, igualdad exacta, exclusividad contra Bestia, repetición de Resonancia. |
| G7 | Legendarios y PvP | EQ-04, EQ-09, EQ-34 | Hook posterior a PvP y combate Legendario. |
| G8 | Losetas jugables | 21 losetas | Certificar cláusula por cláusula (Al explorar, Entrada, Uso posterior, límites). Sus contratos no declaran un hueco: requieren lectura canónica una por una. |
| G9 | Objetivos y Misiones jugables | 8 + 9 | Certificar condiciones y eventos (igual que G8). |
| G10 | Entrenadores | E-01…E-08 | Pasivas, activas y setup con información privada; las más complejas (ventanas y selección). |

## Propuesta
- **F48.2 = G1 (8 componentes).** Es el grupo más frecuente en partida (cada derrota contra Bestia), comparte un único mecanismo y reutiliza un selector ya probado.
- **Orden siguiente sugerido:** G2 → G3 → G4/G5 → G6 → G8/G9 → G7 → G10. Los 114 en `canonical_pending` se tratarán al promoverlos, sin cambio silencioso de canon.

Cada bloque seguirá el contrato del roadmap (§8):
- implementación de los componentes del bloque;
- humano + IA;
- feedback en la interfaz;
- tests por componente;
- regresiones de familia;
- actualización del contrato a `FULLY_EXECUTABLE` o a una disposición justificada.

## Limitaciones
- «Tests» en el inventario cuenta archivos que citan el ID o el nombre; no garantiza cobertura de comportamiento.
- Losetas, Objetivos y Misiones no tienen hueco declarado en código: su análisis cláusula por cláusula se hará al abordar G8/G9.
