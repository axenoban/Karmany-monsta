# Diseño de combate — diagnóstico y alternativas PvE / PvP

04-12-2026. Estado: **propuesta de diseño, no canónica ni implementada**. Referencia: [base normativa v0.75](master_v075.md), §5; fuente v0.74 §§6–8 y 16.9–12; docs/f48_5_pvp_parity.md, docs/f48_6_aeterna_parity.md y docs/f48_18_trainers.md. No reabrir por ahora la revisión individual de componentes. No cambiar estadísticas, reglas ni runtime antes de aprobación.

## 1. Diagnóstico

PvE: se declara objetivo, se prepara y compromete Resonancia antes de conocer Instinto (decisión SYS-09 de v0.75), se resuelven Poder, efectos y Riesgo permitido; victoria si Poder >= Defensa efectiva. Instinto desplaza Defensa -2/-1/0/0/+1/+2; Riesgo ofrece resultado de -3/0/0/0/+7/+10 Poder (valor medio +14/6 = +2,33 sin premios/pérdidas de mano). Con poder fijo frente a Defensa base D y sin Riesgo/otros efectos: D−2 1/6 de victoria, D−1 2/6, D 4/6, D+1 5/6, D+2 6/6. El jugador decide la inversión, asume riesgo y planifica recursos, pero la Bestia no tiene un comportamiento táctico independiente de su Defensa y texto de efecto. Los enfrentamientos previsibles se reducen a optimizar un umbral.

PvP: ambos comprometen Resonancia simultánea y oculta o pasan, con elección previa de activo por el defensor. Mayor Poder gana, empate favorece al defensor. Hay cartas reactivas y Velkar como excepción informativa, por lo que sí existe interacción, pero principalmente de previsión matemática y gasto de mano. Tregua C provisional limita ataques iniciados a uno/ronda. Dorian mantiene identidad, aunque mapa 41 puede reducir oportunidades. La mano privada, el equipo y los bonos públicos ya son recursos de información aprovechables.

Digital: baseline remoto 44307865f7eab1674eaddc526a481aa28b42199f. Documentación F48.5 confirma el diseño vigente en que el atacante humano decide y el defensor (humano o IA) usa una política automática. Esto no satisface el futuro compromiso secreto de dos humanos. El análisis no es una ejecución de pruebas ni lectura exhaustiva de todos los resolutores. Un cambio de combate requiere decisiones dirigidas al asiento correcto, autoridad que mantenga información privada, compromiso/revelación, timeout/relevo IA, guardado/reanudación y registro determinista. No introducir reglas en UI ni duplicar la autoridad de partida.

Problemas prioritarios:
1. La decisión táctica debe importar sin anular la progresión de Poder, inversión en Libro y Equipos.
2. Bestias deberían diferenciarse por comportamiento, no solo Defensa/recompensa; no crear una IA de mesa compleja.
3. El defensor humano debe participar de verdad.
4. Perder debe admitir una decisión interesante sobre consecuencias (estudio SYS-22), no exclusivamente retroceso automático y pérdidas acumuladas.
5. Las 40 Resonancias y especialidades actuales necesitan conservar utilidad. No convertir automáticamente todas las cartas de reacción en cartas de ataque ni añadir un mazo nuevo sin necesidad.
6. Una batalla sigue siendo una acción (o parte de acción/movimiento autorizado); no ralentizar los combates básicos y la partida de 41 losetas.

## 2. Alternativas

| Modelo | Núcleo | Interacción | Carga física | Riesgo de migración |
|---|---|---|---|---|
| A. Ventana de respuesta | Compromiso y una respuesta táctica limitada tras revelación, usando cartas actuales y la opción de pasar. Poder sigue determinando victoria. | Media: lectura y réplica; dependencia de mano. | Baja | Bajo-medio; Velkar y R-35/R-40 deben conservar identidad. |
| B. Posturas tácticas + consecuencias | Cada lado compromete una postura y su Resonancia. Relación de posturas otorga ventaja táctica no equivalente a un bono fijo de Poder. Poder decide victoria; la ventaja modifica opciones y consecuencias. | Alta: dos dimensiones (resultado y cómo se resuelve). | Media-baja si hay una sola elección extra | Medio; efectos defensivos, reacción y cartas de iniciativa deben revisarse. |
| C. Intercambios múltiples | Combate en varias fases, cada lado elige acciones/cartas y acumula ventajas hasta resolver. | Alta; puede convertirse en sub-juego | Alta | Alto; mano, recursos, hitos, ritmo, turnos y cartas requerirían rediseño amplio. |

