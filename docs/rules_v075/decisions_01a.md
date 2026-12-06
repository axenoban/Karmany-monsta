# Karmany Monsta: Forja de Resonancia — registro de decisiones v0.75

**Enmienda 10C:** [decisions_10c.md](decisions_10c.md) elimina excepción posicional SYS-04; ninguna habilidad evita huida. SYS-02 límite llamada se conserva, procedimiento sin visibles pendiente 10D. Agotamiento pendiente.

**Enmienda posterior 10B-R:** huida obligatoria y ocupación exclusiva ([decisions_10br.md](decisions_10br.md)). SYS-04 permite históricamente permanecer en bloqueada por protección; la ocupación exclusiva y huida obligatoria requieren resolver HU-03 antes de aplicar. Ver [10C](occupancy_escape_binding_10c_review.md).

**Enmienda 9C:** RG-05 en [decisions_09c.md](decisions_09c.md) cierra SYS-06: inicial sustituido vuelve al fondo del mazo inicial y no puede volver a obtenerse en esa partida. RG-06 regula pérdida de bono propio al cambiar activo.

**Enmienda posterior:** SYS-08 (rotación de mercado de una carta) queda sustituido por EQ-M01 de [8B-R](decisions_08br.md); consultar norma vigente de tres mazos y renovación de las tres visibles.

Estado: revisión de diseño del juego de mesa, en curso. No es todavía el reglamento consolidado ni autoriza cambios en el runtime Godot.
Fecha de aprobación del bloque 1A: 2026-12-03.
Baseline remoto: dev/karmany-core @ 44307865f7eab1674eaddc526a481aa28b42199f.
Fuentes: Libro de Reglas v0.74 Movimiento y Bonificación de Entrada; Auditoria_Karmany_Forja_v074.xlsx, hoja Sistemas y material y referencias cruzadas.

## Bloque 1A — decisiones aprobadas por el propietario

| ID | Componente | Regla original / problema | Decisión aprobada (texto de la selección) | Impacto y justificación |
|---|---|---|---|---|
| SYS-01 | Orden de jugadores | No hay procedimiento inequívoco de primer jugador/rotación (§§3–4, 9). | A. Sortear al primer jugador al comenzar la partida y rotar el inicio en sentido horario cada ronda. | Distribuye ventaja temporal; afecta carreras públicas, centro, desempate de torneo y registro de ronda. |
| SYS-02 | Acciones principales | Tablas de turno omiten la restricción de Llamar (§§4–5). | A. Mantener dos acciones, máximo una Exploración por turno y un Llamado por ronda. Los efectos incluidos no consumen acciones adicionales. | Uniformar ayudas, FAQ, vínculo guiado y efectos incluidos; preservar excepciones explícitas, no añadir acciones gratuitas genéricas. |
| SYS-03 | Losetas bloqueadas por Bestias | Coste de entrada con combate no inequívoco (§§5–6, 12). | B. Entrar y combatir inmediatamente consume una sola acción. Si ganas, permaneces allí y aplicas la bonificación de entrada cuando corresponda. | Reduce coste de despejar obstáculos; preservar legalidad, derrota y límite de dos entradas. Probar caza/Kael y desplazamientos gratuitos. |
| SYS-04 | Protección contra retroceso | Aquaris y Capa de Bruma pueden dejar al jugador en una loseta bloqueada. | A. Permitir permanecer en la loseta, volver a combatir o salir de ella, pero impedir Interactuar y Llamar mientras siga bloqueada. | Conserva utilidad defensiva sin habilitar explotación. K-02, EQ-11 y otros efectos de no retroceso. |
| SYS-05 | Cambio de Karmany activo | Procedimiento general insuficiente. | B. Permitir cambios gratuitos ilimitados fuera de la resolución de acciones y combates, conservando los límites individuales de las habilidades. | Mejora especialización y uso de reservas; comprobar bonos pendientes, agotamiento, uso por ronda y ventanas de PvP. |
| SYS-06 | Capacidad del Libro de Legado | Sustitución al llenar reserva no generalizada. | B. Permitir sustituir cualquier Karmany, incluido el inicial, devolviéndolo al fondo de su mazo correspondiente. | Más flexibilidad; puede eliminar la garantía de un combatiente que no se agota. Conserva separación de mazos por nivel y capacidad 2/3/3. |
| SYS-07 | Combate PvP y Resonancias | Falta secuencia ordinaria de compromiso (§7, K-19). | A. Ambos jugadores eligen simultáneamente su Resonancia o deciden no usarla. Después revelan. Velkar conserva su excepción de elegir después del rival. | Decisión simétrica salvo excepción explícita. Mantener información secreta antes de revelar, límites de cartas y regla de empate. |
| SYS-08 | Mercado de Equipos | Cuatro cartas visibles, reposición inmediata pero posible atasco. | A. Al finalizar cada ronda, retirar la carta que lleve más tiempo en el mercado y reemplazarla por otra. Mantener los demás efectos de renovación. | Rotación de oferta; registrar antigüedad de slots, costes y cartas descartadas; mantener reposición inmediata. |

