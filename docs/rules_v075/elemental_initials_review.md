# Bloque elemental 2 — decisión de sistema y propuestas para iniciales

Fecha: 2026-12-04. Rama feature/rules-v075-review. HEAD previo verificado 5ba72fd50194b921ba1d193fa34391869232c0a3.
Fuentes: master_v075.md; source_v074_extracted.txt §16.9; elemental_system_proposals.md; creature_combat_design.md.

## 1. Decisión aprobada (texto del propietario)

"Selecciono la propuesta B del sistema elemental de Karmany Monsta, con un modificador elemental de +1 como base inicial de pruebas. Observaciones: Me gusta la opción hexagonal, pero las ventajas elementales deberían ser más realistas, jem; planta o raíz fuerte contra agua y tierra o mineral, pero debil contra fuego y aire, y asi con los demas. Registra mi decisión en GitHub y continúa con la asignación elemental y las habilidades de combate de los ocho Karmany iniciales."

Aprobados: seis elementos, modelo hexagonal, +1 como base de prueba, Raíz favorable a Marea y Mineral y desfavorable a Ascua y Vendaval. Los nombres de trabajo de B se conservan (Ascua/Fuego, Raíz/Planta, Mineral/Tierra, Vendaval/Aire, Marea/Agua, Eco/Resonancia luminosa o umbría). Elemento separado de tipo funcional. Posturas tácticas abandonadas. Se conserva PvP/PvE de comparación de Poder/Defensa. No se aprueban automáticamente las restantes relaciones de la matriz anterior B, pues contradicen la observación; se propone la matriz ajustada abajo para validar. No se aprueban todavía asignaciones o habilidades concretas.

## 2. Matriz revisada propuesta (EL-02)

| Elemento | Ventaja sobre | Desventaja ante | Neutral |
|---|---|---|---|
| Ascua | Raíz, Eco | Mineral, Marea | Ascua, Vendaval |
| Raíz | Marea, Mineral | Ascua, Vendaval | Raíz, Eco |
| Mineral | Ascua, Vendaval | Raíz, Eco | Mineral, Marea |
| Vendaval | Raíz, Marea | Mineral, Eco | Ascua, Vendaval |
| Marea | Ascua, Eco | Raíz, Vendaval | Mineral, Marea |
| Eco | Mineral, Vendaval | Ascua, Marea | Raíz, Eco |

Razones temáticas: Ascua quema Raíz y el calor desestabiliza patrones de Eco; Raíz absorbe Marea y penetra Mineral; Mineral sofoca Ascua y sirve de barrera contra Vendaval; Vendaval arranca/seca Raíz y dispersa Marea; Marea apaga Ascua y amortigua vibraciones de Eco; Eco fractura Mineral por resonancia y altera patrones de Vendaval. Estas son metáforas de combate en Vael, no leyes físicas universales. Eco es la corriente fantástica y agrupa luz/sombra como manifestaciones, sin declarar nuevo lore canónico. Neutrales distintos: Ascua/Vendaval (el aire puede alimentar o apagar fuego), Mineral/Marea (contención y erosión), Raíz/Eco (sin dominancia inherente).
Conserva geometría hexagonal con pares opuestos neutrales: orden Raíz, Ascua, Mineral, Eco, Vendaval, Marea. No conserva el atajo de dominar a los dos siguientes en sentido horario; la tabla/iconos prevalecen. Es una modificación de diseño propuesta para priorizar la lógica temática. Verificación programática de esta tabla: 6 filas, cada una 2 victorias, 2 derrotas, 2 neutrales contando sí misma; ninguna ventaja mutua ni propia. 12 pares dirigidos favorables y 3 pares distintos neutrales. Equilibrio estructural, no prueba de balance de mazos/partidas.

Modificador de prueba aprobado +1 para lado favorable, no +1 y -1 simultáneamente. PvP: +1 Poder al lado favorecido, empate defensor. PvE/vínculo por combate: +1 Poder del Karmany si favorable, +1 Defensa del enemigo si favorable. Neutral sin bono. No afecta costes de vínculo por pago, reservas, recompensas ni dados. Aplicar una vez por enfrentamiento según criaturas efectivamente combatientes; recalcular si un cambio legal explícito de Karmany altera el cruce, sin doble bono. El alcance exacto de habilidades de no vinculados se diseñará posteriormente. K-24 Aeterna pendiente de afinidad, no inmunidad aprobada.

## 3. Iniciales — propuestas de carta para validar (no cambios de canon)

Todos conservan Poder original, tipos, nivel, obtención y demás reglas. Una habilidad de combate propia; pasiva de utilidad opcional. Los efectos son hipótesis de prototipo y no sustituyen el canon hasta aprobación.

