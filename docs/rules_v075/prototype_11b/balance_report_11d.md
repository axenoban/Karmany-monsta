# 11D — resultados de partidas por rondas (modelo restringido) y balance
Fecha 2026-12-05. [Decisión de mapa](../decisions_11d.md): L-01 mezclada con N3; A centro fijo es control, B es montaje aprobado de 41. No cambiar compacto22 por inferencia. Tregua C provisional, 6C pendiente, VC-02B sin techo, azar por nivel.

## Alcance, reproducibilidad y limitaciones
Se ejecutaron 240 recorridos completos de ocho rondas, 120 pares A/B: 20 semillas por tamaño 2/3/4 y por política equilibrada/ancestral. Semillas 12001+100*n+j, j=0..19; mismo orden de mazos, asientos y azar inicial para ambos mapas. Las trayectorias consumen dados/cartas de forma diferente. Dos políticas utilizan prioridades heurísticas explícitas, no jugadores humanos ni optimización estratégica exhaustiva. Políticas distintas sobre mismas semillas no son muestras independientes. No alterar estadísticas o canon por estas medias. El script [modelo](restricted_round_model_11d.mjs) se reproduce desde raíz con Node.js: `node docs/rules_v075/prototype_11b/restricted_round_model_11d.mjs`. [Resultados](restricted_round_results_11d.json) incluyen agregados y 240 resultados individuales de partida, con puntuaciones por jugador. Comparar agregados, no exigir identidad de formato JSON del archivo (se guardó resumen de ejecuciones).
**No se ejecutó el reglamento completo.** El modelo aislado consume catálogos reales y termina ocho rondas; no constituye segundo runtime ni reemplaza KarmanyFullMatchSession. No modela exhaustivamente ventanas/reacciones, todas las Resonancias de utilidad (por ejemplo R-21/22/23/24/25/26/28), movimientos extra EQ-20/24 y Saira, inspecciones privadas/elección avanzada de Velkar y Alderion/EQ-27, todas las protecciones y disparadores de +0 de Maelis/Medallón, ni Supervivencia completa, mulligan, preparación o políticas humanas. Algunas consecuencias obligatorias y ventanas permanecen simplificadas y requieren auditoría; la selección de activo, orden de efectos, clasificación de Bestia frente a Jefe y descuentos no se consideran paridad certificada. Se usa una misión fija por entrenador según política del script y estrategia de cartas/equipos limitada. No hay validación de información privada en UI, guardado, red, diversión o duración física. No existe motor local v0.75 ni Godot en entorno de ejecución. El registro oficial focal y las seis partidas físicas/integrales permanecen PENDIENTE, no escribir PASS en ellos.
Primer lote de modelo finalizado; revisión detectó fallos de timing/consulta y política poco orientada a Aeterna. Se añadió política ancestral, se corrigió el primer fallo de estado (reemplazo del activo cuando Libro lleno en llamada) sin debilitar asserts; ocho ejecuciones fallaban antes de corrección, se repitió el lote completo. Último lote: 240 terminadas, 0 errores detectados por invariantes de conservación de 41 Resonancias, 28 vinculables, 37 Equipos, 24 Bestias, no solapamiento de jugadores/Bestias, recursos no negativos, capacidad, activo válido y suma de PL. No prueba ausencia de errores de regla.

## Comparativa agregada (120 por mapa, 360 observaciones de jugador por mapa)
| Métrica | A | B |
|---|---:|---:|
| PL medio jugador | 6.78 | 6.99 |
| PL medio ganador | 11.12 | 11.28 |
| Diferencia ganador-último | 8.07 | 8.09 |
| Revelación L-01 | 98.3% | 92.5% |
| Ronda media de revelación, solo si revelada | 4.87 | 4.63 |
| Al menos un intento Aeterna | 15.8% | 15.0% |
| Victoria Aeterna | 0.8% | 0.8% |
| Libro II o superior | 67.2% | 63.1% |
| Libro III | 15.0% | 15.3% |
| Karmany vinculados al final | 2.00 | 1.95 |
| Elementos distintos al final | 1.81 | 1.74 |
| Equipos equipados al final | 0.76 | 0.76 |
| Misión cumplida | 40.8% | 40.8% |
| PvP por partida | 0.63 | 0.69 |
| PvE por partida (incl Aeterna) | 2.80 | 3.05 |
| Victorias PvE | 67.3% | 68.0% |
| Éxito vínculo por combate | 85.1% | 82.0% |
| Fabricaciones B/A/AN | 233/56/12 | 233/52/9 |
Solo 1 de 120 en cada mapa termina con ganador >=25 PL (máximo 26); no equivale a duración de Carrera, que no tiene límite de rondas. No reducir objetivo sin partidas reales. B: 21 intentos y una victoria; A: 24 intentos y una victoria. Media condicional de ronda de descubrimiento baja en B, pero 9 de 120 no revelan vs 2 de 120 en A; no confundir con hallazgo universal más rápido.