## Interacciones revisadas y cuestiones pendientes (no son nuevas reglas aprobadas)

- SYS-01/SYS-02: conservar la igualdad de turnos al fin de ronda en Carrera de Legado; mantener límites de Explorar, Llamar, vínculo guiado y efectos por ronda. Definir el registro dirigido de Tregua y el orden de operaciones de cierre.
- SYS-03/SYS-04: entrada con una acción y victoria da bonificación solo si cumple las restricciones v0.74 (voluntaria, primera entrada, no loseta inicial del turno, máximo dos; Explorar solo activa Al explorar). Permanecer por protección tras derrota no equivale a victoria. Sigue pendiente la regla de retirada al perder combatiendo desde la misma loseta bloqueada, los encuentros sin requisitos legales y la interacción con movimiento gratuito y Supervivencia; no se interpreta como combate gratuito por defecto.
- SYS-05: alternar Karmany no reinicia sus límites de uso ni el agotamiento; solo el activo aporta habilidades salvo efecto expreso. Pendiente fijar ventanas de cambio para el defensor fuera de su turno y persistencia de bonos disparados al cambiar de activo.
- SYS-06: la carta inicial sustituida vuelve al mazo de iniciales, no a un mazo común. La v0.74 reserva los iniciales a preparación; si el propietario quiere permitir recuperarlos durante la partida requiere decisión aparte. No se añade esa vía aquí. El agotamiento de todos los disponibles ya impide combatir según v0.74; no se inventa inmunidad nueva. Revisar misiones/hitos históricos y evitar reiniciar límites por liberar y revincular.
- SYS-07: Velkar elige tras la declaración/revelación de la elección ordinaria del rival. Pendiente resolver las ventanas de elección de Libro II, efectos reactivos, y excepciones de múltiples Resonancias. No se cambia la recompensa PvP ni Tregua.
- SYS-08: pendiente definir destino de carta retirada, desempate de antigüedad en oferta inicial, mazo agotado y orden respecto al cierre definitivo. No crear una renovación después de concluir la partida como regla adicional sin necesidad; confirmar la política de descarte con el propietario.
- Las ocho selecciones están aprobadas para la revisión documental. Las cuestiones pendientes requieren cierre antes de consolidar v0.75. No se han cambiado cartas, estadísticas, archivos canónicos v0.74, código, tests ni ramas estables.

## Pruebas propuestas para la futura validación

1. Rotación de asientos con 2, 3 y 4 jugadores; mismo número de turnos y límites reiniciados solo en ronda/turno correctos.
2. Entrada a loseta bloqueada con una acción restante: victoria/derrota, bonificación elegible/no elegible, retroceso protegido y salida.
3. Cambios gratuitos entre acciones: Karmany agotado, límite individual ya gastado, sustitución de inicial con reserva llena, retorno a mazo separado y todos agotados.
4. PvP con declaración oculta, pase, Velkar, empate a favor de defensor y cartas reactivas.
5. Mercado de cuatro: compra, efecto de renovación, rotación de ronda, agotamiento y registro de antigüedad.
6. Comparar PL por acción y victorias PvE antes y después de SYS-03, especialmente Kael y estrategias de caza.

## Próximos bloques

1B: dados, Libro, economía y Santuario/Aeterna; resolver ambigüedades transversales.
Posteriormente: resto de sistemas y material; Entrenadores, Karmany, Bestias, Equipos, Resonancias, Losetas, Objetivos públicos y Misiones.
Al cierre: reconciliar todas las tablas, FAQ, cartilla, reglas y componentes afectados, generar documento maestro v0.75 y plan de test físico; implementación digital separada después de aprobación.
