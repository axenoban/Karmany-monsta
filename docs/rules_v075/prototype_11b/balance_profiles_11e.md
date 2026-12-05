# 11E — Simulaciones ampliadas por experiencia, estrategia y combinación

Fecha: 2026-12-05. HEAD de inicio comprobado 26df2f5350373852e944dca17c4e718d0dbf6e02; baseline dev 44307865f7eab1674eaddc526a481aa28b42199f. Solo QA documental de la feature. Aeterna aleatoria en núcleo N3/L-01 de mapa41, Tregua C provisional, 6C pendiente, VC-02B sin techo. Sin cambios de costes, reglas, estadísticas ni ramas estables.

## Método y alcance
[Modelo reproducible](profile_model_11e.mjs), [registros por partida/jugador e intentos de Aeterna](profile_results_11e.json), [resumen](profile_summary_11e.json), [cálculo de combinaciones](aeterna_build_checks_11e.mjs) y [resultados de combinaciones](aeterna_build_results_11e.json). Desde la raíz, Node.js: `node docs/rules_v075/prototype_11b/profile_model_11e.mjs`; `node docs/rules_v075/prototype_11b/aeterna_build_checks_11e.mjs`. El primer comando emite resultados completos; JSON guardado contiene subconjunto de campos de cada recorrido; agregados reproducibles. No es una implementación paralela autorizada de gameplay; sigue siendo herramienta aislada de sensibilidad. Conserva las fuentes normativas del 11D.

432 ejecuciones = 4 cohortes (principiante, semiexperto, experto y mixto) × 3 tamaños (2,3,4) × 3 modalidades (8,9,Carrera25) × 12 semillas. 36 semillas de mapa/mazo base, reutilizadas entre modalidades/cohortes: no son 432 mapas independientes. Entrenadores y asientos barajados; distribución de observaciones desigual. Estilos equilibrado, explorador, duelista, cazador, fabricante, vinculador y ancestral; algunas políticas se asocian deliberadamente al Entrenador. No inferir causalidad ni ranking humano de estas medias. Principiante: mayor ruido de decisión, preferencia de Poder base, misión 1; semiexperto: planificación de rutas y recursos con ruido moderado; experto: planificación determinista, afinidades, diversidad, ahorro de cartas y movimientos gratuitos; mixto: tres perfiles rotados. Los niveles son etiquetas de heurística, no medición de personas. Las misiones 1/2 se alternan para perfiles no nuevos; no se garantiza asignación equilibrada.
Carrera termina al cierre de ronda cuando se alcanza 25 PL; corte técnico de observación 40 rondas, NO límite de juego: 8 censuradas sin ganador oficial. Partidas fijas siempre completan sus rondas. Se ejecutaron 5.480 rondas; 424 terminadas, 8 censuradas, 0 fallos de invariantes en lote final. No medir duración humana en minutos a partir de CPU.

Cambios de QA respecto al 11D: consulta adicional/discount excluyente Lyra, mejores rutas a recursos/talleres/guiado y combate, ambas misiones, selección de activo según perfil, mulligan simplificado, premios alternativos de Aeterna, elección de FA o cartas en Sintonía, algunas Resonancias y desplazamientos opcionales, registro de intentos y categorías. Lote intermedio 288: 24 censuradas, excesivo movimiento/recolección y semillas correlacionadas; se sustituyó PRNG, amplió semillas, penalizó repeticiones como heurística de decisión (no regla), mejoró objetivo de PL y se repitió. No comparar causalmente con 11D ni con lote intermedio. Código/resultado intermedio conservados por historia Git.
**Límites materiales:** no se implementó toda la interacción canónica. Persisten simplificaciones de preparación, consultas, ventanas, prioridades, elección de Velkar, R-31/39/40, efectos de carta y Equipo, movimiento obligatorio con combate, Supervivencia, reservas y descuentos, habilidades de recuperación, requisitos de objetivos y misiones, tratamiento de modificadores de Riesgo y condiciones de determinadas cartas. Algunas utilidades/reacciones nunca se eligen; no inferir que sean débiles por cero usos. El modelo no garantiza legalidad íntegra de cada secuencia de acción, solo controles de conservación/ocupación/recursos/capacidad/PL. Algunos efectos de pasos gratuitos son aproximaciones; no trasladar sus timings a canon ni runtime. Sin pruebas Godot, ni mesa física, ni 42 focales integrales PASS. No declarar "broken" por porcentajes de este modelo. Resultados de combos abajo son fixtures separados con reglas específicas y condiciones explícitas.