## Sensibilidad a política
| Política / mapa | Revelación | Intento | Libro III | PL ganador |
|---|---:|---:|---:|---:|
| balanced A | 100.0% | 0.0% | 7.8% | 11.75 |
| balanced B | 100.0% | 0.0% | 7.8% | 11.60 |
| ancestral A | 96.7% | 31.7% | 22.2% | 10.48 |
| ancestral B | 85.0% | 30.0% | 22.8% | 10.95 |
La política equilibrada no intentó Aeterna en ningún mapa; la ancestral incrementó intentos, pero victoria fue 1/60 en ambos. Esto identifica un posible cuello de botella de economía/tiempo/combate, no prueba que Aeterna deba ser nerfeada. Probar también 9 rondas y Carrera, con políticas que combinen desarrollo y caza. No atribuir todos los déficits al cambio de posición.
## Segmentos
| Segmento | Positivo observado o previsto | Riesgo / acción recomendada |
|---|---|---|
| Mapa y exploración | Puntuación y dispersión global similares, rutas variables, Santuario aparece antes en ciertos asientos. | B tiene 9/120 sin revelar; 103/111 primeros visitantes empatan o son los más cercanos geométricamente. Medir asientos y consultas reales. |
| Economía y Libro | Libro III 15.3% en B frente 15.0% en A; sin modificar coste. | Libro II+ baja a 63.1%; Libro III llega en ronda media 6.22 entre quienes lo logran. Registrar FA y gastos de preparación, comparar 8/9 rondas. |
| Vínculo y elementos | 1.95 criaturas y 1.74 elementos de media en B; 128 intentos por combate, 105 éxitos, 332 pagos exitosos en política. | 25.8% acaba con una sola criatura; 36.1% un único elemento; 10.3% tres elementos. No añadir capacidad; medir coste de llamada de dos acciones, guiado, variedad y cambio real de activo. |
| PvE, Jefes | 68.0% éxito agregado (incl leyenda), 3.05 encuentros/partida. | Mezcla categorías y selección por política, no prueba equilibrio de los 24 enemigos; revisar por categoría y habilidad. |
| PvP/huida | 0.69 duelos y 1.67 huidas totales medias por partida B, sin solapamientos al cierre. | Pocos duelos para evaluar Tregua C o Dorian; huida, ocupación, defensa y poderes reactivos requieren casos focales completos. |
| Resonancias/Riesgo | Cálculos de cupo y combinaciones ya comprobados en 11C; 104 lanzamientos en B, 30 caras finales 5/6. | Modelo omite cartas y ventanas; no concluir balance del mazo, no cap ni expansión 6C sin datos válidos. |
| Equipos/mercado | 233 básicos, 52 avanzados, 9 ancestrales fabricados en B. Tres mazos operan con conservación. | 52.5% jugadores sin Equipo al final, 10.8% con tres; fabricación avanzada/ancestral poco representada. Nara favorecida por política de fabricación, no nerf automático. |
| Misiones y puntuación | 40.8% misión cumplida, objetivos 2.12 PL/jugador, hitos 1.69, misiones 1.63. | Ganador medio 11.28 PL en 8 rondas; objetivo de Carrera 25 no puede evaluarse con estos recorridos. Comparar fuentes y tiempos con mesa. |
| Santuario/Aeterna | Requisitos y premio no cambian; misma victoria 1/120. | 18/120 partidas B con intento; 9/120 sin descubrimiento. Política y coste de preparar build son cuellos potenciales; no bajar Defensa todavía. |
| Simplificación | Sin fatiga ni visibles, ocupación exclusiva y capacidad verificables, menos seguimiento. | Aún se necesitan pruebas integrales de retorno/huida, vínculo, recuperación y límites; no medir diversión/duración desde CPU. |

## Entrenadores (descriptivo, muestra no equilibrada ni prueba causal)
| Entrenador | n por mapa | PL A | PL B | Misión B |
|---|---:|---:|---:|---:|
| Alderion | 46 | 8.89 | 9.35 | 52.2% |
| Lyra | 38 | 4.63 | 4.63 | 21.1% |
| Dorian | 52 | 8.65 | 8.63 | 53.8% |
| Nara | 44 | 5.93 | 5.98 | 40.9% |
| Maelis | 44 | 6.20 | 6.77 | 63.6% |
| Kael | 32 | 6.00 | 6.69 | 9.4% |
| Saira | 58 | 7.64 | 7.36 | 48.3% |
| Oryn | 46 | 5.15 | 5.65 | 21.7% |
Prioridad de prueba específica: Lyra 4.63 PL y 21.1% misión, pero 2.21 vinculados; Kael 9.4% misión seleccionada K1; Oryn 21.7% misión; Nara 2.86 equipos con solo 5.98 PL; Alderion y Dorian más PL en este modelo. No ranking definitivo: políticas, misiones fijas, cartas, asientos, muestras, interacciones incompletas y omisión de movimientos sesgan resultados. No retocar efectos. Evaluar con estrategias especializadas y ambas misiones. 
## Siguiente prueba
PR-01 continúa: ejecutar los 42 casos integrales sobre mesa o futura migración v0.75, primero ocultación/consulta, vinculación/reemplazo, cupos/Riesgo, huida y exclusividad, mercado y objetivos; luego seis partidas B 2/3/4 y comparador A si útil. Casos adicionales: L-01 en cada una de siete posiciones, N3 centro, consultas sin filtración, objetivos por identidad, Sintonía previa, FA, bloqueo y huida, victoria/desactivación. Priorizar 8 vs 9 rondas y una Carrera 25, medir oportunidad y satisfacción por jugador. Mantener Tregua C, 6C pendiente y sin techo hasta datos válidos. No cambiar reglas por el modelo. No merge. 
