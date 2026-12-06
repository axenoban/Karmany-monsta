# Decisiones aprobadas — Bloque elemental 3B: vinculables N2

Fecha: 2026-12-04. HEAD anterior: cde6f0ffbe31c0d8748bed2808479c9403f12c40. Fuente: [propuestas N2](elemental_n2_review.md).
Estado: aprobado para prototipo documental; balance e implementación pendientes. Este registro sustituye textos incompatibles de v0.74. No modifica runtime.

## Confirmación del propietario

K-10 Brumak/Marea, K-11 Rauk Colmillo/Vendaval, K-12 Nimbara/Marea, K-13 Ferrak/Mineral, K-14 Selenix/Eco, K-15 Lignar/Raíz, K-16 Volcrin/Ascua, K-17 Orial/Eco y K-18 Torkal/Mineral: "Apruebo la propuesta completa." Nueve aprobaciones explícitas, ninguna omitida. Sin cambios a Poder, Defensa, tipo ni adquisición. Brumak conserva la condición N2 en ambos modos de su habilidad según aprobación enviada; no se generaliza a todas las losetas.

## Datos funcionales aprobados

| ID | Karmany / elemento aprobado | Tipo / Poder / Defensa | Obtención vigente | Habilidad de combate aprobada | Pasiva de utilidad |
|---|---|---|---|---|---|
| K-10 | Brumak / Marea | Táctico / 8 / 12 | 3 EK o combate | Dominio de niebla: cuando combate contra Bestias en losetas N2, +2 Poder (conservar); en PvP o vínculo por combate, +1 Poder si Brumak se encuentra en una loseta N2. Un solo bono por combate. | Ninguna |
| K-11 | Rauk Colmillo / Vendaval | Salvaje / 8 / 14 | Solo combate | Caza feroz: puede lanzar voluntariamente Riesgo en los combates legales que lo admitan. Si obtiene 6 definitivo y gana, +1 PL adicional, máximo una vez por partida (conservar). | Ninguna |
| K-12 | Nimbara / Marea | Defensivo / 7 / 12 | 1 EK + 2 MR o combate | Manto de lluvia: una vez por ronda, tras Instinto, si su ajuste definitivo incrementa Defensa enemiga, puede ganar +2 Poder para ese combate. Alternativamente, al perder un combate, puede reducir hasta 2 recursos comunes de la pérdida. Un único uso compartido por ronda; si usó +2, no puede activar protección en esa ronda. Protección no altera retroceso ni agotamiento. | Ninguna |
| K-13 | Ferrak / Mineral | Estable / 9 / 14 | 2 MR + 2 MN o combate | Mandíbula rúnica: +2 Poder contra Bestias medias (conservar). En PvP, +1 Poder si el rival tiene al menos 2 Equipos equipados al declarar combate. No acumula ambos bonos. | Ninguna |
| K-14 | Selenix / Eco | Táctico / 7 / 12 impresa | Solo 1 MN + 2 EK | Eco victorioso: una vez por ronda, después de ganar un combate, roba 2 Resonancias, conserva una y descarta la otra. Sustituye robo de 1; no añade dos cartas netas. | Ninguna |
| K-15 | Lignar / Raíz | Recolector / 7 / 12 | 2 MN + 1 EK o combate | Raíces de apoyo: una vez por ronda, antes del compromiso, obtiene +2 Poder si posee al menos un Karmany en reserva, disponible (no agotado) y de elemento distinto al de Lignar. No activa habilidades de reserva, no acumula por cantidad ni cambia activo. | Conservar conversión de 1 recurso común obtenido mediante Interactuar que explícitamente recolecte. |
| K-16 | Volcrin / Ascua | Salvaje / 8 / 14 | Solo combate | Llamarada de ceniza: puede lanzar Riesgo en combate legal que lo admita. Una vez por ronda, si el resultado definitivo es 5, +2 Poder adicionales (cara 5 pasa de +7 a +9 para este combate, no cambia el dado). Se elimina descarte extra de carta por cara 1; mantener -3 del dado. | Ninguna |
| K-17 | Orial / Eco | Defensivo / 8 / 12 | 3 EK o combate | Guardia lumínica: +2 Poder al defenderse en PvP. Conservar habilidad actual; no se extiende a iniciar PvP ni PvE. | Ninguna |
| K-18 | Torkal / Mineral | Defensivo / 7 / 14 | 3 MR o combate | Caparazón de ruinas: una vez por ronda, al perder un combate, puede descartar 1 Resonancia no comprometida de su mano para evitar tanto la pérdida de recursos comunes como el retroceso de esa derrota, si corresponden. No evita agotamiento, bloqueo, FA ni otros descartes. Si no hay ninguna de ambas consecuencias, no se activa. | Ninguna |

