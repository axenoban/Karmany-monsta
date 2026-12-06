# Bloque 9C — puntuación sin registros adicionales y últimas reglas

**Resolución posterior:** las quince propuestas aprobadas en [decisions_09c.md](decisions_09c.md). SP-05 elige simultaneidad ME-L1, SP-08 conserva ME-M2, SP-12 nueva pasiva Saira. La tabla siguiente preserva comparación histórica.

Fecha 2026-12-04. Base 249f69c8efca4fd20863e5ac8392b1e1adad3e84. Fuentes: [9B](decisions_09b.md), objectives_missions_catalog.md, trainer_catalog_8.md, master_v075.md, decisions_01a.md/01c.md/01d.md, decisions_elemental_02.md, decisions_06a.md y enmienda 6B. Estado: propuestas pendientes, no modificar catálogos por esta revisión. 6C pendiente, VC-02B sin techo. Prioridad propietario: evitar contadores y registros adicionales.

## Criterio
Preferir estados observables (posición, Libro, Karmany, Equipos, recursos, hitos ya existentes) o hechos comprobables en la resolución del turno actual; no exigir historial de visitas/revelaciones/combates acumulado durante varias rondas. Una condición con dos movimientos del mismo turno se observa en mesa; no requiere contador persistente. En digital validar en autoridad, no en UI. Conservar reclamación de objetivo público al fin del turno y misiones durante su propio turno cuando cumplan. Para objetivos de evento del turno, comprobar que ocurrió en ese turno, no después de que se olvide; condiciones estado al cierre. Propuestas no son equivalencias matemáticas de dificultad: cambian rutas, validar PL y recompensa FA con partidas. No cambiar 12/16 cartas, puntuaciones, familias, nombres ni hitos sin aprobación.

## 12 objetivos: siete propuestos para cambio, cinco conservados
| ID | Vigente resumido | Propuesta | Impacto |
|---|---|---|---|
| OP-E01 | Visita 5 distintas | Termina tu turno en N3 con al menos un Karmany en reserva. | Exploración profunda y estado visible; cambia visitas por profundidad. |
| OP-E02 | Revela 4 | Explora una loseta N2 o superior teniendo Libro II o superior. | Una exploración relevante, no historial; Libro añade coste. |
| OP-E03 | Mueve a 3 reveladas distintas | En un mismo turno, muévete desde una N1 revelada a una N2 revelada y luego a una N3 revelada. | Ruta observable; dos pasos consecutivos voluntarios, gratuitos o pagados, sin contar retroceso/explorar; requiere mapa previamente revelado. |
| OP-D01 | Vincula 1 no inicial | Conservar. | Evento único al final de turno correspondiente; no contador. |
| OP-D02 | 3 Equipos equipados | Conservar. | Estado visible. |
| OP-D03 | Libro II+ y reserva | Conservar. | Estado visible. |
| OP-C01 | Derrota 3 Bestias | Derrota una Bestia compleja o un Jefe durante tu turno. | Hito de dificultad, no historial de 3. |
| OP-C02 | Juega Resonancias en 3 combates | Gana un combate usando dos Resonancias legales. | Usa regla 6B (ordinaria+reacción o Velo dos ordinarias); no utilidad que no ocupe cupo, ni evasión sin combate. Más exigencia táctica, medir disponibilidad. |
| OP-C03 | Gana 1 PvP desde R2 | Conservar. | Evento único; si defensor gana fuera de turno, sigue derecho a reclamar en siguiente propio turno conforme SYS-34; recordar ese hecho puntual. No introducir contador de combates. |
| OP-A01 | Entra 2 N3 distintas | Termina tu turno en N3 con un Equipo ancestral equipado. | Profundidad + preparación; premio de Equipo cuenta para estado, no hito de fabricar. |
| OP-A02 | Llega Santuario con Libro II+ | Termina tu turno en el Santuario con Libro II o superior. | Estado, no historial; exige permanecer; visita tras victoria sigue física, no reactivar funciones. |
| OP-A03 | Libro II+, 2 Equipos, 1 FA al final turno | Conservar. | Estado visible. |
Agrupar SP-01 E01/02/03 (3 PL), SP-02 C01/02 (4 PL), SP-03 A01/02 (5/4 PL). E03 no contabiliza explorar, ni movimiento que termina en retroceso. Conservar familias y regla de carrera única. Los cinco conservados son D01/02/03, C03, A03.