## Modalidades
| Modalidad | Iniciadas/terminadas | PL medio jugador (incl censura) | Ganador medio (terminadas) | Rondas media terminadas | Libro III | 3 Karmany | 3 Equipos | Misión | Aeterna revelada | Intentos/victorias |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 8 | 144/144 | 6.59 | 10.84 | 8.00 | 13.9% | 18.8% | 10.2% | 35.0% | 126/144 | 5/0 |
| 9 | 144/144 | 7.73 | 12.35 | 9.00 | 19.0% | 22.0% | 10.9% | 38.9% | 131/144 | 5/0 |
| race25 | 144/136 | 17.76 | 26.24 | 19.94 | 66.0% | 63.0% | 20.1% | 60.6% | 143/144 | 55/9 |
Carreras censuradas: 28412/new (24 PL); 28202/semi (24 PL); 28204/semi (21 PL); 28206/semi (19 PL); 28209/semi (23 PL); 28301/semi (17 PL); 28403/semi (22 PL); 28412/semi (23 PL). Ningún ganador fijo alcanza 25 PL, no comparar directamente victoria fija con Carrera. Carrera 136/144 alcanza meta, media 19,94 rondas solo terminadas. No imponer 40 como límite. Por número jugadores:
| Jugadores | PL jugador 8r / 9r | Carrera terminadas | Carrera rondas terminadas | Brecha final Carrera | Victorias Aeterna Carrera |
|---:|---:|---:|---:|---:|---:|
| 2 | 7.52 / 8.85 | 44/48 | 20.93 | 12.82 | 2 |
| 3 | 6.66 / 7.93 | 47/48 | 19.70 | 15.85 | 4 |
| 4 | 6.08 / 7.02 | 45/48 | 19.22 | 18.24 | 3 |

## Experiencia y estilos
Mesas mixtas de 8/9 rondas, 72 observaciones por perfil (victoria fraccional si compartida):
| Perfil | PL medio | Fracción ganadora | Libro II+ | Misión |
|---|---:|---:|---:|---:|
| Principiante | 6.86 | 31.9% | 59.7% | 22.2% |
| Semiexperto | 7.54 | 36.1% | 66.7% | 41.7% |
| Experto | 8.25 | 31.9% | 73.6% | 41.7% |
Perfiles expertos completaron 36/36 carreras, 18,06 rondas de media terminadas; nuevos 35/36, 21,57; semi 29/36, 21,48; mixto 36/36, 19,00. Dependencia de heurística; no predicción de habilidad humana.

Estilos, solo 8/9 rondas:
| Estilo | n | PL medio | Victoria/esperada por tamaño de mesa | Equipos medios | 3 vinculados | PvP iniciados |
|---|---:|---:|---:|---:|---:|---:|
| Equilibrado | 120 | 6.60 | 0.84 | 0.60 | 25.0% | 0.14 |
| Explorador | 204 | 8.28 | 1.32 | 0.81 | 15.2% | 0.13 |
| Duelista | 98 | 8.66 | 1.31 | 0.73 | 14.3% | 1.27 |
| Cazador | 108 | 6.66 | 0.74 | 0.93 | 4.6% | 0.20 |
| Fabricante | 120 | 6.25 | 0.84 | 2.08 | 8.3% | 0.13 |
| Vinculador | 110 | 6.84 | 1.03 | 0.48 | 60.0% | 0.06 |
| Ancestral | 104 | 6.13 | 0.66 | 0.43 | 19.2% | 0.04 |
Ratio victoria observada / suma 1/n de sus mesas, 1=referencia uniforme; descriptivo, no ajusta asientos, estilos, semillas o entrenador. Duelista/explorador más eficientes en corto; fabricante/ancestral invierten desarrollo, cazador más rentable en Carrera. No confundir fabricación con victoria garantizada.

