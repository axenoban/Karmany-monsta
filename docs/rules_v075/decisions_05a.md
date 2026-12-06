# Decisiones aprobadas — Bloque 5A

Fecha: 2026-12-04. HEAD anterior: 39ebbb5275f1b873a473e8fcd54bc1c3a37eaf82.
Fuentes: [conjunto especializado](specialist_boss_set_review.md), [auditoría de clasificaciones](functional_class_dependencies_review.md).
Estado: **6/6 aprobadas para prototipo documental**. El propietario respondió «Apruebo la propuesta completa.» a K-29 Thalvyr, R-41 Convergencia elemental, EQ-37 Égida del Equilibrio, CL-01 eliminación de clasificaciones funcionales, R-08 Resonancia Creciente y EQ-33 Tótem del Guardián. Ninguna omisión.

## Nuevos componentes aprobados
| ID | Carta | Datos | Efecto |
|---|---|---|---|
| K-29 | Thalvyr, Guardián de las Mareas | N3, Marea, Poder 12, Defensa de vínculo 18; vínculo 1 FA + 2 MN o por combate D18; sin clasificación funcional | Corriente ancestral: +3 Poder contra Jefes o Legendarios. Sin bono propio contra básicas, medias, complejas, vínculo o PvP; sin Riesgo natural ni pasiva adicional. |
| R-41 | Convergencia elemental | Ataque, +4 Poder impreso, uso Combate, una Resonancia ordinaria | Contra Jefes o Legendarios, si el Karmany combatiente tiene ventaja elemental, +2 Poder adicional. En otros combates legalmente permitidos, +4 sin extra. No modifica afinidad ni dado, no anula habilidad enemiga. |
| EQ-37 | Égida del Equilibrio | Ancestral, coste 1 FA + 2 MR + 1 EK, fabricación en Forja conforme a regla vigente | Contra Jefes o Legendarios, +3 Poder y reduce en 1 (mínimo 0) el bono positivo de Defensa causado por la habilidad propia del enemigo durante ese combate. Una sola reducción total; no reduce Defensa base, afinidad o Instinto; no cancela otras consecuencias. |

K-29 integra mazo N3 (6), R-41 mazo de Resonancias (41), EQ-37 mazo/mercado de Equipo (37). 29 cartas Karmany: 8 iniciales, 5 N1, 9 N2, 6 N3, 1 encuentro K-24. 24 Bestias, 53 criaturas en total, 28 vinculables y 25 enemigos. No se añade bono oculto de conjunto ni adquisición garantizada. Coste aprobado EQ-37 1 FA+2 MR+1 EK; alternativa de coste menor del análisis no se aplica. Nombres y títulos presentados quedan aprobados. Aeterna permanece igual. Sin Riesgo ni otros efectos, Thalvyr + R-41 + EQ-37 + Libro III = P27 frente a D26+Instinto: 5/6. No es una simulación de adquisición/partida.

## CL-01 — retirada normativa de clasificaciones
Eliminar Estable, Defensivo, Salvaje, Táctico, Recolector y variantes como campos normativos de las cartas Karmany y criterios de reglas. Conservar nivel, elemento, Poder, Defensa si procede, obtención, habilidad individual, pasiva, títulos narrativos e IDs. No eliminar categorías de Resonancia, Equipo o Bestia. Mantener archivos históricos intactos. No retirar campos/enum/datos de runtime hasta auditar consumidores y validar migración.
- Riesgo propio: K-03/K-11/K-16/K-20 según habilidad y modalidad legal; K-28 solo Bestias por habilidad propia. K-29 carece de permiso natural. Otras autorizaciones explícitas de carta, Equipo o Entrenador según su alcance; sin segunda tirada por acumular permisos. Conservar SYS-10 y prohibiciones.
- R-02: +6, descarte posterior, autoriza Riesgo si no tiene permiso propio en el encuentro; conservar prohibición de repetir/modificar ese dado y demás texto.
- R-05: +6 solo PvP legal, descarte adicional si pierde; permite Riesgo incluso sin permiso propio, no combina con otro permiso en ese PvP.
- R-40: conservar reacción +4 si pierde por 4 o menos o autorización alternativa de Riesgo incluso sin permiso propio; ese dado no puede repetirse/modificarse. No cambiar ventanas ni convertir en ordinaria.
- E-08 Oryn: permiso explícito mediante activa, conservación de conversión 1/2 a 3 y pasiva/límites. No depender de clase. Preservar restricciones; pendientes previamente identificadas de Vulkai fuera de Bestias y paridad de Oryn contra Aeterna no se resuelven por inferencia.
- B-03, B-07, B-20 ya reconciliadas; no reabrir. 

## Reglas de reemplazo aprobadas
| ID | Componente | Texto normativo |
|---|---|---|
| R-08 | Resonancia Creciente | Ataque, +3 impreso, uso Combate. Obtiene +2 Poder adicional si el Karmany no utiliza el Dado de Riesgo durante ese combate. Determinar al fijar resultado final; no cambia valor impreso. |
| EQ-33 | Tótem del Guardián | Avanzado, coste 2 EK+2 MR. +2 Poder contra Bestias cuando el elemento de la Bestia tiene ventaja elemental sobre el Karmany activo. No cancela +1 Defensa enemiga ni otras habilidades. |

R-08 amplía elegibilidad; EQ-33 puede coincidir con afinidad desfavorable. Medir balance, no aplicar restricciones adicionales. El registro sustituye textos históricos incompatibles. Pendientes: interacción y ventanas (incluido Velo y R-40), conducta de no vinculados, Oryn/Vulkai, auditoría exhaustiva runtime, pruebas y balance. Sin integración dev ni modificaciones Godot.
