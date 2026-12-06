# Revisión v0.75 — Bloque 1D: mapas, economía, puntuación y material

**Enmienda 10C:** [decisions_10c.md](decisions_10c.md) sustituye SYS-44 y seguimiento de visibles de SYS-40; HU-02 resuelve SYS-42 con excepción de imposibilidad únicamente sin coexistencia. Agotamiento y procedimiento de llamada pendientes 10D.

**Enmienda posterior 10B-R:** huida obligatoria y ocupación exclusiva ([decisions_10br.md](decisions_10br.md)). SYS-42 permanencia sin salida entra en conflicto con ocupación exclusiva si hay coincidencia de ocupantes; resolución HU-02 pendiente, no inferir excepción ni teletransporte. Ver [10C](occupancy_escape_binding_10c_review.md).

**Enmienda posterior 9B:** [decisiones_09b.md](decisions_09b.md) sustituye SYS-31 por azar dentro de nivel provisional para pruebas, resuelve asientos MP-02, preparación, visibles, desempate y cierre. No aplicar cuotas de distribución controlada ni registro personal nuevo rechazado.

Fecha: 2026-12-03. Fuentes: Libro de Reglas v0.74; Auditoria_Karmany_Forja_v074.xlsx, Sistemas y material; decisions_01a.md, decisions_01b.md y decisions_01c.md.
HEAD previo verificado: 90edc44b709bab3e654ad9fe048729797a3a5b9c. Alcance exclusivamente documental.

## Decisiones aprobadas por el propietario (selecciones literales)

| ID | Componente | Selección | Reconciliación / impacto |
|---|---|---|---|
| SYS-30 | Mapa compacto | D. Considero que se queda muy corto para todo lo que ofrece el juego, puede quedar como un modo adicional pero el definitivo y modo base será de 41 losetas | Mapa 41 es modalidad principal y definitiva de referencia, también para 2–3 jugadores. Mapa 22 queda como modo adicional, no eliminado. No fija una nueva distribución interna para el compacto; conservar provisionalmente montaje v0.74 hasta revisión comparativa. Actualizar ficha técnica, preparación, ejemplos, guía de aprendizaje y testeo. |
| SYS-31 | Mapa 41 | D. La idea principal era la opción B, pero elegire A pensando en un analisis posterior de cual seria la mejor opción, un mapa fijo o uno aleatorio | A provisional: distribución funcional controlada vigente y plantilla gráfica por sectores. Registrar preferencia inicial por B (azar completo por nivel) y estudio pendiente entre fijo, azar controlado y azar completo; no fijar posiciones exactas sin aprobación. |
| SYS-32 | Duración | A. Conservar las duraciones actuales y evaluar nuevamente después de las pruebas de balance. | 22: 7/8 rondas; 41: 8/9 rondas. No cambiar tiempos estimados ni afirmar duración real. |
| SYS-33 | Carrera de Legado | A. Conservar las metas actuales y recalibrarlas mediante partidas de prueba. | 22 PL en mapa 22 y 25 PL en mapa 41 como metas oficiales; preservar variantes existentes. Corona inmediata SYS-18 puede activar cierre al fin de ronda. |
| SYS-34 | Objetivos públicos | A. Conservar la reclamación al final del turno, distinguiendo las condiciones históricas de las que exigen mantener un estado actual. | Un ganador por objetivo; diferenciar hechos acumulados de estados actuales según cada carta. Revisar textos y contadores de cada OP. |
| SYS-35 | Hitos | A. Conservar los cinco hitos y sus puntuaciones. Registrar permanentemente cada uno al completarlo. Los Equipos obtenidos sin crearlos no activan hitos de creación. | N2 1 PL, N3 2 PL, avanzado creado 1 PL, ancestral creado 2 PL, Libro III 3 PL; total 9 PL. Liberar/revincular o descartar/recuperar no reinicia un hito. |
| SYS-36 | Desempate | A. Conservar el orden actual y la victoria compartida si todos los criterios coinciden en una partida casual. | Objetivos, misión, nivel de Libro, Karmany vinculados, recursos; empate casual compartido. Conservar regla de torneo v0.74 salvo futura decisión. |
| SYS-37 | MN | A. Conservar sus usos y evaluar el excedente real antes de modificar la economía. | Sin conversiones universales nuevas ni ajustes de costes. |
| SYS-38 | MR | A. Conservar costes y producción actuales hasta comprobar si existe escasez real. | Libro II/III consumen 5 MR acumulados; medir competencia con Equipo. |
| SYS-39 | EK | A. Conservar los costes actuales y comprobar mediante pruebas si la competencia por EK genera decisiones interesantes o bloqueos excesivos. | 6 EK acumulados en Libro II/III; medir vínculos y Equipos pospuestos. No alterar reducción de FA SYS-14. |
| SYS-40 | Tableros y marcadores | A. Integrar la mayor cantidad de controles mediante casillas y espacios en los tableros existentes, usando fichas adicionales solo cuando sean necesarias. | Incluir ronda/primer jugador, usos únicos, cinco hitos, estados de criaturas, límites de Tregua y entrada, mercado y seguimiento de visibles. Es criterio de maquetación, no arte final ni cantidades definitivas. |
| SYS-41 | Santuario tras Aeterna | B. Desactivar todas las funciones del Santuario después de derrotar a Aeterna. | Tras victoria única no se puede volver a desafiar, cobrar Sintonía pendiente ni Sintonizar. No se ha aprobado convertir la loseta en obstáculo: movilidad física según reglas generales. Beneficios ya recibidos no se revierten. |
| SYS-42 | Retroceso sin salida | A. Permanecer en la loseta actual, aplicar las demás penalizaciones y respetar sus restricciones de bloqueo. | Cierra el caso límite de SYS-22; no activar entrada ni Uso posterior por permanecer. |
| SYS-43 | Supervivencia | A. La recolección doble consume una acción Interactuar y solo puede realizarse si el Uso posterior de la loseta actual permite recolectar. | Mantener elegibilidad SYS-24 y límite de una vez/ronda. Si está bloqueada o no permite recolectar, esta opción no es legal; alternativa de acción adicional restringida. |
| SYS-44 | Visibles | A. Permitir solo un Karmany visible por loseta. Si ya existe uno, debe resolverse su disponibilidad antes de revelar otro. | No duplicar visibles por Llamar, vínculo guiado u otro efecto. Se mantiene caducidad normal y disponibilidad pública; precisar política de sustitución/rechazo, agotamiento y efectos obligatorios sin inventar penalidades. |

