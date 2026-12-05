# Bloque 11A — validación normativa y preparación de pruebas v0.75

Fecha: 2026-12-05. Base: decisiones aprobadas hasta [10D](decisions_10d.md), maestro y catálogos de esta rama. Esta es evidencia documental y protocolo de pruebas, no una simulación de partida ni aprobación de MAT-01/PR-01. Tregua C provisional, 6C pendiente, VC-02B sin techo, azar por nivel. No tocar runtime ni ramas estables.

## 1. Verificación ejecutada
Comprobación programática de las filas obtenidas del remoto y de invariantes de texto/IDs (no validación funcional de Godot). Resultado 14/14:
| Comprobación | Resultado |
|---|---|
| 53 criaturas, K-01–29/B-01–24 | PASS |
| 41 Resonancias, R-01–41 | PASS |
| 37 Equipos, EQ-01–37 | PASS |
| 8 Entrenadores, E-01–08 | PASS |
| 41 losetas, IDs por anillo | PASS |
| 12 objetivos y 16 misiones sin duplicados | PASS |
| 20 O / 11 R / 10 U | PASS |
| 16 básicos / 12 avanzados / 9 ancestrales | PASS |
| 6×6 afinidades: 2 ventajas, 2 desventajas, 2 neutrales cada fila; sin ventaja mutua | PASS |
| Seis losetas guiadas en Al explorar y Uso posterior | PASS |
| R-19 recupera ordinaria; R-30 consulta sin visibles | PASS |
| Rocerno, Torkal y Lignar sin condición de agotamiento | PASS |
| Tregua C provisional, 6C pendiente, VC-02B sin techo, mapa aleatorio por nivel | PASS |
| Sin agotamiento y búsqueda atómica en documento maestro | PASS |
Matriz EL-02: 36 pares ordenados, 12 ventajas, 12 desventajas, 12 neutrales (incluidos iguales); ningún par con ventaja mutua. Esto verifica estructura, no equilibrio real. 29 cartas Karmany (28 vinculables y K-24 encuentro), 24 Bestias/Jefes, 41 Resonancias, 37 Equipos, 8 Entrenadores, 12 Objetivos, 16 Misiones: 167 cartas de juego. 41 losetas = 4+18+12+6+1. Mantener 4 ayudas y 8 guías como material adicional de referencia, sin fijar formato físico. No incluir 6C. Eliminar fichas de agotamiento y revelador/caducidad Karmany. Las ofertas visibles del mercado de Equipos son independientes y permanecen.

## 2. Pendientes genuinos de cierre
- B-24 Eco de Aeterna: decisión 4D conserva bono particular histórico de Libro III y regla general +2 contra Jefes, deja acumulación para reconciliar en pruebas. Falta determinar si una sola mejora de Libro III aporta +2 total o dos fuentes suman +4. No fijar por inferencia. Recomendación de sencillez: +2 total (regla común), mantener descarte previo y todos los demás campos. Caso focal con ambas lecturas; no computar un único resultado de partida hasta que se decida o se etiquete variante experimental. ID de decisión propuesta VAL-01.
- 6C permanece pendiente, en particular R-47 necesita adaptarse a VN-03; ME-M2 conserva requisito histórico hasta revisar disponibilidad +0. No desbloquear la expansión ni introducir efectos ahorradores de acciones por inferencia.
- MAT-01: inventario de referencia 167 cartas, 41 losetas, 4 tableros personales, 1 central, 4 peones, dos D6, 4 ayudas y 8 guías; confirmar distribución funcional (un activo, hasta dos reservas según Libro, tres Equipos, recursos, hitos, usos, mercado 3), sin registro de visitas, agotamiento ni Karmany visibles; cantidades de recursos/PL y marcadores, geometría de mapa y arte final pendientes. Propuesta de cierre documental, no impresión definitiva. 
- PR-01: aprobar protocolo de pruebas de este documento (casos focales primero y partidas después), con resultado de combate y vínculo actualizado 10C/10D; no aprobar equilibrio por anticipado. B-24 y cualquier ambigüedad hallada deben resolverse o identificarse como variante de prueba antes de partidas.
- Riesgo de diseño que exige medición, no nueva regla: ocupación exclusiva puede concentrar bloqueo en accesos; Supervivencia exige derrota contra Bestia ese turno y no soluciona por sí sola encierro solo por jugadores; la huida puede acercar a un objetivo de estado sin beneficio de entrada (permitido). Medir, no inventar rescate.
- Validación digital posterior: runtime todavía no es v0.75; revisar autoridad de combate, privacidad del defensor, cambio de activo, ocupación transitoria y origen reservado, selección privada de candidatos y transacción de vínculo, guardado sin visibles/agotamiento, consumidores de estados y catálogo. No modificar código ni usar simulador incompleto como evidencia.