## Entrenadores y misiones
| Entrenador | n fijo | PL fijo | Victoria/esperada fijo | 3 Equipos fijo | 3 Karmany fijo | Misión fija | PL Carrera incl censura |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Alderion | 96 | 8.80 | 1.31 | 2.1% | 26.0% | 70.8% | 19.08 |
| Lyra | 96 | 8.50 | 1.44 | 0.0% | 49.0% | 67.7% | 16.71 |
| Dorian | 80 | 9.05 | 1.40 | 0.0% | 8.8% | 56.3% | 18.50 |
| Nara | 80 | 6.04 | 0.71 | 96.3% | 0.0% | 33.8% | 15.18 |
| Maelis | 104 | 5.04 | 0.62 | 1.9% | 13.5% | 34.6% | 13.94 |
| Kael | 112 | 6.09 | 0.85 | 3.6% | 15.2% | 5.4% | 19.71 |
| Saira | 168 | 7.68 | 1.01 | 0.0% | 25.6% | 26.2% | 18.39 |
| Oryn | 128 | 6.45 | 0.72 | 4.7% | 18.0% | 21.9% | 19.28 |
Nara 77/80 (96,25%) con 3 Equipos en fijo, 40/40 en Carrera incl censura; especialidad de fabricación efectiva. Resto 14/784 (1,79%) con 3; 368/784 sin Equipo. Entre no Nara con estilo fabricante 8/62 con tres. No reducir precios de todo el catálogo por este dato: investigar acceso/timing/planificación, coste de oportunidad y poder de Equipo. Lyra 47/96 con tres (49%); 57/96 Libro II+, 47/57=82,46% con tres condicionado a capacidad; en Carrera 41/48 con tres (85,4%). Resultado responde a auditoría anterior: no se perdió la actualización. No aumentar capacidad ni eliminar costes por inferencia.
Misiones fijas, cada una 4 PL+1FA:
| ID | Éxitos/observaciones | Tasa |
|---|---:|---:|
| ME-A1 | 20/44 | 45.5% |
| ME-A2 | 48/52 | 92.3% |
| ME-D1 | 39/64 | 60.9% |
| ME-D2 | 6/16 | 37.5% |
| ME-K1 | 2/76 | 2.6% |
| ME-K2 | 4/36 | 11.1% |
| ME-L1 | 60/74 | 81.1% |
| ME-L2 | 5/22 | 22.7% |
| ME-M1 | 36/78 | 46.2% |
| ME-M2 | 0/26 | 0.0% |
| ME-N1 | 12/34 | 35.3% |
| ME-N2 | 15/46 | 32.6% |
| ME-O1 | 21/82 | 25.6% |
| ME-O2 | 7/46 | 15.2% |
| ME-S1 | 16/124 | 12.9% |
| ME-S2 | 28/44 | 63.6% |
Mayor contraste: A2 48/52, L1 60/74, S2 28/44; K1 2/76, K2 4/36, M2 0/26, S1 16/124. Especialmente K1 sesgada por política que usa Resonancias, S1 por planificación de pasos, M2 por única O+0 impresa y conversiones incompletas. 6C pendiente; no aprobar automáticamente ni cambiar misión. Probar ambas misiones con estrategia específica y mismas semillas.

