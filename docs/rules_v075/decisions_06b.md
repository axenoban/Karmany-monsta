# Decisiones aprobadas — Bloque 6B

**Enmienda posterior 10D:** VN-05 de [10D](decisions_10d.md) adapta R-30 al procedimiento VN-03 A: consultar 3 en llamada; 1 EK si no intenta vínculo, no tras fracaso; R-33 intacta.

**Enmienda 10A:** [decisions_10a.md](decisions_10a.md) cambia R-36 a reacción tras perder PvP y elimina cláusulas de robo/asimilación R-15/36; B-07/11/21 ahora bonos de Defensa en vez de reducir aportes. Conservar VC-02A y enmienda VC-02B sin techo.

**Enmienda posterior vinculante:** [VC-02A/VC-02B](decisions_06b_amendment.md). El cupo de dos cartas permanece; el techo +10 descrito abajo es histórico y queda suspendido hasta pruebas. Conservar los demás efectos aprobados.

Fecha 2026-12-04. HEAD anterior 6e2b2fd20a2835049882e5c2dde76285c47ff9f9. Fuentes: [auditoría 41 Resonancias](resonance_catalog_41_review.md), [comprobación de dependencias](resonance_dependencies_06b_check.md), decisions_06a.md. Estado: 10/10 aprobadas para prototipo documental. No modifica runtime.

## Respuestas del propietario
VC-02-R, R-03, R-07, R-10, R-11, R-25, R-26, R-28 y R-30: «Apruebo la propuesta completa.»
R-33: «Apruebo esta resonancia pero quiero que se agreguen resonancias que eviten gastar acciones,como explorar , vincular , etc analiza e implementa».
Se registra R-33 como aprobada según propuesta completa; solicitud adicional de nuevas cartas ahorradoras de acciones se trata como expansión de diseño independiente, sin inventar aún canon. Se documentará propuesta concreta para aprobación. Ninguna decisión omitida.

## VC-02-R aprobado
Clasificación por ventana: 20 ordinarias, 11 reacciones, 10 de utilidad; tabla R-01 a R-41 de resonance_catalog_41_review.md aprobada como clasificación. No convertir automáticamente categoría temática en ventana. Se conservan efectos no modificados por aprobaciones expresas.
- Hasta **dos cartas de Resonancia por jugador y combate**: normalmente hasta una ordinaria y hasta una reacción, en ventanas legales; puede usar solo una o ninguna. Reacción no es automáticamente ofensiva. Incluye R-31 preparación, R-35 revelación, R-39 dado, R-40 cierre y reacciones de consecuencias. Cartas de utilidad no cuentan salvo aporte de Poder expresamente ligado al combate (R-25 ocupa ordinaria si aporta +2). R-21 termina el encuentro sin combate; R-36 fuera de combate no consume cupo de combate inexistente.
- EQ-18 conserva excepción aprobada de dos ordinarias juntas antes de Instinto contra Jefes/Legendarios. Reconciliación aprobada de cupo: elegir dos ordinarias (sin reacción en ese encuentro) o una ordinaria y una reacción; no tercera carta. Se mantiene opción de solo una/ninguna. La reacción adicional de la propuesta 6A estaba condicionada a VC-02; queda reemplazada por esta decisión de máximo dos cartas.
- Tope **+10 Poder de Resonancias por jugador y combate**, incluyendo valor impreso legal, efectos propios aditivos, conversiones Maelis/Eryndra y mejoras explícitas de la carta (EQ-02/EQ-08). R-31 +1 y R-25 +2 cuentan. No sumar valor impreso dos veces (R-35 +2 total aprobado, R-40 +4 total o dado). No limitar Poder total, afinidad, Libro, habilidad independiente del Karmany/Entrenador, bonificación directa de Equipo o resultado de Riesgo. No contar un descarte como carta jugada (Brisu/Lumirra) ni su bono propio de habilidad como aporte de Resonancia. Bonos de entrada independientes no cuentan. 
- Aplicar reducciones específicas del aporte de cartas según B-07 antes de tope; las reducciones de aporte directo de Equipo B-11/B-21 no se trasladan a cartas por inferencia. Aporte = min(10, suma no negativa de aportes legales de Resonancias tras reducciones específicas). Excedente no aporta Poder, pero cartas se consumen y demás efectos legales se conservan; no alterar impreso ni disparadores de enemigos. Maelis/Eryndra no duplican conversión. Reevaluar R-08 al usar Riesgo y Aeterna al activar su habilidad; R-40 usa margen provisional tras tope y afinidad y puede no remontar si no queda margen de aporte. No reabrir compromiso ni repetir cierre. 
- Cartas jugadas se mantienen fuera de mano y descarte reciclable hasta terminar encuentro. No recuperar la misma carta en ese combate ni contar como carta en mano; EQ-35/Umbrio conservan recuperación al final según texto. Costes de descarte no consumen cupo de carta jugada.
- No se cambian las caras del dado: un resultado 6 da +10 Poder por Riesgo, no por Resonancia. Tope de cartas no resuelve por sí solo picos totales de Poder; revisar combinaciones Equipo/Riesgo, economía de mano y acceso en pruebas. Una reducción de Defensa no cuenta como Poder de Resonancia. No se aprueba una nueva reducción global de estadísticas.