## 3. Matriz de casos focales
Todos los siguientes son casos preparados, NO ejecutados en mesa ni Godot. Cada caso debe fijar mazos/manos/dados/posición inicial y registrar resultado real frente a esperado. Las condiciones numéricas indicadas son fixtures, no estadísticas nuevas de cartas.
| ID | Caso | Resultado esperado |
|---|---|---|
| SET-01 | Preparación 2/3/4 jugadores, mapa41 | 4 inicios visibles, dos opuestos en 2, libre sorteado en 3, todos en 4; 18/12/6 ocultas aleatorias por nivel, centro; recursos, mano y mulligan/bonos RG-01 correctos. |
| SET-02 | Mazo pequeño/agotado y mercado | Reciclar solo descartes elegibles; tres espacios de nivel fijo, reposición y renovación solo si continúa partida. No duplicar carta ni activar hito de creación por premio. |
| EL-T01 | Ascua vs Raíz y vs Mineral, y Ascua vs Vendaval | +1 solo a lado favorecido, neutral cero; sin doble penalización. En PvE/vínculo ventaja enemiga +1 D; PvP ventaja +1 P. |
| EL-T02 | Libro I con activo y reserva de elementos distintos, derrota previa | Ambos elegibles para siguiente combate legal; cambio gratuito fuera de resolución, sin recuperar usos. No tercera criatura en I. |
| EL-T03 | Libro II con 3 vinculados y activo cambiado tras bono Zephyr | Capacidad 3; bono propio pendiente se pierde, no se transfiere ni recupera uso. No cambiar durante resolución salvo R-31. |
| EL-T04 | Lignar con reserva de elemento distinto vs igual | +2 una vez/ronda solo en primero; no exigir estado de fatiga. |
| VC-T01 | Compromiso PvE/vínculo, Instinto=5 | Comprometer antes de lanzar; +1 D, no reabrir elección; empate final gana jugador. |
| VC-T02 | PvP empate, un Velkar y dos Velkar | Empate defensor; un Velkar ve compromiso del rival, dos simultáneos; no revelar mano entera. |
| VC-T03 | Jefe, Velo EQ-18, R-12 (+8 total) y R-41 (+6 con ventaja) | 14 Poder de Resonancias, sin cap; ambas ordinarias comprometidas juntas, ninguna tercera/reacción. |
| VC-T04 | R-37 impreso 0, conversión +4, Guante +2, Prisma +2 | Una sola conversión (Maelis/Eryndra), mejoras independientes; comprobar aportes según texto y sin confundir impreso con modificado. |
| VC-T05 | Riesgo 1/2/3/4/5/6, R-39/EQ-07, Oryn y Drakmaw | Caras según maestro, una repetición o conversión legal, respetar prohibiciones; no segundo dado; protección EQ-15 no cambia cara. |
| VC-T06 | R-40 cierre con margen elegible y empate atacante PvP | +4 total o Riesgo no lanzado, no ambas opciones, no reapertura/segunda reacción. |
| OC-T01 | Mover hacia otro jugador sin permiso/ronda 1/iniciativa gastada | Ilegal antes de consumir/mover; no atravesar ni compartir. |
| OC-T02 | Entrada autorizada a Bestia y derrota | Retorno al origen reservado; loseta revelada y bloqueante, penalizaciones impresas, sin entrada ni agotamiento. |
| OC-T03 | Combate estacionario, nuevo enemigo, todas salidas cerradas | No iniciar si derrota generaría coexistencia sin evacuación; no pagar/revelar/comprometer; otras acciones legales posibles. |
| OC-T04 | Derrota estacionaria con una o varias salidas | Perdedor elige una revelada adyacente libre obligatoriamente; no huida a ocupada/oculta/bloqueada, sin costes/bonos. |
| OC-T05 | PvP adyacente con y sin salida | Ganador permanece, perdedor huye si hay salida; si no, permanece exclusivamente por imposibilidad; 2 PL y robo cruzado, sin saqueo ni fatiga. |
| OC-T06 | PvP autorizado sobre misma loseta | Garantizar salida para cualquier resultado antes de iniciar; solo vencedor queda; nunca coexistencia al concluir. |
| OC-T07 | Iniciativa y defensa PvP | Una acción por ataque; una iniciativa/ronda, defensa no la consume; acción restante legal, no segundo ataque. |
| OC-T08 | Huida a Santuario libre | Sin Sintonía, entrada, pasiva Saira, Zephyr, R-23 o cadena; estado de posición real para objetivos; primera llegada voluntaria aún pendiente. |
| OC-T09 | R-21 evade Bestia legal vs Cuernillo/Jefe | Evasión solo donde permitida, conserva origen, sin victoria, premio ni entrada. |
| VN-T01 | Llamar ordinario con 1 y con 2 acciones | Con 1 no inicia; con 2 consulta hasta 2 y consume 1, si intento legal consume segunda en misma resolución; desistir devuelve candidatos, sin visible. |
| VN-T02 | Lyra declara activa, elección extra o descuento | Una acción total, un uso/ronda; mira adicional o descuenta 1 común, no ambos ni FA; sin reinicio por fallo. |
| VN-T03 | Vínculo guiado en las seis losetas | Elegir Al explorar o Uso posterior, hasta 2 candidatos del nivel, intento inmediato incluido, un guiado/turno independiente de llamada; opciones alternativas intactas. |
| VN-T04 | R-30 con llamada normal, Lyra y desistimiento | Consulta 3 (hasta 4 con Lyra extra), 1 EK si no se intenta; no en guiado, no EK por fallo, no acción adicional. |
| VN-T05 | Vínculo por pago y R-33/EQ-28/32 | Solo métodos legales, recursos comunes descontables, sin negativos/FA ni descuento de acción; robo tras éxito si aplica. |
| VN-T06 | Vínculo por combate iguala Defensa o falla | Éxito incorpora y aplica hito si corresponde; fallo consume acción/cartas y devuelve objetivo al fondo, entrenador permanece, sin agotamiento; pago imposible no es combate. |
| VN-T07 | Capacidad llena y sustitución de inicial/no inicial | Máximo 2/3 según Libro; sustituido al fondo de su mazo; inicial fuera de búsquedas; hitos no se repiten. |
| AG-T01 | Derrotas PvE/PvP/vínculo/Aeterna con inicial o no inicial | Ninguno agota; respetar huida/costes/cartas y límites; volver a elegir para otro encuentro legal. |
| AG-T02 | Rocerno y Torkal, penalización común/carta/FA/Riesgo | Rocerno reduce hasta2 comunes y roba1 una vez/ronda en PvE; Torkal descarta 1 no comprometida y evita comunes y hasta1 descarte impuesto por derrota, no FA/propio/Riesgo/huida; sin consecuencia aplicable no activa. |
| AG-T03 | R-19/R-36 y recuperación por Umbrio/EQ-35 | R-19 PvE, R-36 PvP, recuperan ordinaria si existe al cierre, cupo reacción; no duplicar ni repetir efecto. |
| AG-T04 | Rodeado, pierde contra Bestia bloqueante | RG-07 solo si no hay salida libre ni oculta legal y derrota ese turno; una vez/ronda, opciones legales existentes, no teletransporte. |
| EQ-T01 | Taller N1/N2/Forja, Nara y consulta fija | Nivel permitido, costes, tres espacios, consulta/renovación del nivel fijado; premio no es fabricación. |
| EQ-T02 | Forja y Taladro, primera obtención FA tras crear | Conversión Forja 2 comunes→1FA una vez/jugador/partida; Taladro +1FA una vez/partida por fuente legal; no misión ni Sintonía. |
| BOS-T01 | Cueva/Fisura elige Compleja o Jefe | Elegir antes de revelar; premio impreso Jefe sin FA extra de Cueva; cap propio de FA de loseta, no de premio/Equipo. |
| BOS-T02 | B-24, Libro III | Verificar descarte previo aun si gana, mano vacía legal; registrar +2/+4 como variantes pendientes VAL-01; no resolver acumulación por inferencia. |
| SAN-T01 | Primera llegada legal al Santuario con Libro III | Sintonía antes del eventual intento al explorar, 1FA solo si primer visitante la elige, sin duplicar robo; Mover requiere acción para desafío. |
| SAN-T02 | Aeterna, Riesgo o impreso>=5, EQ-37 | +2 D una vez por condición de habilidad, Égida reduce hasta1 de ese bono; no base/afinidad/Instinto; 1FA cada intento. |
| SAN-T03 | Victoria/derrota Aeterna y huida | Victoria 8PL y premio aprobado, no victoria automática; tras victoria desactivar todas funciones. Derrota paga FA y penalizaciones, retorno/huida HU-01/02, sin fatiga. |
| PL-T01 | Cinco hitos, Corona y Equipo de premio | Hitos 1+2+1+2+3 una vez; Corona +3 inmediata una vez con Libro III; premio no crea Equipo. |
| PL-T02 | Objetivos/misiones tras huida y defensa PvP | Estado de posición real sí; huida no cuenta como Mover/Explorar; OP-C03 defensa reclamable próximo turno; misión una por jugador. |
| PL-T03 | Meta Carrera alcanzada y desempate | Completar ronda, misma cantidad de turnos, máximo PL; desempate RG-03; no renovar mercado ni rotar tras final. |