## Combate, economía y fuentes de PL
| Categoría | Encuentros | Victorias | Tasa |
|---|---:|---:|---:|
| Básicas | 1885 | 1770 | 93.9% |
| Medias | 1482 | 973 | 65.7% |
| Complejas | 177 | 75 | 42.4% |
| Jefes | 6 | 6 | 100.0% |
| Aeterna | 65 | 9 | 13.8% |
| Vínculo combate | 431 | 339 | 78.7% |
Solo seis Jefes (todos vencidos): tamaño insuficiente para balance. Básicas 94% (mezcla de primeras y repetidas; jugadores seleccionan encuentros), medias 65,7%, complejas 42,4%. Riesgo de farmear básicas en Carrera si los incentivos hacen preferible repetirlas; verificar individualmente y respetar opciones/límites. PvP 0,70/0,79 por partida fija, 1,92 Carrera; Dorian 1,56 ataques por observación fija y 5,18 Carrera, no demuestra abuso de Tregua. 2.200 movimientos gratuitos según modelo; 1.273 huidas. No prueba que no existan bloqueos reales.
| Fuente | PL totales | % del total observado |
|---|---:|---:|
| bestia | 3941 | 28.4% |
| objetivo | 3423 | 24.7% |
| hitos | 2904 | 20.9% |
| mision | 2324 | 16.8% |
| pvpAtaque | 522 | 3.8% |
| pvpDefensa | 460 | 3.3% |
| habilidad | 113 | 0.8% |
| aeterna | 72 | 0.5% |
| riesgo | 50 | 0.4% |
| jefe | 30 | 0.2% |
| corona | 12 | 0.1% |
| equipo | 11 | 0.1% |
Fabricaciones: 1130/265/105 B/A/AN (incl reemplazos, no equivale a inventario final). Recursos no negativos y conservación de mazos verificadas, no equilibrio económico certificado.

## Aeterna
65 intentos en 34 de 432 recorridos, 9 victorias (13,85% por intento); todos en Carrera. 400 revelaciones. En Carrera 26/144 partidas con intentos, 9/144 victorias, 5 de los 9 vencedores de Aeterna ganaron también la partida (no victoria automática). Ronda mínima de victoria 12, máxima 22, media 16. Logs de victoria reales del modelo (configuración al combatir, no colección final):
| Semilla / grupo | Jugadores | Ronda | Entrenador | Karmany | Cartas O / R | P / D | Riesgo | Ganó partida |
|---|---:|---:|---|---|---|---|---:|---|
| 28201/new | 2 | 16 | Oryn | K-21 | R-12 | 28/27 | 5 | No |
| 28307/new | 3 | 15 | Maelis | K-22 | R-02 | 30/30 | 5 | No |
| 28405/new | 4 | 15 | Nara | K-02 | R-02 / R-40 | 28/28 | 6 | No |
| 28303/semi | 3 | 22 | Oryn | K-23 | R-15 | 26/26 | 6 | Sí |
| 28306/semi | 3 | 18 | Oryn | K-29 | R-02 | 34/29 | 6 | Sí |
| 28409/semi | 4 | 12 | Oryn | K-29 | R-07 | 32/26 | 6 | No |
| 28209/expert | 2 | 19 | Oryn | K-22 | R-02 | 33/28 | 6 | Sí |
| 28306/expert | 3 | 13 | Oryn | K-23 | R-12 | 28/28 | 5 | Sí |
| 28409/mixed | 4 | 14 | Saira | K-22 | R-12 / R-40 | 29/29 | — | Sí |
No extrapolar tasa de victorias de población. Faltó oportunidad de preparación en 8/9r: no ajustar Defensa 26 solo por ausencia de victorias en fijas. Probar rutas preparadas y Carrera con políticas más eficientes.