Recomendación de estudio: B, con A como control y posible versión ligera. No elegir C para todos los combates mientras no haya evidencia de duración aceptable. Aeterna puede tener reglas especiales si luego se aprueban; no asumir excepción ahora.

## 3. Prototipo B para discusión (nombres y efectos no aprobados)

Tres intenciones universales: Presión, Guardia y Finta. Propuesta circular: Presión supera Finta; Finta supera Guardia; Guardia supera Presión; idénticas = sin ventaja. No es un piedra-papel-tijera que gane el combate: la comparación de Poder y progresión se conserva.

PvP:
- Declaración, elección legal de activos (defensor humano incluido), preparación/robos.
- Ambos eligen postura y Resonancia en secreto o pasan la carta. Revelar a la vez, respetando la excepción K-19 respecto de carta (la postura no se revela anticipadamente por defecto).
- Determinar ventaja táctica. Probar una sola intervención adicional: quien tiene ventaja decide si aprovechar una oportunidad de ajustar su compromiso, o reservar la ventaja para mitigar una consecuencia si pierde. La definición concreta de coste, cartas intercambiadas, ventanas de reacciones y qué consecuencia puede mitigarse queda por aprobar. No generar Poder plano, no obtener un turno extra ni regalar PL/FA por postura.
- Resolver Riesgo autorizado, Poder final, victoria/empate, recompensa y consecuencias; una intervención como máximo, sin cadenas recursivas. Mantener regla de una Resonancia ordinaria salvo excepción; si se prueba sustitución de carta, no se suman los Poderes de ambas.

Ejemplo conceptual: atacante con 10 de Poder total frente a defensor con 9. Si la Guardia del defensor supera Presión, no gana automáticamente por postura; podría reducir una consecuencia de derrota o acceder a una respuesta, según el prototipo que se apruebe. Así, la inversión ofensiva importa y el defensor conserva capacidad de decisión. No se asigna todavía una penalización ni valor numérico nuevo.

PvE:
- Reutilizar las tres intenciones. El comportamiento de la Bestia se determina sin otro jugador ni mazo nuevo. Probar primero una correspondencia de dos caras por postura del dado de Instinto (1/6, 2/5, 3/4; cada grupo 1/3, simétrico en ajustes de Defensa). Asignación de nombres a pares y efectos pendientes, no canon.
- Con Instinto posterior al compromiso, el jugador decide carta y postura sin conocer resultado. Una distribución uniforme sola ofrece incertidumbre, no verdadera lectura de enemigo. En un segundo ensayo dar a una muestra de Bestias un patrón/tendencia pública que permita inferir su intención sin conocerla por completo. Mantener números y recompensas actuales como control; no asignar perfiles definitivos a las 24 cartas.
- Permitir que la ventaja afecte al manejo de derrota o respuesta limitada, no necesariamente más Poder. Con ello incluso un combate de una acción puede tener un resultado táctico distinto.
- Aeterna y Jefes se prueban después de básicas y medias; no ampliar ventanas de acción, no permitir reclutar K-24.

Alternativa simplificada si la postura circular resulta un azar adicional: mantener solo la ventana de respuesta de A, pero permitir una decisión postresultado sobre perder posición frente a otra consecuencia. Esa variante se estudia independientemente para SYS-22; no eliminar retroceso sin aprobación.

## 4. Requisitos de balance y validación

Antes de elegir una mecánica definitiva, definir objetivo de duración y complejidad en mesa. Prototipos de papel con mismo Poder, cartas, equipos y semillas/encuentros que control v0.75. Para cada alternativa comparar:
- duración por combate y por partida, cantidad de decisiones útiles, veces que la elección de postura/respuesta cambia resultado o pérdida;
- victorias esperadas/observadas por diferencia de Poder, victorias del menos fuerte, consumo de Resonancias, pérdidas de recursos, PL por acción;
- tasa de combates gratis, Tregua, oportunidades de Dorian y uso de Kael/Saira; Maelis/Eryndra, Velkar, Aquaris, Oryn y cartas de reacción;
- conducta de IA, privacidad de manos, desconexión al comprometer carta, tiempo de espera de ambos asientos, recuperación de partida/rejuego.
No hay resultados de simulación. No se modifica canon con este informe.

## 5. Decisiones de diseño próximas

Aprobar primero dirección A/B/C (o propuesta distinta), luego concretar ventaja táctica y consecuencias; determinar si PvE utiliza intención por patrón de enemigo, dado o combinación. Revisar solo cartas directamente incompatibles con combate elegido; no reiniciar toda la revisión por componente. Tras prototipo y aprobación, consolidar regla definitiva y reconciliar catálogo/runtime en rama de trabajo, con pruebas focales y regresiones. No integrar dev sin prueba correcta.
