# Decisiones aprobadas — Bloque elemental 3A: vinculables N1

Fecha: 2026-12-04. HEAD anterior: dc9e9117a6379a3057007451a38c3ea16d8c6fcb. Fuentes: [propuestas N1](elemental_n1_review.md), [EL-02 e iniciales aprobados](decisions_elemental_02.md).
Estado: aprobado para prototipo documental; balance e implementación pendientes. Este registro sustituye los datos y habilidades incompatibles del catálogo v0.74. No modifica el runtime.

## Confirmación del propietario

- K-05 Floravia / Raíz: Apruebo la propuesta completa.
- K-06 Brisu / Vendaval: Apruebo la propuesta completa.
- K-07 Rocerno / Mineral: "como no tiene una paiva que le d poder como otros karmanys, podemos modificar su poder base de 5 a 6"
- K-08 Mistolin / Marea: "modifiquemo poder base a 6 y defenza de vinculo a 9"
- K-09 Verdan / Raíz: Apruebo la propuesta completa.

Cinco decisiones completas. En K-07 y K-08 se conservan el resto de la propuesta, el tipo, nivel, elemento, habilidad, pasiva y obtención. Interpretación explícita: Mistolin conserva adquisición exclusiva por 2 EK, y su Defensa 9 impresa no autoriza combate de vínculo. El propietario no pidió modificar su método de adquisición. Si quiere habilitar ese combate, requiere confirmación específica.

## Datos funcionales aprobados

| ID | Karmany / elemento aprobado | Tipo / Poder / Defensa | Obtención vigente | Habilidad de combate aprobada | Pasiva de utilidad |
|---|---|---|---|---|---|
| K-05 | Floravia / Raíz | Recolector / 5 / 8 | 2 MN + 1 EK o combate | Vitalidad de raíces: una vez por ronda, antes del compromiso de Resonancia, puede gastar 1 MN que ya posea para ganar +2 Poder en ese combate. No usar recursos de la recompensa de ese combate. PvP/PvE/vínculo. | Conservar +2 MN adicionales en primera recolección válida de MN por ronda (SYS-13). |
| K-06 | Brisu / Vendaval | Táctico / 5 / 8 | 2 EK o combate | Reflejo veloz: una vez por ronda, tras revelar las Resonancias comprometidas en PvP o fijar Defensa por Instinto en PvE/vínculo, antes de Riesgo y resolución final, puede descartar 1 Resonancia no comprometida de su mano para ganar +2 Poder. No juega esa carta ni aplica su texto/Poder impreso; no sustituye la Resonancia comprometida. | Conservar mirar 1 oculta adyacente después de explorar una loseta N1. |
| K-07 | Rocerno / Mineral | Defensivo / 6 / 9 | 2 MR + 1 MN o combate | Coraza pétrea: una vez por ronda, al perder un combate, reduce hasta 2 recursos comunes de la pérdida y evita su propio agotamiento si correspondiera. Mantener retroceso, bloqueo y demás penalizaciones. No afecta FA. Un uso compartido; no recuperar otra criatura agotada. | Ninguna; protección de recursos anterior integrada en habilidad. |
| K-08 | Mistolin / Marea | Táctico / 6 / 9 impresa | Solo 2 EK | Velo de niebla: una vez por ronda, después de perder un combate en el que jugó una Resonancia ordinaria, roba 1 Resonancia. No recupera la carta utilizada ni cancela penalizaciones. | Conservar filtro una vez por ronda al robar Resonancias: roba 1 adicional y descarta 1. Puede aplicarse al robo de la habilidad si aún disponible. |
| K-09 | Verdan / Raíz | Estable / 6 / 9 | Solo combate | Fortaleza natural: una vez por ronda, si elige no comprometer Resonancia ordinaria, gana +1 Poder para ese combate. Las reacciones expresamente legales conservan su ventana; no se añade otra carta ordinaria. | Ninguna. |

## Interacciones revisadas estáticamente

- Floravia: P5 +2 por 1 MN antes de compromiso +1 si favorable = P8, sin otras fuentes. +2 MN de pasiva solo en recolección explícita válida, no entrada ni recompensa. No financiar el combate con premio todavía no obtenido.
- Brisu: una carta no comprometida se descarta como coste, no como Resonancia jugada; +2 después de revelar en PvP o Instinto en PvE/vínculo, antes de Riesgo y resolución. No sustituye carta ordinaria. Ventanas relativas a R-35/R-40 por reconciliar; el defensor humano debe poder elegir en futuro.
- Rocerno: P6 (antes 5), D9 y 2 MR+1 MN o combate. P7 cuando tiene afinidad favorable. Su habilidad reduce hasta 2 comunes y evita su propio agotamiento una vez/ronda; retroceso, bloqueo, FA, descarte y demás consecuencias no se cancelan. No restaurar otra criatura agotada. Comparar con Aquaris, Terrakor y protecciones equipadas; el incremento de Poder es relevante incluso cuando no pierde.
- Mistolin: P6/D9 (antes P5/D8), conserva pago 2 EK sin combate. Aumentar Defensa por sí solo no aumenta coste ni dificultad de acceso. Medir atractivo frente a otras criaturas N1/N2. Tras derrota habiendo jugado carta ordinaria, roba 1; si filtro disponible puede robar 2 y descartar 1, no recupera la misma carta ni anula penalización. El efecto no es dos cartas netas. Resolver límites y orden de consecuencias conforme a reglas generales.
- Verdan: P6 +1 sin carta ordinaria una vez/ronda +1 afinidad favorable = P8; no confundir pasar carta con prohibir todas las reacciones. No concede Resonancia adicional.
- Distribución acumulada confirmada: 13 Karmany, Raíz 3; Ascua, Mineral, Vendaval, Marea y Eco 2 cada uno. No forzar simetría futura sin identidad temática.
- Afinidad de no vinculados según EL-02; no importar automáticamente habilidades de criaturas vinculadas al enemigo. Pendiente resolver conducta durante vínculo hostil.
- No hay simulación de partidas ni ejecución Godot. Próximo bloque K-10 a K-18 (9 N2). Conservar el resto del catálogo hasta nuevas decisiones.
