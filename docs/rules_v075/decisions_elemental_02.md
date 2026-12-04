# Decisiones aprobadas — Bloque elemental 2

Fecha: 2026-12-04. HEAD anterior: c9eb7adfba461decac12fc50cc7d67576989b384. Fuente: [propuestas presentadas al propietario](elemental_initials_review.md).
Estado: **aprobado para el prototipo de reglas; balance e implementación pendientes**. Este registro prevalece sobre textos anteriores incompatibles. Conservar estadísticas, tipos y obtención de los iniciales. No modificar runtime ni ramas estables.

## Confirmación literal

El propietario aprobó la propuesta completa de EL-02 (matriz revisada), K-01 Terrakor/Raíz, K-02 Aquaris/Marea, K-03 Pyrox/Ascua, K-04 Lumirra/Eco, K-25 Zephyr/Vendaval, K-26 Umbrio/Eco, K-27 Gemmir/Mineral y K-28 Vulkai/Ascua. Las nueve decisiones están confirmadas; no hay respuestas omitidas en este bloque.

## EL-02 — matriz aprobada

| Elemento | Ventaja sobre | Desventaja ante | Neutral |
|---|---|---|---|
| Ascua | Raíz, Eco | Mineral, Marea | Ascua, Vendaval |
| Raíz | Marea, Mineral | Ascua, Vendaval | Raíz, Eco |
| Mineral | Ascua, Vendaval | Raíz, Eco | Mineral, Marea |
| Vendaval | Raíz, Marea | Mineral, Eco | Ascua, Vendaval |
| Marea | Ascua, Eco | Raíz, Vendaval | Mineral, Marea |
| Eco | Mineral, Vendaval | Ascua, Marea | Raíz, Eco |

Razones temáticas: Ascua quema Raíz y el calor desestabiliza patrones de Eco; Raíz absorbe Marea y penetra Mineral; Mineral sofoca Ascua y sirve de barrera contra Vendaval; Vendaval arranca/seca Raíz y dispersa Marea; Marea apaga Ascua y amortigua vibraciones de Eco; Eco fractura Mineral por resonancia y altera patrones de Vendaval. Estas son metáforas de combate en Vael, no leyes físicas universales. Eco es la corriente fantástica y agrupa luz/sombra como manifestaciones, sin declarar nuevo lore canónico. Neutrales distintos: Ascua/Vendaval (el aire puede alimentar o apagar fuego), Mineral/Marea (contención y erosión), Raíz/Eco (sin dominancia inherente).
Conserva geometría hexagonal con pares opuestos neutrales: orden Raíz, Ascua, Mineral, Eco, Vendaval, Marea. No conserva el atajo de dominar a los dos siguientes en sentido horario; la tabla/iconos prevalecen. Es la modificación de diseño aprobada para priorizar la lógica temática. Verificación programática de esta tabla: 6 filas, cada una 2 victorias, 2 derrotas, 2 neutrales contando sí misma; ninguna ventaja mutua ni propia. 12 pares dirigidos favorables y 3 pares distintos neutrales. Equilibrio estructural, no prueba de balance de mazos/partidas.

Modificador de prueba aprobado +1 para lado favorable, no +1 y -1 simultáneamente. PvP: +1 Poder al lado favorecido, empate defensor. PvE/vínculo por combate: +1 Poder del Karmany si favorable, +1 Defensa del enemigo si favorable. Neutral sin bono. No afecta costes de vínculo por pago, reservas, recompensas ni dados. Aplicar una vez por enfrentamiento según criaturas efectivamente combatientes; recalcular si un cambio legal explícito de Karmany altera el cruce, sin doble bono. El alcance exacto de habilidades de no vinculados se diseñará posteriormente. K-24 Aeterna pendiente de afinidad, no inmunidad aprobada.


## Textos funcionales aprobados