## 4. Protocolo de balance propuesto
Fase A: casos focales deterministas en mesa/prototipo, anotar primer fallo, no variar reglas durante una ejecución. Cualquier discrepancia de canon se resuelve explícitamente antes de probar balance. Fase B: partidas exploratorias 2/3/4 en mapa41, azar por nivel y Tregua C; 8 rondas fijas como primer control comparativo dentro de variantes aprobadas, después 9 rondas y Carrera 25 PL. Para cada tamaño, propuesta de al menos 2 partidas iniciales de detección (6 en total, no muestra estadística suficiente); después ampliar con semillas/asientos/entrenadores rotados según datos. Fase C: compacto22 secundario; comparar mapa controlado o Tregua A solo si los datos justifican y en variante separada, nunca cambiar baseline silenciosamente. 6C fuera de todas las primeras pruebas, VC-02B sin techo. No fijar geometría final: usar maqueta de prueba documentada con coordenadas, adyacencias y semilla/orden de losetas; no declarar plantilla canónica.
Registrar por partida: ID, versión/commit, modalidad, jugadores y asiento, semilla u orden de cada mazo/loseta, duración, entrenador y misión, PL por fuente y final, ronda de primer N2/N3/Libro II/III, intentos/éxitos de vínculo por método, acciones y recursos gastados, diversidad de elementos vinculados (1–3 según capacidad), elecciones de activo por combate y proporción favorecido/neutral/desfavorecido, frecuencia de cambiar activo y repetir el mismo, mano/recursos, usos de habilidades, ocupación y turnos sin acción útil, Tregua/duelos/defensas/huida, acceso Taller/Forja/Santuario, Jefes/Aeterna, errores y observaciones de diversión. No imponer diversidad como requisito ni aumentar capacidad; evaluar si ventaja elemental ofrece elección real frente a Poder base. Medir MAELIS +0/ME-M2 y Lyra bajo nuevo vínculo. Comparar PL/acción y fuentes, no atribuir diferencia solo a una regla si cambiaron múltiples variables.
Resultados y métricas pendientes de ejecución. Recomendaciones de número de partidas y orden son protocolo, no reglas de juego ni umbrales aprobados. No inventar medias de PL ni tiempos. Revisión de resultados con propietario antes de cambiar cifras, Tregua, mapa o 6C.

## 5. Criterio de cierre
10D consolidado. MAT-01 y PR-01 requieren cierre explícito, VAL-01 decisión B-24; 6C y equilibrio pendientes. No pasar a implementación Godot ni integrar a dev sin validación. El siguiente trabajo es cerrar estos puntos, preparar ayudas de juego y ejecutar casos focales. No se ha ejecutado partida ni test de Godot.
