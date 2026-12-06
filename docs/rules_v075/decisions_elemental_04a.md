# Decisiones aprobadas — Bloque elemental 4A: Bestias básicas

Fecha: 2026-12-04. HEAD anterior: 464148d83f34eb4fb46c3600a9c3b70eb70726b2. Fuente: [propuestas básicas](elemental_beasts_basic_review.md).
Estado: aprobado para prototipo documental; balance e implementación pendientes. Conservar Defensas, recompensas y penalizaciones impresas de derrota, además de reglas generales vigentes.

## Confirmación del propietario

B-01 Garravol/Vendaval, B-02 Picorroca/Mineral, B-04 Murciélago Bruma/Marea, B-05 Cuernillo Verde/Raíz, B-06 Limo de Runa/Eco: "Apruebo la propuesta completa."
B-03 Raicillo Feral/Raíz: "No considero necesario otra clasificación en los karmany , por ello modifiquemos que si el karmany tiene ventaja elemental con la bestia, está se anula, o si tiene +2 que la bestia también gane +2".
Seis respuestas, ninguna omitida. Para B-03 se toma la primera alternativa expresamente ofrecida: anular la ventaja elemental del Karmany, actualmente +1. Equivale a compensar ese +1 con +1 Defensa a efectos de comparación; se usa anulación, más simple. No introducir +2 ni modificar la matriz global. El resto de su propuesta permanece. La denominación de habilidad es etiqueta documental provisional.

## Datos funcionales aprobados

| ID | Bestia / elemento aprobado | Defensa | Recompensa vigente | Derrota impresa (además de reglas generales vigentes) | Efecto v0.74 | Habilidad aprobada |
|---|---|---:|---|---|---|---|
| B-01 | Garravol / Vendaval | 8 | 1 PL + 2 MN | Descarta 2 recursos básicos a elección | Ninguno | Reflejos de caza: si el Karmany juega una Resonancia ordinaria de Poder impreso +5 o superior, Garravol obtiene +1 Defensa durante ese combate. Determinar al revelar la carta, sin considerar modificadores posteriores; una sola vez. |
| B-02 | Picorroca / Mineral | 8 | 1 PL + 2 MR | Retrocede 1 loseta | Si usaste Dado de Riesgo, gana +2 Poder | Fisura expuesta: si el Karmany lanza legalmente el Dado de Riesgo, el Karmany obtiene +2 Poder adicionales en ese combate, independientemente de la cara definitiva. Es una vulnerabilidad de Picorroca; no autoriza el dado ni altera su resultado. Mantener la cifra original, explicitar destinatario como propuesta de interpretación del texto. |
| B-03 | Raicillo Feral / Raíz | 9 | 1 PL + 2 MN | Pierde 2 MN si tiene; si no, 2 comunes a elección según texto de carta | Si tu Karmany es Recolector, gana +2 Poder | Raíces resistentes: si el Karmany combatiente tiene ventaja elemental contra Raicillo Feral, anular exclusivamente el +1 de esa ventaja durante este combate. No anular la ventaja de Raicillo si este es favorecido, ni otros bonos de Poder, Equipo, Resonancia o habilidad. Sustituye por completo la condición Recolector. |
| B-04 | Murciélago Bruma / Marea | 8 | 1 PL + roba 3 Resonancias y descarta 1 | Descarta 1 Resonancia | Ninguno | Sigilo de niebla: si el Karmany pasa y no compromete Resonancia ordinaria, Murciélago Bruma pierde 1 Defensa durante el combate. Determinar al terminar compromiso; no afecta reacciones expresamente legales ni concede otra carta. |
| B-05 | Cuernillo Verde / Raíz | 9 | 1 PL + 2 MN o 2 EK | Descarta 2 comunes a elección | No puede ser evitada con cartas de movimiento | Embestida contenida: si el Karmany juega una Resonancia ordinaria de categoría impresa Defensa, Cuernillo pierde 1 Defensa durante ese combate. Conservar además su restricción de encuentro: no puede evitarse con cartas de movimiento. No extender esta prohibición a efectos de otra categoría por inferencia; revisar R-21 separadamente. |
| B-06 | Limo de Runa / Eco | 9 | 1 PL + 2 EK | Retrocede 1 loseta | Las Resonancias +0 no suman efectos contra esta Bestia | Amortiguación rúnica: si el Karmany juega una Resonancia ordinaria de +0 impreso, Limo gana +1 Defensa. Sustituye, no acumula, la antigua restricción de +0; los efectos legales de la carta y las conversiones/modificadores aprobados se conservan. No añadir permiso de uso fuera de ventana. |

## Alcance y cuestiones pendientes

- EL-02 conserva +1 para lado favorecido. Excepción B-03: un Karmany Ascua/Vendaval no gana +1 frente a Raicillo; Raicillo sí conserva +1 Defensa frente a Marea/Mineral. Eco y Raíz neutros. No quitar bonificaciones distintas de la elemental (p.ej. Floravia +2 por 1 MN). Desaparece el antiguo +2 a Recolectores. Con P9 frente a D9 y ventaja del Karmany, la habilidad cambia probabilidad de 5/6 a 4/6 sin otros efectos; no concede +1 adicional a Raicillo.
- El comentario sobre no necesitar otra clasificación se registra como dirección de simplificación a revisar: no crear nuevas dependencias de tipos funcionales (Estable/Salvaje/Táctico/Defensivo/Recolector). No se elimina automáticamente la clasificación vigente, pues afecta permisos de Riesgo, Resonancias R-05/R-08 y otras cartas. Auditar dependencias y proponer sustituciones para aprobación antes de retirar datos o cambiar runtime. En particular, no revocar permisos de Riesgo expresamente aprobados.
- B-02: aprobado destinatario del bono +2, Karmany combatiente. No modifica dado ni permiso. B-05 mantiene restricción de evasión; alcance exacto frente a R-21 sigue pendiente. B-06 sustituye restricción antigua de +0 por +1 Defensa, sin acumular ambos. Mantener demás reglas de propuestas aprobadas.
- Distribución de 6 básicas: Raíz 2, Mineral 1, Vendaval 1, Marea 1, Eco 1, Ascua 0. 33/52 criaturas aprobadas (27 vinculables + 6 básicas).
- No ejecutar pruebas Godot ni afirmar balance de partida. Siguiente B-07 a B-14, ocho medias. No fusionar a dev.