| ID | Criatura / elemento aprobado | Poder / tipo vigente | Habilidad de combate aprobada | Pasiva adicional |
|---|---|---|---|---|
| K-01 | Terrakor / Raíz | 6 / Estable | Una vez por ronda, al combatir puedes obtener +2 Poder contra Bestia/Jefe/Legendario, o +1 en PvP o vínculo por combate. Un único uso compartido; no activar dos bonos en un encuentro. | Ninguna |
| K-02 | Aquaris / Marea | 5 / Defensivo | Al perder combate, elige evitar retroceso o reducir hasta 2 recursos básicos de la pérdida, si corresponde. Amplía a PvP/vínculo únicamente cuando exista esa penalización, sin crearla ni eliminar agotamiento. Mantener frecuencia original sin nuevo límite; medir. | Ninguna |
| K-03 | Pyrox / Ascua | 5 / Salvaje | Puede lanzar voluntariamente Riesgo en cualquier combate legal que lo admita. Conservar reglas, caras y permisos actuales; una habilidad de combate por sí misma. | Ninguna |
| K-04 | Lumirra / Eco | 5 / Táctico | Una vez por combate antes del compromiso ordinario, descarta 1 Resonancia, roba 2, conserva 1 en mano y descarta la otra; puede jugarla o no. Cambio respecto de obligación de elegir carta para ese combate; no permite segunda Resonancia ni ver Instinto antes. | Ninguna |
| K-25 | Zephyr / Vendaval | 5 / Táctico/movilidad | Una vez por ronda, tras entrar por Explorar o Mover ordinario, prepara +2 Poder si exploró, +1 si movió; aplica al próximo combate de ese turno, incluido obligatorio de la entrada. Elegir/activar antes de resolver combate; no acumular usos ni activar por paso gratuito/retroceso. Caduca al final del turno. | Si exploró con Zephyr activo y no combatió ese turno, roba 1 al final (conservar beneficio; una vez por turno). |
| K-26 | Umbrio / Eco | 5 / Control/defensivo | Una vez por ronda, pagar 1 común para elegir evitar un descarte de Resonancia impuesto por Bestia/rival (actual), o, tras perder, conservar en mano la Resonancia ordinaria jugada en lugar de enviarla al descarte normal. No cancelar costes voluntarios ni consecuencias explícitas de descarte de esa carta; no repetir efectos ni recuperar cartas de reacción adicionales. | Ninguna |
| K-27 | Gemmir / Mineral | 5 / Recolector/forja | Una vez por ronda, antes de compromiso, pagar 1 MR para recuperar del descarte una Resonancia de +0 impreso legal como carta ordinaria de ese combate y añadirla a la mano; puede elegir otra carta o pasar. No recuperar reacciones/acciones fuera de ventana, respetar límite de mano y cartas disponibles. | Conservar conversión de un recurso básico obtenido en primera recolección MN/MR de ronda (SYS-13). |
| K-28 | Vulkai / Ascua | 5 / Salvaje controlado | Puede lanzar Riesgo naturalmente solo contra Bestias; contra ellas, si resultado definitivo es 3 o 4, +1 Poder. Conservar límite general de modificaciones. | Si gana contra Bestia con 5/6 final, +1 recurso básico (conservar premio original). |

## Interacciones y comprobación estática

- Matriz: exactamente 2 ventajas, 2 desventajas y 2 neutrales por elemento (incluido mismo elemento); opuestos neutrales. En un enfrentamiento se aplica un único +1 al lado favorecido, no un doble desplazamiento de +2. No hay cambio de dados ni del criterio de empate. Sin asignación definitiva a criaturas restantes, no inferir automáticamente un elemento por nombre. No aplicar afinidad a encuentro sin elemento asignado durante prototipo parcial.
- Terrakor: uso compartido, no un bono por modalidad. P6 +2 +1 elemental +1 Kael contra básica = 10 antes de otras cartas; contra avanzada con Kael elegible = 11. Son máximos condicionados, no valores base. Probar frecuencia.
- Aquaris: protección solo de penalización existente; no convierte derrota en victoria ni elimina bloqueo o agotamiento. Si retroceso evitado, aplicar SYS-04/42. En vínculo fallido no inventar pérdidas para habilitar habilidad.
- Pyrox/Vulkai: preservar permisos y SYS-10; Vulkai obtiene +1 con 3/4 definitivo únicamente contra Bestias. Con dado justo sin otros efectos, +1/3 Poder medio adicional respecto al dado de Pyrox, a cambio de restricción PvE. Oryn puede convertir 1/2 en 3 (si autorizada), por lo que el extra esperado bajo esa conversión es +2/3; no concede segunda tirada. Pendiente si activa de Oryn habilita a Vulkai fuera de Bestias, no resolver por inferencia.
- Lumirra: filtro previo al compromiso, mano neta sin cambio; elegir conservar y jugar o no. No acumular dos Resonancias ordinarias. Con Libro II, Núcleo y otros filtros, respetar sus límites y secuencia, comprobar agotamiento. La carta conservada permanece en mano según la nueva aprobación; se sustituye el texto v0.74 incompatible.
- Zephyr: únicamente paso ordinario por Explorar/Mover, activación previa al encuentro de esa entrada; no usar sobre movimiento gratuito/retroceso. Un uso de habilidad por ronda y caducidad fin de turno. Registrar pasiva al explorar con Zephyr activo y no combatir ese turno. No transferir automáticamente el bono al cambiar activo; resolver persistencia general pendiente.
- Umbrio: pago de un común por una de las dos protecciones; recuperar equivale a conservar su carta ordinaria, no robar copia ni repetir efecto; no cancela coste de propia carta, descarte explícito ni protege reacción adicional. Puede quedar una elección simultánea de consecuencias pendiente; respetar SYS-25.
- Gemmir: pago 1 MR y carta +0 impresa legal como ordinaria antes de compromiso; no usar como acción/reacción fuera de ventana. Carta disponible en descarte; no duplicar. Con Maelis puede tener +4 y Guante +2 según límites aprobados. Medir interacción con economía de Nara, Libro y SYS-13. Conversión de recolección se conserva.
- Distribución inicial: 8 criaturas, 6 elementos, Ascua y Eco duplicados, resto uno. Evaluar selección de tres candidatos y acceso por número de jugadores.
- No ejecutar pruebas Godot o simular partidas en esta revisión documental. Persisten las decisiones condicionales de v0.75 y las cuestiones abiertas de ventanas de reacciones, permisos y bonos. Siguiente: K-05 a K-09, cinco vinculables de N1, sin modificar valores o costes por ahora.