## 16 misiones: revisión individual
| ID | Vigente resumido | Propuesta | Impacto |
|---|---|---|---|
| ME-A1* | Revela 3 y llega N2+ | Explora una loseta N3 teniendo al menos un Karmany no inicial vinculado. | Conserva exploración; más profundidad, requiere desarrollo visible. |
| ME-A2 | Revela 2 y Libro II | Explora N2 o superior teniendo Libro II o superior. | Coincidencia temática con OP-E02 permitida. |
| ME-L1* | Vincula 2 no iniciales distintos (9B, no simultáneos) | Conservar por aprobación explícita; alternativa SP-05: ten 2 Karmany no iniciales vinculados al final de tu turno. | La alternativa elimina historial de IDs pero exige simultaneidad, posible con I si sustituye inicial o II si lo conserva. No revocar LO-09-R sin aprobación. |
| ME-L2 | Vincula N2 y Libro II | Ten Libro II o superior y al menos un Karmany N2 vinculado. | Estado actual; exige conservar N2. |
| ME-D1* | Gana PvP y derrota Bestia en rondas distintas | Gana un PvP iniciado por ti contra un rival que tenga igual o más PL que tú al declarar. | Usa especialidad Dorian; cambia dos victorias por una desafiante, revisar Tregua. |
| ME-D2 | Gana PvP y final turno Libro II+ | Gana un PvP durante tu turno teniendo Libro II o superior. | Evento + estado; conserva desarrollo, no historial; no PvP defensivo fuera de turno para nueva condición. |
| ME-N1* | 2 Equipos y Libro II+ al cierre | Conservar. | Estado observable. |
| ME-N2 | Fabrica básico y avanzado | Termina tu turno con un Equipo básico y uno avanzado equipados y el hito de primer avanzado fabricado completado. | Usa hito existente; básico recibido también cumple estado, exige al menos una fabricación avanzada, no rastrea procedencia de cada carta. |
| ME-M1* | Gana 2 combates con Resonancia | Gana un combate usando una Resonancia y conserva al menos 3 Resonancias en mano tras resolverlo. | Incentiva motor de mano; no requiere registro de victorias. |
| ME-M2 | Gana combate +0 modificada y Libro II | Conservar el texto vigente hasta decidir 6C. | Alternativa futura: exigir Libro II+ al ganar combate con +0 modificada, sin historial; no se somete ahora, no ampliar a utilidades. SP-08 solo propone cambio M1. |
| ME-K1* | Derrota 2 Bestias (una media+) | Derrota una Bestia media o superior sin jugar Resonancias en ese combate. | Especialización PvE; permite Riesgo legal y Equipo, medir dificultad. |
| ME-K2 | Derrota media+ y entra N3 | Derrota una Bestia compleja o un Jefe en N3. | Evento único en terreno avanzado. |
| ME-S1* | Visita 5 distintas incl. N2 y N3 | En un mismo turno, muévete voluntariamente entre dos losetas reveladas distintas entrando primero a N2 y después a N3 (desde una revelada adyacente). | Movilidad observable, incluye pasos gratuitos, no explorar/retroceso. |
| ME-S2 | Explora 2 y llega Santuario | Termina tu turno en el Santuario con Libro II o superior. | Viaje y desarrollo, estado visible. |
| ME-O1* | Gana 2 combates con Riesgo | Gana un combate tras obtener 5 o 6 como resultado final de Riesgo. | Pico de Riesgo y victoria, no repetir como nuevo combate. |
| ME-O2 | Riesgo en 3 combates y Libro II | Gana un combate en el que lances Riesgo teniendo Libro II o superior. | Conserva riesgo y desarrollo, exige victoria. |
Grupos: SP-04 Alderion; SP-05 Lyra (L1 alternativa explícita, L2 estado); SP-06 Dorian; SP-07 Nara; SP-08 Maelis (M1 solo; M2 diferida); SP-09 Kael; SP-10 Saira; SP-11 Oryn. Cada grupo se puede modificar por carta; no aprobación por omisión. 4 PL+1 FA se conservan. Misiones de combate propuestas comprobar al terminar resolución durante el turno propio, no efectos precomparación. Para condiciones nuevas de estado sin evento, verificar en el turno propio; si dice terminar turno, solo al cierre. La condición de Saira no requiere memoria entre turnos, pero su pasiva E-07A aprobada sí exige recordar visitas personales: no afirmar que se ha eliminado todo historial. Mantener E-07A mientras no se autorice revisión de habilidad. Si se quiere cero registro permanente de visitas, propuesta separada SP-12: «La primera vez por ronda que entres voluntariamente en una loseta revelada, obtén 1 común o +1 Poder para tu próximo combate de esa ronda». Conserva segunda pasiva de nivel nuevo (casillas de nivel existentes/pendientes de material), activa, preparación, límites y no retroceso. Puede aumentar frecuencia de ingresos por revisitar, probar antes de validar; no cambiar si no se aprueba.