## Interacciones y validación documental

- Brumak: mantiene +2 PvE territorial sin nuevo límite; +1 N2 contra Karmany añade valor en mapa 41 y no se aplica dos veces. Usar loseta del propio Brumak al declarar (en PvP a distancia legal ambos pueden estar en losetas distintas). Marea propuesta por niebla acuática.
- Rauk: elemento Vendaval como hipótesis de depredador rápido, no se ha confirmado arte/lore. Diferencia de Vulkai (solo Bestias, 3/4 +1 y premio) y Volcrin (potencia cara 5). Recompensa K-11 puede coincidir con premio de dado 6 y Oryn bajo límites propios; vigilar PL por combate, no añadir otro PL. No cambiar estadística D14.
- Nimbara: una elección de protección previa al resultado o mitigación posterior, nunca ambas en misma ronda. Ajuste positivo de Instinto ocurre 2/6 sin modificaciones, de modo que oportunidad ofensiva es 1/3 de encuentros que usan dado. No altera el resultado del dado ni cancela ventaja elemental. Protección ampliada desde medias/complejas a cualquier combate con pérdida común, no elimina otras consecuencias. Comparar con Rocerno P6 y Aquaris inicial.
- Ferrak: P11 contra medias, P12 con afinidad favorable; Kael puede llevar a P14 antes de Equipo/Resonancia. Mantener como referencia PvE, medir si su especialidad supera demasiado a Brumak. En PvP premia enfrentarse a rivales equipados sin quitarles equipos, no desactiva efectos; P10 antes de afinidad. Verificar sinergia Dorian.
- Selenix: filtro de recompensa, mano neta +1 (si dos disponibles), sin modificación de defensa ni coste. D12 impresa no habilita vínculo por combate; igual criterio de Mistolin. Diferencia de Mistolin: gana y filtra, no depende de perder. Probar Dorian, Libro y Maelis.
- Lignar: disponibilidad y diversidad de reserva como requisito; P9 con habilidad, P10 favorable, no suma Poder de reserva. Un solo uso/ronda. Mantener pasiva original solo recolección mediante Interactuar (SYS-13), no entrada o victoria. Motiva un segundo Karmany sin reintroducir posturas ni acciones. No se exige Libro II.
- Volcrin: ya no es estrictamente inferior a Rauk por el descarte extra del 1. Con d6 justo, +2 en 5 aporta +1/3 Poder medio adicional en primer uso elegible, sin variar cara 6, costes o premio del dado. No se activa en dado no permitido; el bono es de habilidad al Poder, no conversión/repetición. Comprobar Oryn, Anillo, B-23 y restricciones específicas; no interpretar que la habilidad permite modificar resultado prohibido. No dar otro bono por 6.
- Orial: conserva P10 al defender PvP (P11 favorable), especialización deliberada. No agregar otro efecto sin evidencia; medir oportunidad de defensa por Tregua C y mapa 41. 
- Torkal: pasa de sustituir pérdida de comunes por una carta contra Bestia a evitar ambas consecuencias si corresponden, una vez/ronda y pagando una carta; no protege agotamiento, por lo que Rocerno tiene ventaja distinta. En PvP/vínculo no inventar penalizaciones. Comparar Aquaris (elige una sin pagar; inicial no agotado) y Rocerno (reduce comunes y evita agotamiento). Si protección de retroceso lo deja bloqueado, SYS-04/42.

- Distribución acumulada confirmada: 22 criaturas. Ascua 3, Raíz 4, Mineral 4, Vendaval 3, Marea 4, Eco 4.
- Habilidades de criaturas no vinculadas durante vínculo hostil siguen pendientes; aplicar EL-02, sin importar automáticamente habilidades de un Karmany activo a la Defensa enemiga. Mantener adquisición por pago de Selenix y Mistolin aunque tengan Defensa impresa.
- No se ejecutaron simulaciones ni Godot. Siguiente: K-19 a K-23, cinco N3. Aeterna K-24 es encuentro exclusivo, se diseña después con Bestias y Jefes.