## Fixtures de combinaciones exactas sin Riesgo
Todas con Libro III, sin modificadores adicionales, disponibilidad de cartas/componentes ya reunida. P antes de cierre; D antes de Instinto, P>=D. R40 solo si provisionalmente pierde por 1–4; no más de una reacción. Velo permite dos O, no reacción. 
| Combinación | P inicial | D previa | Victorias/6 |
|---|---:|---:|---:|
| Thalvyr sin cartas | 18 | 26 | 0/6 |
| Thalvyr + Convergencia | 24 | 26 | 1/6 |
| Thalvyr + Ira | 26 | 28 | 1/6 |
| Thalvyr + Convergencia + Égida | 27 | 26 | 5/6 |
| Thalvyr + Convergencia + Catalizador | 28 | 26 | 6/6 |
| Thalvyr + Convergencia + Último Aliento | 24 | 26 | 6/6 |
| Thalvyr + Ira + Último Aliento | 26 | 28 | 6/6 |
| Thalvyr + Velo + Ira + Convergencia | 32 | 28 | 6/6 |
| Thalvyr + Velo/Catalizador/Sello + Ira/Convergencia | 40 | 28 | 6/6 |
| Runakar + Ira | 25 | 29 | 0/6 |
| Runakar + Ira + Catalizador | 29 | 29 | 4/6 |
| Eryndra + R37 + Guante + Prisma | 21 | 26 | 0/6 |
| Kael + Thalvyr + Convergencia | 26 | 26 | 4/6 |
R40 + Thalvyr + R41 o R12 garantiza éxito condicional sin Equipo, con dos cartas distintas y el Karmany correcto, no requiere techo global. Coste de progresión con Thalvyr por pago: 2 MN+5 MR+6 EK+3 FA (Libro II/III, un intento, vínculo; no acciones, descuentos ni otros componentes). Velo+Catalizador+Sello eleva a P40 con dos ordinarias; coste de esa ruta incluyendo vínculo por pago 2 MN+7 MR+11 EK+6 FA; inversión enorme y 3 Equipos, no prueba abuso. Dos cartas concretas en una mano uniforme aleatoria de 5 de 41: 1,22%; no es probabilidad de obtenerlas a lo largo de partida. No cap por inferencia. 
Eryndra + R37 + Guante + Prisma: P21 vs Aeterna 26±2; 0/6 sin Risk u otros bonos. Contra Bestia R37 aporta +2 propio adicional, no Legendario. R37 es la única O de +0 impreso entre 41; mano inicial uniforme5 5/41=12,2% de contenerla. Maelis y Eryndra pueden convertirla; Maelis no acumula otra conversión, su pasiva +0 también se activa con utilidades/reacciones legales. 6C pendiente: tratar como escasez ya identificada, no declarar efecto inútil.
PvP fixture aritmético: Velkar (Vendaval P11) + Dorian primer duelo +3 =14 frente a Runakar defensor (Mineral P13 y ventaja +1=14; +2 propio no aplica PvP); si rival revela R01 (+4), Velkar puede elegir R10 (+6 por ordinaria rival) y obtener 20 vs18 antes de reacciones. Si rival R05 (+6), empate 20 favorece defensor, Riesgo y reacciones pueden cambiarlo. Ventaja de información no victoria automática. Requiere pruebas integrales de Velkar; modelo no explota plenamente su selección informada.
Candidatos a estrés: Thalvyr/R40 (bajo coste relativo de build), Thalvyr/Velo/R12/R41, Dorian/Velkar/R10, Nara/Kit/talleres, Maelis/Eryndra/Guante/Prisma, Oryn/Riesgo/R39; investigar especialmente K1/K2 y M2. No declarar ninguna combinación broken ni nerf confirmado. 

## Siguiente alcance
1. Validar los 42 casos focales y ampliaciones de 11D, especialmente ventanas/combinaciones, adquisición y movimientos gratis.
2. Partidas integrales en mesa/prototipo fiel, rotar Entrenadores y estilos; comparar 8/9/Carrera con asientos y ambos objetivos/misiones. Medir duración, frustración, ocupación, recursos por tipo, PL/acción, rendimiento condicionado a preparación; en particular 2/3 Equipos para no Nara, 3 vinculados con Lyra y disponibilidad N3.
3. Evaluar si la ruta de cazador produce PL repetitivos de baja dificultad, si misiones especializadas se convierten en puntuación equivalente, y si Aeterna aparece/vence en una proporción satisfactoria. Priorizar revisión de política de simulación, no cambiar canon sin datos y aprobación. Conservar 6C, Tregua C, sin techo, mapa aleatorio. No integrar dev/main.