## Reglas generales restantes: RG-05–07
RG-05 iniciales: conservar SYS-06. Inicial sustituido vuelve al fondo del mazo inicial, fuera de búsquedas durante partida; no crear acción de recuperación. Es una propuesta de cierre de ambigüedad, no prohibir conservar inicial ni cambiar su no agotamiento. 
RG-06 bonos preparados: bono propio de un Karmany (p.ej. Zephyr) pertenece a esa criatura, no se transfiere; si cambia activo antes del combate que lo consume, pierde bono pendiente sin devolver uso/coste. Bonos independientes de jugador, Equipo, Entrenador y entrada conservan texto y caducidad; en un combate aplicar como máximo un bono de entrada pertinente, jugador elige si varios, no sumar ni prolongar. R-31 conserva sus reglas, no reabrir preparación ni restituir carta. Propuesta de cierre, no cambiar frecuencia ni valor.
RG-07 Supervivencia: sustituir únicamente prueba privada de imposibilidad por criterio observable: todas las salidas adyacentes están bloqueadas (no hay salida revelada libre ni oculta legal para explorar) y no tiene Karmany disponible o ya perdió un combate contra una Bestia bloqueante en ese turno. Conservar una vez/ronda y opciones SYS-43: recolección doble por Interactuar solo si legal; o acción extra sin Explorar ni entrar bloqueada. No exigir revelar mano, calcular máximo ni inventar recursos. Cambia elegibilidad (un jugador débil con activo debe intentar combate antes, un fuerte que pierde puede activar), evaluar riesgo de derrota deliberada y caso sin acción útil. Alternativa conservadora: mantener SYS-24 con declaración de buena fe en físico y cálculo privado de autoridad digital, sin exigir mostrar mano. Requiere aprobación; no sustituir por inferencia.

## Balance y siguientes pasos
Mapa aleatorio por nivel vigente para prototipo (MP-01), no simulado. Revisión del mapa exacto/maqueta y comparación controlada tras datos. 6C pendiente, no incorporar expansión; ME-M2 puede revisarse al decidirla. SYS-19/22 rediseño de combate/retroceso, SYS-28 Tregua condicionada, economía, tiempos/metas, cantidades de material y pruebas completas permanecen pendientes. No reabrir ventanas R-35/R-40 aprobadas. No modificar Godot ni fusionar dev. Probar 2–4 con semillas/asientos equivalentes, medir ronda de objetivo/misión, PL/acción, FA, requisitos simultáneos, misiones imposibles, frecuencia Saira, derrota y Supervivencia. Comparar condiciones históricas vs simplificadas; no declarar equilibrio.
