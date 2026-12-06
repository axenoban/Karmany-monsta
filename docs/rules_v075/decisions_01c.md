# Revisión v0.75 — Bloque 1C: casos límite y estabilidad

**Enmienda 10C:** [decisions_10c.md](decisions_10c.md) cierra huida HU-01/02/03 y fallo VN-02 (retorno al fondo, agotamiento pendiente); sustituye permanencia/caducidad previa. Tregua C intacta.

**Enmienda posterior 10B-R:** huida obligatoria y ocupación exclusiva ([decisions_10br.md](decisions_10br.md)). SYS-22/25 necesitan cierre 10C; Tregua C intacta. Ver [10C](occupancy_escape_binding_10c_review.md).

**Ratificación 10B:** [decisions_10b.md](decisions_10b.md) conserva SYS-28 C provisional, una acción por duelo iniciado y sin cerrar fase de acciones. A sigue condicionada a evidencia de nerf drástico; PV-02 pendiente.

**Enmienda 9C:** RG-07 en [decisions_09c.md](decisions_09c.md) sustituye elegibilidad SYS-24, conserva SYS-43. No cálculo de máximo de Poder ni revelar mano.

**Enmienda posterior de mercado:** [8B-R](decisions_08br.md) sustituye rotación SYS-08; SYS-27 conserva devolución al fondo del mazo correspondiente, SYS-26 se aplica por nivel.

Fecha: 2026-12-03. Fuentes: Libro de Reglas v0.74; Auditoria_Karmany_Forja_v074.xlsx; decisions_01a.md y decisions_01b.md.
Base de trabajo verificada: 19bb0e5196cda2359d52e27a65e52120aff2c577. Solo documentación; no modificar runtime ni canon v0.74.

## Selecciones del propietario

| ID | Componente | Selección literal | Reconciliación / estado |
|---|---|---|---|
| SYS-16 | Sintonía | D. Sistema híbrido pero con dos resonancias en lugar de uno | Primera llegada del primer jugador: elegir 1 FA o robar 3 Resonancias y conservar 2; los demás, en su primera llegada, roban 3 y conservan 2. Descartar la restante. Gratis, sin PL, una vez por jugador; máximo 1 FA total. Mantener separada la acción Sintonizar (robar 3, conservar 1 por una acción). Interpretación de “dos” como conservar 2 de las 3, no robar solo 2. |
| SYS-19 | Secuencia de combate | D. La opción A esta bien , pero más adelante analizaremos un metodo diferente de pvp y pve, que adicione más la interacción con otro jugador y no solo sumar poder y ya, como lo hace actualmente | A vigente para esta revisión: declarar objetivo, preparación/robos, seleccionar Resonancia, lanzar Instinto (solo PvE/vínculo), modificadores y Riesgo, resultado; reacciones con ventanas expresas. Rediseño posterior abierto, sin inventar ni implementar mecánicas ahora. |
| SYS-20 | Defensor PvP | A. Permitir al defensor elegir su Karmany disponible cuando es desafiado, antes de seleccionar Resonancias o revelar información de combate. | Bloquear elección durante resolución; preservar SYS-05/07 y agotamiento. |
| SYS-21 | Requisitos Bestias | D. No debería tener prohibido ningún enfrentamiento , si le tocó una bestia demasiado fuerte, le tocará perder la pelea si no tiene el poder suficiente | Retirar requisitos de nivel de Libro para enfrentar Bestias y Jefes ordinarios, específicamente B-17 y B-22. No cambiar Defensas, recompensas, penalizaciones ni condiciones de bonificadores. Interpretación acotada a Bestias/Jefes; no revocar requisitos específicos de Aeterna aprobados en SYS-15, ni combatir sin Karmany disponible. Confirmar Aeterna aparte si se desea extender la decisión. |
| SYS-22 | Retroceso | D. Opción A mientras tanto, luego se analizará otra opcion en lugar de retroceder | Regla provisional aprobada: retroceder a última loseta revelada legal desde la cual ingresó; si no es legal, elegir otra revelada adyacente no bloqueada. Caso sin destino legal pendiente. Rediseño de derrota posterior abierto. |
| SYS-23 | Movimiento gratuito | C. Permitir que el movimiento gratuito incluya el combate obligatorio sin consumir acciones adicionales. | Mantener límites de la fuente del movimiento, una Bestia por loseta, disponibilidad de activo, reglas de entrada y derrota. No crear combates adicionales sin desplazamiento. |
| SYS-24 | Supervivencia | B. Activarlo únicamente cuando todas las salidas estén bloqueadas y el jugador no tenga ningún Karmany disponible o no pueda alcanzar la Defensa mínima de ninguna Bestia con sus medios. | Mantener 1 vez/ronda y las dos opciones existentes. Para comprobar imposibilidad considerar mínimo de Instinto y máximo legal de Poder/Riesgo, no probabilidad baja. Falta cerrar coste de recolección doble y disponibilidad del Uso posterior. |
| SYS-25 | Vínculo fallido | A. Consumir la acción y las cartas utilizadas. Aplicar únicamente las penalizaciones explícitas del encuentro. El Karmany no vinculado permanece visible hasta su caducidad normal. | No aplicar automáticamente retroceso, agotamiento o pérdidas de Bestia; conservar caducidad. |
| SYS-26 | Mazos | A. Barajar el descarte cuando exista y resolver el efecto con las cartas disponibles. Si no queda ninguna, omitir únicamente la parte imposible del efecto. | No duplicar cartas ni reciclar vinculados/visibles/equipados. No inventar compensación. |
| SYS-27 | Mercado | A. Colocar el Equipo retirado al fondo del mazo. Mantener el descarte para Equipos usados o descartados por jugadores. | Aplica a renovación automática SYS-08; revisar por separado textos de renovación específicos. |
| SYS-28 | Tregua | D. Mi repuesta sería C, pero si nerfea drasticamente algún personaje , mi respuesta cambia a A | C preferida y seleccionada provisionalmente por evaluación estática: cada jugador solo inicia un PvP por ronda; no limita defenderse. A (registro dirigido por pareja) es alternativa condicionada por el propietario si se demuestra nerf drástico. No declarar balance validado sin pruebas. |
| SYS-29 | Mulligan | A. Permitir a cualquier jugador descartar su mano inicial completa y robar 4 nuevas cartas, una sola vez, sin justificar su decisión. | Mantener mano inicial 5 y una sola oportunidad de mulligan; aplicar SYS-26 ante agotamiento. |

