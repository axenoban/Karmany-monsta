# Bloque 11C — ejecución parcial y experimento Santuario aleatorio

**Enmienda posterior:** [11D](../decisions_11d.md) adopta B para mapa41. Este informe conserva el experimento histórico de búsqueda; [balance 11D](balance_report_11d.md) documenta el modelo de ocho rondas y sus limitaciones.

Fecha: 2026-12-05. HEAD previo a ejecución: a42b51d78755f38f217c068ecd58520e55ddde70. Baseline dev: 44307865f7eab1674eaddc526a481aa28b42199f. Solicitud del propietario: continuar pruebas y evaluar mezcla L-01 con N3 en las siete posiciones interiores. **Experimento, no cambio canónico.** Mantener Tregua C provisional, 6C pendiente, VC-02B sin techo y MP-01 azar por nivel. No modificar runtime ni ramas estables.

## Evidencia ejecutada
Se ejecutó el modelo JavaScript de referencia sobre catálogos y coordenadas obtenidos del remoto. [Script reproducible](reference_checks_11c.mjs), [resultados JSON](reference_results_11c.json). Ejecutar desde raíz del repositorio con Node.js: `node docs/rules_v075/prototype_11b/reference_checks_11c.mjs`. Devuelve JSON y código de salida 1 si falla alguna comprobación. El script es análisis de reglas aisladas y exploración geométrica, no una segunda implementación de gameplay. En el entorno disponible no se encontró ejecutable Godot ni checkout local del proyecto; el runtime de dev tampoco está migrado a v0.75. No declarar PASS funcional por comprobar un modelo escrito para el reglamento.
| Caso focal relacionado | Alcance comprobado | Resultado parcial |
|---|---|---|
| SET-01 | conteo de posiciones, inicios y vecinos N1 | MODELO OK |
| SET-02 | separación de niveles de Equipos en catálogo | MODELO OK |
| EL-T01 | ventajas Ascua y distribución de las 36 afinidades | MODELO OK |
| VC-T01 | comparación de Poder/Defensa con Instinto cara5, igualdad PvE/vínculo | MODELO OK |
| VC-T02 | comparación empate defensor y afinidad (no privacidad ni Velkar) | MODELO OK |
| VC-T03 | suma de ordinarias legales sin cap | MODELO OK |
| VC-T04 | conversión única y adiciones R37, Guante, Prisma, contra Bestia | MODELO OK |
| VC-T05 | valores de Poder de Riesgo y condición aislada de modificación | MODELO OK |
| VC-T06 | ventana numérica R40 (no cadena ni resolución completa) | MODELO OK |
| OC-T04 | destino revelado, adyacente, libre; excluye ocupados y ocultos | MODELO OK |
| OC-T05 | sin salida legal (no resuelve combate PvP) | MODELO OK |
| VN-T01 | presupuesto aislado VN03 | MODELO OK |
| VN-T02 | activa Lyra y coste, no verifica efectos de mano | MODELO OK |
| VN-T03 | seis IDs guiadas en ambas ventanas | MODELO OK |
| VN-T04 | tamaño de consulta y EK aislados | MODELO OK |
| VN-T06 | resistencia de vínculo igual a Defensa final | MODELO OK |
| VN-T07 | capacidad según tabla maestra | MODELO OK |
| AG-T01 | canon no fatiga, texto de decisión | MODELO OK |
| BOS-T02 | D impresa y ausencia de duplicación en catálogo | MODELO OK |
| SAN-T02 | bono de Aeterna una vez, reducción Égida, no por impreso 0 convertido | MODELO OK |
| PL-T01 | suma hitos y Corona | MODELO OK |
21/21 comprobaciones de referencia correctas (mezcla de cálculos, invariantes y fixtures mínimos). Los 42 registros focales originales conservan estado PENDIENTE: se requiere ejecutar el caso completo, incluidas ventanas, privacidad, cartas, estado y efectos pertinentes. Las seis partidas de control tampoco se han realizado. No inventar resultados ni etiquetar como simulación completa. No se cambian reglas a raíz de esta prueba.

### Verificación adicional de combate contra Aeterna
Probabilidad condicional exacta sobre seis caras de Instinto equiprobables, con Thalvyr (Marea favorecida contra Eco), Libro III, sin Riesgo, sin otros bonos, cartas/equipos ya disponibles y legales:
| Configuración | Poder | Defensa base + habilidad antes de Instinto | Éxito |
|---|---:|---:|---:|
| Thalvyr + Libro III | 18 | 26 | 0/6 |
| + R41 | 24 | 26 | 1/6 |
| + R41 + Égida | 27 | 26 | 5/6 |
| + Velo, R12 y R41 | 32 | 28 | 6/6 |
No incluye frecuencia de construir cada combinación, coste/acciones para alcanzarla ni probabilidades de tener cartas. R-12 activa +2 D por impreso5; R-41 impreso4 no lo activa. Égida da +3 P y solo reduce bono de habilidad si existe. Sin techo global; no concluir que Aeterna sea demasiado fácil o difícil a partir de combinaciones condicionadas. Medir ronda de acceso y recursos en partidas.

