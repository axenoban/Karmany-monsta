# Bloque elemental 1 — tres propuestas de afinidad para Forja de Resonancia

2026-12-04. Estado: **dirección de desarrollo aprobada; alternativas elementales pendientes de selección**.
Decisión del propietario: trabajar con elementos, ventajas y habilidades de combate por criatura; abandonar las posturas tácticas. Se conserva el PvP/PvE de comparación de Poder/Defensa, sin HP, intercambios múltiples ni posturas. Este documento sustituye la dirección recomendada en combat_design_review.md, que se conserva como antecedente histórico. No autoriza asignar elementos ni alterar estadísticas/código.
Referencias: master_v075.md, creature_combat_design.md y catálogo v0.74. HEAD de partida verificado: 6e9a5584296911061c5b12b837e42b12f0afee25.

## Restricciones

52 criaturas: 27 Karmany vinculables (8 iniciales, 5 N1, 9 N2, 5 N3), 24 Bestias incluyendo 3 Jefes y K-24 Aeterna como encuentro. Capacidad Libro I 2, II/III 3. Una Resonancia ordinaria salvo excepciones. Dos acciones ordinarias, mapa principal 41, Instinto y Riesgo. Elemento separado del tipo funcional Estable/Salvaje/Táctico/Defensivo/Recolector; una habilidad de combate por criatura, pasiva de utilidad opcional. El reglamento no contiene una tabla elemental aprobada; nombres y relaciones son propuestas y no afirmaciones de lore existente.

## A — cuatro dominios de Resonancia (simple y abstracto)

Forja (ascua, piedra, cristal), Vida (raíces y crecimiento), Flujo (agua, viento, niebla), Eco (luz, sombra, vibración). No confundir dominio Forja con loseta Forja ni con recurso; son nombres provisionales.

| Dominio | Ventaja sobre | Desventaja ante |
|---|---|---|
| Forja | Vida | Eco |
| Vida | Flujo | Forja |
| Flujo | Eco | Vida |
| Eco | Forja | Flujo |

Todos los demás cruces, incluido mismo dominio, neutrales. Fundamento ficticio: Forja transforma materia viva; Vida absorbe flujo; Flujo dispersa patrones de Eco; Eco desestabiliza estructura de Forja. 1/4 favorable, 1/4 desfavorable, 2/4 neutral bajo oponente uniforme. Agrupa mucha identidad visual (Pyrox/Gemmir; Aquaris/Zephyr; Lumirra/Umbrio) pero comprime diferencias y obliga a que habilidades distingan criaturas. Buena accesibilidad física, poca riqueza elemental.

## B — seis corrientes del hexágono (recomendada para prototipo)

Ascua, Raíz, Mineral, Vendaval, Marea (incluye bruma acuática), Eco (incluye manifestaciones luminosas y umbrías). En círculo, cada corriente domina a las dos siguientes, es vulnerable a las dos anteriores, opuesta y misma neutrales. Regla fácil de leer sobre un hexágono de referencia; sin memoria de 36 celdas. Identidades y lógica de Resonancia propuestas, no física literal ni lore confirmado.

| Elemento | Ventaja sobre | Desventaja ante |
|---|---|---|
| Ascua | Raíz, Mineral | Marea, Eco |
| Raíz | Mineral, Vendaval | Ascua, Eco |
| Mineral | Vendaval, Marea | Ascua, Raíz |
| Vendaval | Marea, Eco | Raíz, Mineral |
| Marea | Eco, Ascua | Mineral, Vendaval |
| Eco | Ascua, Raíz | Vendaval, Marea |

Opuestos neutrales: Ascua/Vendaval, Raíz/Marea, Mineral/Eco. 2/6 favorable, 2/6 desfavorable, 2/6 neutral. Razón temática: Ascua transforma raíz/mineral; Raíz penetra mineral y resiste corrientes; Mineral contiene marea y corta viento; Vendaval dispersa marea y patrones de Eco; Marea apaga ascua y amortigua Eco; Eco desorganiza resonancias de ascua/raíz. Estos cruces son una lógica fantástica propuesta, no ley natural. Ventaja: frecuencia suficiente con solo 2–3 criaturas y regla visual de hexágono alineada al tablero. Riesgo: Eco agrupa Lumirra y Umbrio; habilidades deberán expresar diferencia. Pyrox/Vulkai pueden compartir Ascua con combate distinto. Ejemplos no aprobados: Terrakor Raíz o Mineral, Aquaris Marea, Zephyr Vendaval, Gemmir Mineral, Lumirra/Umbrio Eco.

## C — ocho elementos, dos redes entrelazadas (identidad de colección)

