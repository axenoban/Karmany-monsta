# Revisión v0.75 — Bloque 1B: combate, economía y progresión

Fecha: 2026-12-03. Fuente: Libro de Reglas v0.74 y Auditoria_Karmany_Forja_v074.xlsx.
Antecedente: decisions_01a.md (commit a44486b4d61401c04dd2083446e15d42a015f58d).
Estado: 9 decisiones definitivas aprobadas y 1 decisión abierta (SYS-16). Acumulado: 17 aprobadas. Registro documental; no es reglamento consolidado ni autorización de cambios en runtime.

## Decisiones aprobadas (texto de la selección)

| ID | Componente | Situación v0.74 | Selección aprobada | Impacto / reconciliación |
|---|---|---|---|---|
| SYS-09 | Dado de Instinto | Se lanza antes de elegir Resonancia; valores -2,-1,0,0,+1,+2. | C. Conservar sus valores, pero lanzarlo después de seleccionar Resonancia para aumentar la incertidumbre. | Cambia secuencia de PvE y vínculo por combate; actualizar §§5–8, FAQ, cartilla, guías y efectos dependientes de conocer Defensa efectiva. PvP sigue sin Instinto. |
| SYS-10 | Dado de Riesgo | Una modificación o repetición por combate. | B. Limitar a una repetición o conversión por jugador y combate. Permitir adicionalmente efectos que protejan frente a pérdidas posteriores. | Repetir y convertir comparten un límite, no uno de cada tipo; no alterar caras, premios ni permiso de uso. Revisar Oryn, Anillo del Eco, Coraza Rúnica, R-39 y protecciones de descarte; evitar convertir un efecto de protección en repetición adicional. |
| SYS-11 | Libro de Legado II | Una vez por ronda en combate roba dos y elige una para usar o descartar. | B. Robar dos, conservar una en la mano y descartar la otra. Puedes utilizar la conservada en ese combate o posteriormente. | Conserva frecuencia y capacidad; genera ventaja de mano aun si no se usa carta en combate; mantener límite de Resonancias y de mano. Se hereda en III. |
| SYS-12 | Libro de Legado III | +2 contra complejas o legendarias; Jefes no explícitos. | A. Aplicar +2 Poder contra Bestias complejas, Jefes y Legendarios, incluida Aeterna. | Clarifica categorías; no aplica por defecto a PvP ni a vínculos ordinarios. |
| SYS-13 | Recolección de recursos | Efectos que reaccionan a recolectar no distinguen todos los ingresos. | A. Considerar recolección únicamente los efectos explícitos de recolectar. Obtener recursos por entrada, combate o recompensa no activa esos efectos. | Reconciliar K-27 Gemmir, EQ-19 Pico Rúnico y otras habilidades de recolección; respetar texto explícito de cada operación. |
| SYS-14 | Fragmento Ancestral (FA) | Libro III cuesta 3 MR + 3 EK + 2 FA. | B. Reducir el coste de Libro III de 2 FA a 1 FA, manteniendo los demás requisitos. | Nuevo coste aprobado: 3 MR + 3 EK + 1 FA. Libro II conserva 2 MR + 3 EK. Intento de Aeterna conserva 1 FA. Total de progresión I→III y primer intento: 5 MR + 6 EK + 2 FA (sin vínculos ni equipos). |
| SYS-15 | Disponibilidad de Aeterna | Ventanas 6–7 en 22 y 8–9 en 41. | B. Eliminar el requisito de ronda. Permitir desafiarla en cuanto se cumplan todos los demás requisitos. | Libro III, FA para intento, Santuario y Karmany activo disponible siguen siendo requisitos; mantener Defensa 26, derrota única y recompensa; revisar mapas, Carrera, K-24 y L-01. |
| SYS-17 | Aeterna — K-24 | Carta de Poder 18 y encuentro de Defensa 26; obtención no definida. | C. Mantener a Aeterna exclusivamente como encuentro final. Su carta no puede incorporarse al Libro durante esta modalidad de juego. | K-24 queda como componente de encuentro; su Poder 18 y habilidad de Karmany vinculado no son utilizables en esta modalidad. Mantener 8 PL + elección existente de Equipo ancestral o Resonancias. No implica victoria automática ni eliminación de la carta física. |
| SYS-18 | Corona de Resonancia EQ-36 | +3 PL al final si Libro III. | C. Otorgar inmediatamente los 3 PL cuando el jugador reúna Corona de Resonancia y Libro III, una sola vez por partida. | Puntúa tanto al obtener/equipar Corona con III como al alcanzar III con Corona equipada. Sin doble puntuación por descartar y readquirir; puede activar cierre de Carrera según revisión al final de ronda. |

## SYS-16 — pendiente; solicitud del propietario

D. Me gusta la opción A pero quiero que se analice la opción del premio solo para el primer jugador que llegue.