## Experimento MP-AE-01
**A control:** L-01 en (0,0), N3 aleatoria en radio1.
**B experimental:** mismo mapa de 41 posiciones, barajar seis N3 y L-01 juntos en las siete posiciones interiores, reverso opaco idéntico, sin mostrar cuál es L-01. N3 desplazada puede aparecer en centro. L-01 mantiene identidad propia; N3 conserva identidad/efectos aunque esté en centro. N1/N2 e inicios sin cambio; L-01 no pasa a mazo Karmany ni añade vía de vínculo/fabricación por pertenecer espacialmente al núcleo. Conserva LO-06, SYS-41, Libro III y 1 FA por intento, única victoria, 8 PL, premios y huida. No hacer victoria automática. No cambiar reglas de objetivos por posición geométrica sin aclarar; OP-A02/ME-S2 se refieren a la loseta L-01, no a coordenada (0,0).

### Geometría exacta
4 inicios × 7 posibles ubicaciones = 28 pares. Ruta mínima ideal sin ocultas, bloqueos, costes ni combate; distancias por lados.
| Métrica | A | B |
|---|---:|---:|
| Distancia media mínima | 4 | 4 |
| Mín–máx | 4–4 | 3–5 |
| 3 pasos | 0% | 8/28 = 28,57% |
| 4 pasos | 100% | 12/28 = 42,86% |
| 5 pasos | 0% | 8/28 = 28,57% |
| L-01 adyacente a N2 | 0/7 equivalente (siempre centro) | 6/7 = 85,71% |
Cada posición periférica tiene tres vecinos N2; el centro ninguno. El atajo potencial salta una posición N3, no el requisito de Libro III; podría adelantar Sintonía y objetivo de posición. También cambia el valor territorial de controlar la entrada; con ocupación exclusiva puede concentrar competencia en una zona. No inferir ventaja real de asiento solo por distancia.
Sensibilidad: enumerar todas las combinaciones de 0–3 posiciones N2 bloqueadas estáticamente, sin otras obstrucciones ni cambios de estado. BFS por grafo axial, sin restricciones de revelación.
| N2 bloqueadas | A: media pasos | B: media pasos | A/B rutas imposibles |
|---:|---:|---:|---:|
| 0 | 4.000 | 4.000 | 0/0 |
| 1 | 4.000 | 4.024 | 0/0 |
| 2 | 4.015 | 4.054 | 0/0 |
| 3 | 4.045 | 4.094 | 0/0 |
No se observan rutas imposibles en ese conjunto acotado; no prueba que el juego sea inmune al bloqueo por jugadores/Bestias.

### Búsqueda sin información (1.792 pares de escenarios)
Modelo de un explorador, inicios revelados, demás ocultas; dos acciones por turno, máximo una Explorar por turno, Mover cuesta una; sin cartas/bonos, otros jugadores, combates, recursos, búsqueda privada ni efectos de loseta. El explorador A conoce que Santuario está en centro y prioriza avanzar radialmente; B conoce únicamente núcleo de siete, se dirige primero al núcleo y después explora ocultas interiores más cercanas por rutas ya reveladas. Desempate reproducible por hash de semilla y coordenada. 64 semillas de desempate × 4 inicios × 7 ubicaciones B; se repite control A para comparación pareada. No son partidas ni muestras independientes de balance. Resultado:
| Métrica | A | B |
|---|---:|---:|
| Exploraciones medias hasta revelar L-01 | 4.000 | 6.000 |
| Movimientos ordinarios adicionales medios | 0.000 | 0.116 |
| Acciones de búsqueda medias | 4.000 | 6.116 |
| Turno propio de descubrimiento medio | 4.000 | 6.000 |
| Turno mínimo/máximo | 4–4 | 3–9 |
| Probabilidad de revelar en el turno 8 o antes | 100% | 6/7 = 85,71% |
En B cada rango de descubrimiento 3–9 ocurre 1/7 en el modelo porque se enumeran todas las posiciones y la política no mira el objetivo oculto. El aumento de 2,116 acciones y dos turnos propios medios es exclusivamente de búsqueda; la diferencia real puede reducirse al explorar varios jugadores, con R-27, inspecciones, movimientos y efectos, o ampliarse por bloqueos y desvíos. No equiparar turno de descubrimiento con turno de desafío/victoria. En B un jugador puede encontrar el Santuario antes, pero no necesariamente estar preparado para combatir. El hallazgo tardío puede hacer que Aeterna no se revele/derrote en una partida de 8 rondas; medir, no predecir tasa real.

