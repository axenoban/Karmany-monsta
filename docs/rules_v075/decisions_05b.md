# Decisión aprobada — Bloque 5B, VN-01

**Enmienda posterior 10D:** [10D](decisions_10d.md) regula VN-03/04 (búsqueda e intento en una resolución sin visibles) y elimina agotamiento en vínculo. VN-01 y métodos impresos intactos.

**Enmienda 10C:** [decisions_10c.md](decisions_10c.md) aprueba VN-02: objetivo retorna al fondo tras fallo, sin huida del entrenador; agotamiento pendiente. OC-01 elimina visibles persistentes y caducidad. VN-01 resistencia natural y métodos intactos. Procedimiento nuevo en revisión 10D.

**Revisión posterior 10B-R:** [decisions_10br.md](decisions_10br.md) solicita analizar huida de jugador o retorno de objetivo al mazo tras fallo. VN-02 pendiente en [10C](occupancy_escape_binding_10c_review.md). No sustituir SYS-25 por inferencia; resistencia natural y métodos de obtención intactos.

Fecha: 2026-12-04. HEAD anterior: 5cac135e97dcdfa5667c6bcb6b491b52770d544e. Fuente: [revisión de no vinculados](unbound_karmany_combat_review.md).
El propietario seleccionó VN-01 opción A, observaciones: Ninguna.
Estado: aprobado para prototipo documental. B y C no aprobadas; no añadir habilidades de vínculo individuales.

## Resistencia natural aprobada
28 vinculables: ocho iniciales de preparación y 20 no iniciales de mazos N1–N3. De estos últimos, 18 permiten vínculo por combate; K-08 Mistolin y K-14 Selenix solo por pago. K-24 Aeterna es encuentro exclusivo y no se incluye. 
No vinculado no significa Bestia: no bloquea loseta, no inicia combate obligatorio por presencia/entrada, no tiene Entrenador, Equipo, Libro, recursos, mano de Resonancias ni reservas propios. No puede aplicar recompensas/penalizaciones de Bestia por inferencia. Los límites de Llamar, visible, capacidad, intento guiado, Lyra y caducidad no se cambian. 
SYS-25: fallo consume acción y cartas usadas, solo penalizaciones expresas existentes (incluyendo consecuencias de carta/dado que corresponda); no agotar, retroceder, perder recursos o descartar adicional por el mero fallo. El objetivo permanece visible hasta caducidad normal. Vínculo por pago no es combate: sin Instinto, Riesgo, afinidad ni habilidades de combate. 
EL-02 aplica en vínculo por combate: +1 Poder al activo favorecido, o +1 Defensa del objetivo favorecido, nunca ambos. Instinto después de compromiso, igualdad victoria PvE; conservar secuencia y ventanas legales. La habilidad aprobada del Karmany del entrenador se aplica según su texto; una habilidad que solo funciona contra Bestias/Jefes/Legendarios no se extiende a vínculo. Karmany adquirido no participa retroactivamente en el combate que permitió vincularlo.


La criatura no vinculada utiliza exclusivamente Defensa de vínculo, afinidad e Instinto. Su habilidad y pasiva de Karmany vinculado se activan únicamente una vez adquirido y cuando cumpla las condiciones del texto aprobado. No tiene Riesgo, Resonancia propia ni otras reacciones. No añadir rasgos defensivos especiales todavía. Defensa efectiva = Defensa base + ajuste Instinto + (1 si el objetivo es favorecido). Poder del jugador = Poder activo + modificadores legales + (1 si el activo es favorecido). Conservar el resto del procedimiento.

## Procedimiento
1. Confirmar objetivo visible, método por combate expresamente permitido, disponibilidad y capacidad conforme a reglas vigentes. Elegir activo fuera de resolución; resolver preparaciones/reacciones legalmente autorizadas.
2. Comprometer una Resonancia ordinaria legal o pasar, con excepciones explícitas. No ver Instinto antes ni usar la habilidad del objetivo como si estuviera vinculada.
3. Lanzar Instinto; aplicar afinidad de las dos criaturas realmente combatientes.
4. Resolver modificadores, Riesgo del jugador si permitido, reacciones legales y comparación. No lanzar Riesgo por el objetivo. En cambio legal de activo, recalcular afinidad sin acumular; detalle de ventanas sigue pendiente.
5. Si Poder >= Defensa, resolver vínculo según carta/efectos y capacidad; conceder solo hitos o efectos expresos, no recompensa de Bestia. Si falla, SYS-25. No añadir costes a la alternativa de combate si carta no los exige; R-29/R-33 solo descuentos de costes existentes según texto, no crear un EK que pagar ni premio por descuento no usado. R-29 Pulso de Vínculo tiene +2 y descuento de 1 EK al derrotar Karmany; alcance de ese descuento si vínculo por combate sin coste adicional sigue pendiente de reconciliación específica de cartas, no se modifica aquí.
6. Al finalizar, cumplir límites y caducidad, sin renovar visibilidad por fallo ni dar otro intento gratuito.


## Límites
- 18 objetivos admiten vínculo por combate; K-08 y K-14 exclusivamente por pago. Iniciales solo preparación según decisión vigente; K-24 encuentro exclusivo.
- No hay habilidades adicionales del objetivo, no usar Poder impreso del objetivo como Defensa, no añadir costes o penalizaciones por analogía con Bestias.
- Conservar expresamente las cuestiones pendientes de R-29/R-33, cambios de activo, ventanas, Oryn/Vulkai y demás interacciones. 
- Próxima revisión: ventanas de combate y cartas relacionadas. Sin cambio runtime, sin pruebas Godot ni integración dev.