No se aprueba aún la ampliación a todos ni la exclusividad. Comparativa (sin simulación):
- Universal: cada primera llegada individual permite 1 FA o robar 3 y conservar 1. Hasta 2/3/4 FA gratuitos en mesas de 2/3/4, si todos eligen FA. Incentiva visitar el centro incluso tras el primer visitante; puede acelerar el acceso de todos.
- Exclusiva: solo el primer jugador que llega recibe esa elección. Hasta 1 FA en toda la partida. Crea una carrera adicional y favorece movilidad/Saira y asiento temprano; puede agravar ventaja acumulada si ese mismo jugador derrota a Aeterna por 8 PL.
- Híbrida (recomendación a validar): el primer visitante elige FA o filtro de Resonancias; los posteriores reciben solamente robar 3 y conservar 1 en su primera llegada. Hasta 1 FA total, pero todos conservan incentivo para visitar el Santuario.
- En todas las alternativas considerar eliminar la condición de no poder enfrentar Aeterna; mantener distinta la acción especial Sintonizar (1 acción, una vez por partida por jugador, sin PL ni FA). Resolver cuándo se cobra la recompensa, si permite satisfacer requisito de intento en la misma llegada, y qué ocurre después de derrotar Aeterna. No cambiar sin selección definitiva.

## Interacciones y riesgos pendientes

- SYS-09 + SYS-11: propuesta de secuencia a validar: declarar objetivo legal, resolver preparación y robos previos (incluido Libro II), comprometer Resonancias, lanzar Instinto, aplicar modificadores y Riesgo cuando proceda. No admitir volver a elegir carta tras conocer Instinto salvo excepción aprobada. Revisar específicamente K-04 Lumirra, E-05 Maelis, EQ-05 Núcleo Lumínico, Bestias con veto de cartas, Velo y cartas reactivas R-39/R-40. Diferenciar selección ordinaria y reacciones de ventana explícita. No se ha aprobado todavía el orden fino entre todas las habilidades.
- SYS-10: protección posterior no es conversión de la cara; documentar si efectos que cancelan el descarte de la cara 2 se clasifican como protección o modificación; revisar Oryn y Coraza en su bloque. Reconciliar con límite de Resonancias y ventanas.
- SYS-14/15/16/18: disminuye el coste total de FA para alcanzar III y realizar el primer intento de 3 a 2 (33,3%); completar una Misión (1 FA) y obtener otro FA puede cubrirlos, si no se gastan en otros componentes y si se reúnen los recursos comunes, acciones y posición. III aporta 3 PL, Aeterna 8 PL y Corona 3 PL: 14 PL potenciales combinados, con el coste adicional de Corona y posible Hito Ancestral si se crea. La Misión aporta otros 4 PL. No es una victoria garantizada ni una predicción de ronda. Riesgo de concentración de puntos y aceleración; medir antes de rebajar Defensa o premios.
- SYS-17: Aeterna sigue siendo encuentro único; no se modifica su Defensa 26, Instinto ni penalización. La carta puede seguir teniendo datos de criatura para otros modos, no utilizables aquí. No inventar otra modalidad.
- SYS-18: revisar relación con objetivos públicos, fin de turno y adquisición de Equipo por recompensa (no equivale a creación). Probar Corona obtenida como premio de Aeterna, con Libro III ya alcanzado.
- SYS-01 + SYS-16: rotar primer jugador no elimina ventaja de una carrera única de llegada; medir distancias iniciales y desplazamientos gratuitos.
- Permanecen pendientes los casos límite de 1A; se retoman en 1C. No se modificó canon v0.74, código, tests ni ramas estables.

## Validación futura (no ejecutada)

- Combates con carta comprometida antes de Instinto y Defensa efectiva 24–28 de Aeterna; comparar cartas consumidas, probabilidad de victoria y utilidad de cartas de respuesta con v0.74.
- Libro II usado con mano llena, sin carta útil, con Velo, en PvP y con mazo agotado; conservar una y descartar una cuando existan ambas.
- Riesgo: repetición o conversión única y protección posterior, sin acumular dos modificaciones.
- Libro III con coste nuevo, Jefe, Aeterna y encuentro no elegible para +2; recolección explícita frente a ingresos por entrada y recompensa.
- Registrar ronda del primer Libro III, llegada al centro, primer intento, victoria, FA gastados, PL por fuente y entrenador en mapas 22/41 y Carrera. Comparar las alternativas de SYS-16 con mapas y asientos equivalentes.
- Corona: primero Corona y luego III; orden inverso; premio de Aeterna; reobtención; cierre de Carrera al final de ronda.

Siguiente: Bloque 1C, casos límite y procedimientos de mesa; resolver SYS-16. Después restantes asuntos de mapa/material y revisión por componentes.