Red material: Ascua > Raíz > Mineral > Marea > Ascua.
Red de manifestaciones: Vendaval > Bruma > Luz > Sombra > Vendaval.
Además, cada elemento domina a uno de la otra red, recibe desventaja de uno de la otra red. No se agregan bonificaciones por pertenecer a una red; solo la matriz.

| Elemento | Ventaja sobre | Desventaja ante |
|---|---|---|
| Ascua | Raíz, Bruma | Marea, Sombra |
| Raíz | Mineral, Vendaval | Ascua, Bruma |
| Mineral | Marea, Sombra | Raíz, Luz |
| Marea | Ascua, Luz | Mineral, Vendaval |
| Vendaval | Bruma, Marea | Sombra, Raíz |
| Bruma | Luz, Raíz | Vendaval, Ascua |
| Luz | Sombra, Mineral | Bruma, Marea |
| Sombra | Vendaval, Ascua | Luz, Mineral |

Cruces restantes neutros. Justificación de cruces: Ascua disipa Bruma, Raíz se ancla contra Vendaval, Mineral cristalino expone Sombra, Marea refracta Luz; Vendaval dispersa Marea, Bruma debilita Raíz al ocultar luz, Luz revela fisuras de Mineral, Sombra sofoca Ascua por resonancia ficticia. 2/8 favorable, 2/8 desfavorable, 4/8 neutral. Mayor diversidad temática y arte (Lumirra Luz, Umbrio Sombra; Aquaris Marea o Bruma; Zephyr Vendaval), más carga en consulta y difícil garantizar oferta por nivel con pocos Karmany (N1 5, N2 9, N3 5). No usar doble elemento por defecto.

## Comparativa cuantitativa (teórica, no simulación de partidas)

Para una tabla equilibrada y elección independiente uniforme de elementos, frecuencia de tener al menos una criatura favorable contra objetivo dado: 1−(1−f)^n, donde f = proporción de elementos favorables y n = número de criaturas disponibles. A: f=1/4, con 2 43,75%, con 3 57,8125%. B: f=1/3, con 2 55,56%, con 3 70,37%. C: igual a A. No es probabilidad real de partida: adquisición, disponibilidad/agotamiento, duplicados, selección inicial, distribución de mazos y enemigo afectan. Cada modelo simétrico en número de ventajas/desventajas, no garantiza balance de frecuencia real.

## Modificador común a probar

Propuesta +1 al lado favorable, sin aplicar también −1 al desfavorecido. En PvP +1 Poder al lado con ventaja, empate sigue favoreciendo defensor. En PvE +1 Poder del Karmany si favorable o +1 Defensa de la criatura enemiga si favorable, neutral sin cambios. En vínculo por combate misma regla; no altera costo de vínculo por pago. Sin multiplicador, inmunidad, ventaja por estar en reserva ni doble bono elemental. No cambiar las caras de Instinto/Riesgo. Si Poder sin afinidad = D base, probabilidad PvE favorable 5/6 (83,33%), neutral 4/6 (66,67%), desfavorable 2/6 (33,33%). Con +2 favorable 6/6 y desfavorable 1/6, por eso iniciar con +1. Sin otros efectos. Aeterna: no asignar elemento o inmunidad automáticamente; decidir al diseñar K-24. Mantener D26 y requisitos. Separar afinidad de habilidad: la habilidad puede influir en cartas, consecuencias, información, Riesgo, condición situacional; no dar a todos otro +Poder plano del mismo elemento.

## Selección y pruebas

Recomendar B: compromiso entre amplitud, frecuencia de ventaja útil con reserva pequeña, tabla recordable y menor presión de distribución. A si prioridad absoluta es facilidad de entrada; C si prioridad es diferenciar luz/sombra y niebla/agua como elementos propios y aceptar mayor consulta. No declarar originalidad universal: ciclos son una herramienta conocida; diferenciación del juego está en relación con habilidades, reservas, Libro, mapa y Resonancias, no en copiar multiplicadores de daño. Probar B frente a A/C con mismos enfrentamientos y distribución, controlar probabilidades de victoria y gasto de carta, rotación de activo, elección de inicial y de vínculo, frecuencia de ventaja por nivel, combinaciones con Kael/Oryn/Maelis y efectos de movilidad. Antes de aprobar la tabla final comprobar presencia y acceso de cada elemento por categoría, no forzar todos en cada nivel. No reequilibrar estadísticas ni imprimir nuevas cartas aún.

Siguiente decisión: seleccionar A/B/C o propuesta propia y magnitud del modificador. Tras aprobar, asignar elementos y diseñar habilidades de 8 iniciales; luego 19 no iniciales vinculables, 24 Bestias y Aeterna. No hay partidas simuladas, ni canon elemental definitivo, ni cambios de runtime.