## Textos específicos aprobados
| ID | Efecto normativo aprobado |
|---|---|
| R-03 Corte de Bruma | +4 impreso. Si el jugador entró en su loseta actual mediante Mover o Explorar durante ese turno, roba 2 Resonancias y descarta 1. Resolver después de compromiso sin reabrirlo. |
| R-07 Golpe Certero | +4 impreso. Si gana PvE o vínculo por combate igualando exactamente la Defensa final y esta carta aportó Poder positivo, roba 1 Resonancia. |
| R-10 Pulso de Batalla | +4 impreso. En PvP +2 adicional si rival comprometió ordinaria, +1 si pasó. No recalcular por reacciones posteriores. |
| R-11 Destello Final | +8 impreso. Desde ronda 6 inclusive, no contra Aeterna. Descarta 2 comunes después. |
| R-25 Rastreo de Vael | Exploración N2, mira Bestia; +2 Poder total si combate esa Bestia, ocupa cupo ordinario y cuenta hacia +10. No sumar dos veces el impreso. |
| R-26 Eco del Bosque | Al explorar N1, recolecta 2 MN adicionales; al explorar N2+, gana 1 EK en lugar de MN. Determinar por loseta explorada; ganancia EK no es recolección. |
| R-28 Camino Abierto | Cambiar impreso +2 a +0. Conservar movimiento adicional revelado adyacente después de explorar, restricciones y SYS-23. |
| R-30 Llamado Sereno | Modifica Llamar legal, consume acción y límite de llamada por ronda; mirar 3, revelar 1 o ganar 1 EK si no revela, respetar único visible. |
| R-33 Marca de Confianza | Solo al vincular mediante pago con al menos 1 común descontable; reduce coste en 1 común, no FA; roba 1 Resonancia tras vínculo exitoso. Sin devolución en vínculo sin pago. |

## Dependencias y pendientes
- Queda cerrado VC-02: sustituye límite histórico de una total, no tres cartas con Velo. No alterar R-35 +2 total ni otras aprobaciones 6A; R-08 se recalcula si R-40 autoriza Riesgo. Mantener límites de Riesgo y reducciones de enemigos antes del techo.
- Las 41 cartas y sus reglas aprobadas quedan en catálogo consolidado; conservar textos no modificados de v0.74. Aprobación de clasificación no aprueba rediseños no presentados. 
- Única ordinaria +0 R-37; revisar alternativas para Maelis/Eryndra/Gemmir/Guante/Prisma/Medallón y pasiva Maelis, sin convertir utilidades/reacciones por inferencia.
- Diseñar nuevas Resonancias de ahorro de acciones según solicitud expresa; alcance, costes, límites, nombres, IDs e inventario de expansión requieren aprobación. No introducirlas todavía en runtime ni inventario normativo. No modificar regla de dos acciones ni límites de Explorar/Llamar sin confirmación. Siguiente Equipos después de validar ampliación. 
- No se han realizado simulaciones completas ni pruebas Godot; no fusionar dev.