## Evaluación específica de SYS-28

E-03 Dorian puede retar desde ronda 2 una vez por ronda por su habilidad a rival en su loseta o adyacente con igual/más PL, aun sin permiso de loseta. Su primer PvP por ronda recibe +3 Poder; al ganar PvP roba 2 y descarta 1, adicional a Resonancia Cruzada. ME-D1 y ME-D2 exigen ganar 1 PvP, no dos en una ronda. El límite C no reduce frecuencia de la activa ni elimina bonificación o posibilidad de misión. A dos jugadores, con Tregua dirigida ya existía máximo un ataque propio por ronda contra único rival. En 3–4, con dos acciones ordinarias se pasa de hasta dos ataques propios a rivales distintos (si ambos legales) a uno; puede reducir hasta 50% el máximo ordinario de ataques iniciados en rondas con dos objetivos, no la tasa de victorias esperada ni los duelos defendidos. Daga EQ-04, Orial K-17, Velkar K-19, otros efectos PvP y objetivos se deben probar; también disminuye oportunidades de defenderse ante un mismo atacante que antes podía cambiar de objetivo. No hay evidencia de nerf drástico confirmado; se conserva C provisionalmente y se volverá a A si pruebas comparables muestran perjuicio drástico a un personaje. No se atribuye a Dorian una excepción no aprobada. Registrar oportunidades legales, ataques, defensas, victorias, PL por acción, misiones y rendimiento relativo a 2/3/4 jugadores, con mapas/manos/asientos comparables y alternativas A/C.

## Interacciones pendientes y riesgos

- SYS-16 + SYS-14/15: dos FA bastan para III e intento (además de 5 MR, 6 EK y acciones); Misión y primera llegada pueden cubrirlos. El centro conserva atractivo para visitantes posteriores, incluso tras victoria si se aprueba expresamente ese caso. Resolver cobro antes de intento y después de derrota de Aeterna; no añadir un segundo FA. Mayor mano (hasta +2 cartas netas por llegada antes de límite) puede combinar con Libro II. 
- SYS-21 elimina barreras de B-17 (Defensa 20) y B-22 (22). B-24 conserva bono condicionado a Libro III. No presupone que Jefes aparezcan más a menudo: revisar sus fuentes de acceso. Mantener requisitos de Aeterna y restricciones de activo.
- SYS-23 permite combate adicional por desplazamiento gratuito: posible aumento notable de PL/acción y recompensas, en especial Saira/Kael, Botas Ligeras EQ-20, Cuerda EQ-24 y R de movimiento. Límite de dos bonificaciones de entrada no limita combates. Medir cadenas y eventos; aclarar si efectos de movimiento consecutivos pueden encadenarse, sin imponer un nuevo límite arbitrario.
- SYS-22: si no existe destino legal, pendiente decisión. No teletransportar ni obligar a combatir de nuevo por defecto.
- SYS-24: no confundir imposibilidad de victoria con riesgo; si la loseta propia bloqueada no permite recolectar, solo opción legal de acción extra según regla actual. Coste de recolección doble pendiente.
- SYS-26: 0/1/2 cartas en Llamar, visible anterior y caducidad; resolver sin duplicados. SYS-27: desempate de antigüedad inicial y cierre definitivo pendientes.
- SYS-06: inicial sustituido al mazo de iniciales, que no está disponible tras setup según canon; confirmar si se permite recuperación. 
- SYS-19: solicitud explícita de rediseñar PvP y PvE para añadir decisiones interactivas distintas de mera suma de Poder. Abrir bloque de diseño independiente antes de consolidar definitivamente combate; evaluar efectos sobre todas las cartas y reglas, no implementar ahora. SYS-22: estudiar alternativa a retroceso en ese bloque.
- Quedan 28 selecciones no condicionadas registradas (incluyendo dos reglas provisionales a revisar: SYS-19 y SYS-22) y SYS-28 condicional, total 29 IDs. No se ejecutaron partidas ni tests de motor. No cambiar código, tests ni ramas estables.

Siguiente bloque 1D: mapas, objetivos, puntuación, economía restante y material de mesa; cerrar casos concretos restantes.