## Dependencias de la variante que requieren tratamiento antes de partidas completas
- **Reverso:** los siete interiores deben ser indistinguibles. Si el reverso de L-01 lo delata, el experimento deja de medir descubrimiento. Para la maqueta existente usar fundas/reversos iguales y aleatorización privada.
- R-27 Brújula Espiritual ya permite consultar N3 o Santuario, por lo que funciona sin cambio.
- EQ-27 Mapa de las Derivas, Saira activa, N2-04 Atalaya Exterior y N2-10 Puente de Atalaya consultan ocultas N3; Alderion consulta del mismo nivel. Si los siete reversos son iguales, no es verificable de antemano si una oculta concreta tiene identidad N3 o L-01. Propuesta exclusivamente experimental para partidas B: en las consultas dirigidas a ocultas N3, tratar las siete posiciones del núcleo como categoría espacial de consulta; una vez reveladas, conservar identidad/efectos. No conceder vínculo N3, Forja o PL de N3 por estar en L-01. Alderion usar mismo grupo espacial para consultas entre ocultas, sin redefinir recompensas de primera revelación ni primera entrada Saira. No modificar catálogos; pedir confirmación para este ajuste experimental o dejarlo BLOQUEADO cuando ocurra, nunca filtrar identidad privada por validación de acción. No aplicar a control A.
- OP-E01/E03/A01, ME-A1/K2/S1 y otros requisitos explícitos N3 deben usar identidad N3, incluida N3 en (0,0); L-01 sigue Santuario distinto. OP-A02/ME-S2 usan L-01. No redefinir «N2 o superior» en otros efectos sin decisión; usar tratamiento canónico existente. R-27, HU-01/02 y Sintonía siguen referencia por identidad real, no coordenada central. Revisar también requisitos de entrada de EQ-20/R-23/Zephyr/Saira si aparece interpretación ambigua; no cambiar por inferencia.
- Una exploración temprana de L-01 puede dar 1 FA global al primer visitante, ayudar a Libro III (si tenía los demás recursos), pero no sustituye el FA de intento ni la habilidad de vencer; la elección de Sintonía ocurre antes del intento y solo una vez por jugador. La Forja, Cueva/Fisura y vínculo N3 cambian de ubicación relativa; conservar límites de producción. Una N3 en centro puede quedar menos accesible que antes. Medir diferencias.
- Preparar prueba adicional B por cada partida A (mismos jugadores/entrenadores/asientos y orden de mazos/azar exterior). Para emparejar barajado, mantener orden N3 del A y elegir uniformemente una de las siete posiciones para L-01; intercambiar L-01 y N3 de esa posición, si sale centro no cambia; esto genera uniforme todas las permutaciones si N3 en A era uniforme. En pruebas de mesa real alternar cuál variante se juega primero y ocultar disposición a jugadores; no repetir con conocimiento del mapa sin registrar sesgo. Comparar seis pares (12 partidas totales, aún pendientes). Protocolo de 42 focales primero se conserva.
- Medir ronda de revelación y primer visitante, quién recibe FA global, ronda de Libro III, intento/victoria, quién y cuándo completa OP-A02/ME-S2, acceso a N3/Forja, PL por fuente y diferencia por asiento, bloqueos en núcleo, duración y diversión. Registrar partidas en que L-01 no aparece o no se enfrenta, sin excluirlas de medias. No usar una partida con el mismo mapa conocido para inferir sorpresa.

## Recomendación provisional
Probar B como variante separada. Potencial: mayor incertidumbre y exploración, reduce carrera predecible al centro y permite rutas diferentes. Riesgo: retrasa descubrimiento medio y aumenta asimetría territorial; especialmente en 8 rondas podría dejar el legendario fuera de juego. La distancia media idéntica no implica balance idéntico. No recomendar adoptarla definitivamente antes de probar grupos 2–4. El cambio requiere aclarar consultas ocultas N3 para conservar secreto. El control mantiene MP-01 aprobado. No mover el Santuario en mitad de una partida, ni añadir carta o loseta.

## Estado
21 comprobaciones parciales correctas, 1.792 pares de búsqueda, 0/42 casos integrales y 0/6 partidas completas A; B adicional pendiente. No hay pruebas de Godot ejecutadas. No se ha tocado código ni ramas estables. Los registros de pruebas mantienen PENDIENTE; [match_comparison_aeterna.csv](match_comparison_aeterna.csv) preparado. Siguiente: ejecutar casos integrales en mesa/prototipo validado, resolver elegibilidad de consultas ocultas de B, después seis pares A/B. 