| ID | Criatura / elemento propuesto | Poder / tipo vigente | Habilidad de combate propuesta | Pasiva adicional |
|---|---|---|---|---|
| K-01 | Terrakor / Raíz | 6 / Estable | Una vez por ronda, al combatir puedes obtener +2 Poder contra Bestia/Jefe/Legendario, o +1 en PvP o vínculo por combate. Un único uso compartido; no activar dos bonos en un encuentro. | Ninguna |
| K-02 | Aquaris / Marea | 5 / Defensivo | Al perder combate, elige evitar retroceso o reducir hasta 2 recursos básicos de la pérdida, si corresponde. Amplía a PvP/vínculo únicamente cuando exista esa penalización, sin crearla ni eliminar agotamiento. Mantener frecuencia original sin nuevo límite; medir. | Ninguna |
| K-03 | Pyrox / Ascua | 5 / Salvaje | Puede lanzar voluntariamente Riesgo en cualquier combate legal que lo admita. Conservar reglas, caras y permisos actuales; una habilidad de combate por sí misma. | Ninguna |
| K-04 | Lumirra / Eco | 5 / Táctico | Una vez por combate antes del compromiso ordinario, descarta 1 Resonancia, roba 2, conserva 1 en mano y descarta la otra; puede jugarla o no. Cambio respecto de obligación de elegir carta para ese combate; no permite segunda Resonancia ni ver Instinto antes. | Ninguna |
| K-25 | Zephyr / Vendaval | 5 / Táctico/movilidad | Una vez por ronda, tras entrar por Explorar o Mover ordinario, prepara +2 Poder si exploró, +1 si movió; aplica al próximo combate de ese turno, incluido obligatorio de la entrada. Elegir/activar antes de resolver combate; no acumular usos ni activar por paso gratuito/retroceso. Caduca al final del turno. | Si exploró con Zephyr activo y no combatió ese turno, roba 1 al final (conservar beneficio; una vez por turno). |
| K-26 | Umbrio / Eco | 5 / Control/defensivo | Una vez por ronda, pagar 1 común para elegir evitar un descarte de Resonancia impuesto por Bestia/rival (actual), o, tras perder, conservar en mano la Resonancia ordinaria jugada en lugar de enviarla al descarte normal. No cancelar costes voluntarios ni consecuencias explícitas de descarte de esa carta; no repetir efectos ni recuperar cartas de reacción adicionales. | Ninguna |
| K-27 | Gemmir / Mineral | 5 / Recolector/forja | Una vez por ronda, antes de compromiso, pagar 1 MR para recuperar del descarte una Resonancia de +0 impreso legal como carta ordinaria de ese combate y añadirla a la mano; puede elegir otra carta o pasar. No recuperar reacciones/acciones fuera de ventana, respetar límite de mano y cartas disponibles. | Conservar conversión de un recurso básico obtenido en primera recolección MN/MR de ronda (SYS-13). |
| K-28 | Vulkai / Ascua | 5 / Salvaje controlado | Puede lanzar Riesgo naturalmente solo contra Bestias; contra ellas, si resultado definitivo es 3 o 4, +1 Poder. Conservar límite general de modificaciones. | Si gana contra Bestia con 5/6 final, +1 recurso básico (conservar premio original). |

Terrakor: conservar ventaja PvE y permitir aportación menor fuera de caza sin sumar usos. Aquaris: no convertir protección en victoria automática; no evitar pérdidas sin recursos ni retroceso inexistente. Pyrox: referencia flexible PvP/PvE. Lumirra: filtro neto 0 cartas, elección antes de Instinto, revisar contra Libro II/Núcleo. Zephyr: activar antes de encuentro incluido, compartir uso por ronda; no duplicar bono con cambio de activo; comprobar interacción Saira y Báculo de Bruma. Umbrio: ampliar utilidad en derrotas manteniendo coste y elegir una protección; no cancelar pagos de propia carta. Gemmir: economía de MR vs preparación; sin bucles de recuperación, probar combinación Maelis/Guante y Robo; recuperar es información pública pero compromiso de carta sigue privado. Vulkai: identidad de dado controlado frente a Pyrox; +1 con 3/4 aporta +1/3 Poder esperado sin modificaciones; con conversión de Oryn disponible y usada puede llegar a +2/3 esperado por esta habilidad, además de efectos de Oryn. Conservar premio de 5/6 y restricción natural a Bestias; determinar si Oryn puede habilitar Riesgo fuera de Bestias en Vulkai antes de implementar (pendiente previo). No se añade segunda tirada ni conversión.

Distribución inicial propuesta: Raíz 1, Marea 1, Ascua 2, Eco 2, Vendaval 1, Mineral 1. Todos los seis representados; duplicados con habilidades distintas. La selección de 3 iniciales y reserva pequeña pueden introducir sesgos; medir disponibilidad de cada elemento según selección de 2/3/4 jugadores y mazos. Evitar forzar que cada nivel tenga los seis cuando hay solo cinco criaturas N1/N3. El modificador +1 ya altera umbrales (P=D: favorable 5/6, neutral 4/6, desfavorable 2/6 sin otros efectos); no aumentar cifras base todavía.

## 4. Validación y siguiente paso

Aprobar EL-02 y cada inicial (elemento + habilidad + pasiva) o conservar habilidad previa/cambiar propuesta. Si alguna queda sin respuesta, mantener pendiente. Tras aprobación, registrar textos finales, revisar N1 no iniciales y N2/N3 en bloques, luego Bestias/Jefes/Aeterna. Probar cruces de elementos favorables/neutrales/desfavorables, enfrentamientos contra Bestias de D8–9, PvP con empate defensor, Oryn/Riesgo, Kael/Terrakor, Maelis/Gemmir/Lumirra, movilidad Saira/Zephyr, protección Aquaris/Umbrio y agotamiento; comparar frecuencia de victoria y pérdidas, uso real de habilidades, PL y gasto de cartas/recursos, duración. No hay simulación de partidas. No se modificó catálogo, master aprobado ni runtime; esta decisión de sistema y sus propuestas forman una nueva extensión documental del maestro. No integrar dev hasta validación.