## Interacciones y límites

- SYS-30/31/32/33: dar prioridad al mapa 41 en pruebas a 2/3/4 jugadores, 8 y 9 rondas, y Carrera de 25 PL. Mapa compacto sigue disponible como formato adicional (7/8 rondas, 22 PL). El mayor espacio puede reducir encuentros PvP con pocos jugadores y aumentar oportunidades de explorar; vigilar Dorian, Alderion, Saira, disponibilidad de talleres y losetas, distancia de cada inicio al centro. No se ha decidido distribución de losetas/inicios para 2/3 ni plantilla exacta. Comparar mapas fijos, azar por nivel y azar controlado manteniendo el resto constante.
- SYS-16/41: el premio híbrido solo funciona mientras Aeterna no haya sido derrotada. Los visitantes posteriores pierden el incentivo de Sintonía una vez vencida. Con SYS-14/15 y movimientos gratuitos puede acelerar carrera por el centro; comprobar impacto por asiento, FA, rondas de victoria y número de visitantes sin recompensa. Sigue pendiente el orden fino del cobro en la primera llegada que genera un intento inmediato: SYS-41 B no seleccionó la cláusula de cobro anterior de opción A. No asumir una nueva ventana. 
- SYS-34/35/36: los hitos son personales e inmediatos, los objetivos públicos se reclaman al fin del turno y la misión mantiene su recompensa v0.74 (4 PL + 1 FA). Distinguir histórico de estado actual, sin contabilizar una segunda vez al sustituir o readquirir. Precisar si el criterio de desempate Karmany vinculados cuenta posesión actual o historial durante la revisión de objetivos.
- SYS-37–39: conservar ingresos y usos de recursos comunes salvo modificaciones expresamente aprobadas (recolección SYS-13 y FA SYS-14). Registrar obtención y gasto por fuente, no solo saldo.
- SYS-40: la cartilla debe corregir las caras del Dado de Riesgo y la secuencia de Instinto; adaptar ayudas, diagramas y guías. Mantener guía Aprendiz no puntuable, inventario de marcadores y cantidades de fichas sujeto a prueba. No producir arte ni componentes físicos aún.
- SYS-42/43: permanecer sobre Bestia no autoriza Interactuar. Una acción adicional de Supervivencia sigue sin poder Explorar ni entrar a bloqueadas. Si no existen acciones legales con utilidad, registrar el caso para futuro rediseño de derrota.
- SYS-44: la limitación de un visible debe respetarse incluso con Lyra y vínculo guiado. Mantener elección de vincular el visible existente; aún falta definir un reemplazo voluntario y efecto que obligaría a revelar sobre visible anterior. No se considera aprobada la opción B del cuestionario.
- SYS-28 sigue condicionado (C provisional; A si perjuicio drástico confirmado). SYS-19 y SYS-22 son provisionales hasta rediseño de combate/derrota. SYS-31 también provisional hasta estudio de mapa. Otras ambigüedades abiertas: recuperación de iniciales tras sustitución, persistencia de bonos al cambiar activo, efectos encadenados de movimiento gratuito, antigüedad de mercado y desempate de cartas iniciales, orden de cierre y efectos especiales. Revisar en los bloques correspondientes.
- Acumulado: 44 IDs registrados, 43 no condicionados (incluyen reglas provisionales y decisiones de conservar/testear), 1 condicionado (SYS-28). No son 44 modificaciones de mecánica ni 44 reglas validadas. Sin tests ejecutados ni cambios en runtime, canon v0.74 o ramas estables.

## Validación propuesta

1. Priorizar 41 losetas con 2/3/4 jugadores; medir distancia a centro, densidad de PvP, fuentes de Bestias/Talleres/Vínculos, turnos útiles y duración. Comparar plantillas, semillas y asientos, manteniendo reglas iguales.
2. Verificar fin de turno y ronda, Carrera, hitos, Corona, misión, objetivos y desempate con estados que cambian durante el turno.
3. Simular economía por entrenador y tipo de recurso, momento de primer N2/N3, Libro III, primer intento de Aeterna, PL por fuente y visitantes del Santuario antes/después de su derrota.
4. Probar Supervivencia con loseta recolectable/no recolectable/bloqueada, sin destino de retroceso, y con cero/una/dos cartas disponibles para Llamar y vínculo guiado.
5. Preparar esquemas de mesa y ayudas una vez cerradas las reglas y los componentes; evaluar carga de marcadores y máximos reales.

Siguiente: bloque 2 Entrenadores E-01–E-08, con sus pasivas, activas, preparación e interacciones. No cambiar misiones hasta su revisión específica salvo identificar dependencias.
