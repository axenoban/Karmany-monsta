# Decisiones 10C — ocupación, huida y vínculo fallido

**Enmienda posterior 10D:** [10D](decisions_10d.md) cierra las reservas de agotamiento en PvE/PvP/vínculo/Aeterna eliminándolo. VN-03/04/05 cierran vínculo sin visibles, AG-02 sustituye efectos de fatiga y AG-03 ajusta Supervivencia; HU-01/02 intactas.
Fecha: 2026-12-05. HEAD previo verificado: 5824d80f77ca58ed71377e29e8da38e5f5cc6288. Fuente: [revisión 10C](occupancy_escape_binding_10c_review.md). Seis respuestas; HU-01/02/03 aprobadas completas, OC-01/PV-02-S/VN-02 modificadas. Ninguna omitida.

## OC-01 — modificación
«No habrán karmanys visibles con la nueva regla de huida».
Se elimina la persistencia de cartas Karmany no vinculados en losetas entre resoluciones. Se conserva ocupación exclusiva: un jugador o una Bestia bloqueante por loseta fuera de encuentro autorizado; no entrar/pasar por jugador sin permiso de PvP, ni crear permiso universal. Duelo adyacente no desplaza por sí mismo al vencedor. Aeterna es encuentro exclusivo, no bloqueo permanente por su sola presencia. La revelación temporal necesaria para elegir/resolver vínculo no constituye oferta persistente. Quedan superados SYS-44/RG-02 y la caducidad de visibles. **Pendiente** definir Llamar/Vincular sin oferta persistente, las seis losetas que revelaban oferta, Lyra, R-30 y dependencia de R-47 propuesta en 6C. No inventar coste, acción gratuita, nuevo método o sustitución de habilidad para cerrar esa dependencia.

## HU-01/02 — aprobadas
Derrota PvE en entrada: regresar al origen inmediato reservado y legal; conservar revelación, Bestia bloqueante y penalizaciones. Derrota estacionaria o PvP: perdedor elige obligatoriamente una adyacente revelada libre de Bestia y otro jugador; ganador permanece. Huida sin acción adicional, combate nuevo, bonificación de entrada, Sintonía, beneficio de primer acceso de nivel, Mover/Explorar, Zephyr, Saira, R-23, EQ-20/24 o cadena de movilidad. Objetivos de estado consideran posición real. No teletransporte ni desplazamiento de terceros.
Reservar origen durante encuentro de entrada. Antes de iniciar un encuentro que pueda generar ocupación compartida, garantizar destino de evacuación para cualquier resultado posible; si no, no iniciarlo (sin coste, revelación ni compromiso). Si PvP adyacente o Aeterna estacionaria mantienen ocupación exclusiva y el perdedor no tiene salida, permanece exclusivamente por imposibilidad, no por elección. RG-07 considera ocupadas como salidas no libres sin convertir jugador en Bestia; conservar requisitos y opciones. R-21 evasión previa conserva origen legal. SYS-04/22/42 y PE-01/02 se interpretan por esta enmienda; no permanencia con Bestia/rival por habilidad.

## PV-02-S — aprobación con reserva
«Apruebo , el agotamiento es otro punto que necesita análisis».
Ganador 2 PL, ambos roban 1, empate defensor, huida obligatoria HU-01/02, sin pérdidas genéricas de recursos/cartas/Equipo/Karmany; conservar efectos explícitos y costes. Arena aplica huida común sin retroceso extra. PV-01 Tregua C provisional: una iniciativa por ronda, una acción, defensa sin consumir iniciativa, conserva acción restante. **No cerrar agotamiento PvP**: analizarlo junto con PvE/vínculo. Referencia previa de PvP no añadía agotamiento automático; no declarar nuevo régimen por inferencia ni introducirlo ahora.

## VN-02 — aprobación con reserva
«Apruebo , análisis agotamiento pendiente».
Tras fracaso de vínculo por combate legal y resuelto, el Karmany vuelve al fondo de su propio mazo de nivel; entrenador permanece, consume acción/cartas usadas y aplica consecuencias expresas. No premio, pérdida genérica, huida del entrenador, nuevo intento ni renovación de límite. No duplicar carta. Pago no es combate; acción ilegal/no iniciada no equivale a derrota. Mantener VN-01: Defensa, Instinto y afinidad, sin habilidad del objetivo; métodos existentes (18 admiten combate, Mistolin/Selenix pago exclusivo). **Agotamiento pendiente**: referencia anterior no agotaba al fallar vínculo; no añadirlo por inferencia. La devolución de candidatos no seleccionados o rehusados sin intento se resolverá con el procedimiento nuevo sin visibles. No conservar caducidad como alternativa ejecutable.

## HU-03 — siete cambios aprobados
- K-02 Aquaris: al perder contra Bestia/Jefe/Legendario o jugador, elige robar 1 Resonancia o reducir hasta 2 comunes de esa derrota; no vínculo, sin límite nuevo.
- K-18 Torkal: una vez/ronda al perder, descarta 1 Resonancia no comprometida para evitar pérdidas de comunes de derrota y su propio agotamiento, si corresponden. No FA ni otros descartes; no activar si ninguna consecuencia aplica.
- R-13 Defensa Instintiva +3 ordinaria: si pierde contra Bestia/Jefe/Legendario, roba 1 Resonancia; +3 sigue legal en PvP.
- R-17 Paso Cubierto +0 reacción: tras perder contra Bestia/Jefe/Legendario, roba 2 Resonancias y descarta 1. Sin paso adicional.
- R-19 Piel de Bruma +0 reacción: al perder contra Bestia/Jefe/Legendario, evita agotamiento del propio Karmany; no recuperar agotado previo.
- EQ-11 Capa de Bruma: primera derrota de ronda contra Bestia según alcance vigente, roba 1 Resonancia.
- B-18 Cervix: al perder contra ella, pierde 1 común adicional a elección además de 2 MR; elimina veto de protección de retorno. Mantener victoria y Defensa.
Conservar costes, tipos, valores, frecuencia y demás efectos. Torkal/R-19 y Rocerno dependen de futura decisión de agotamiento: sus cambios aprobados se registran ahora, sin anticipar sustitución. Ninguna carta permite evitar huida. R-21 sigue evasión previa legal.

## Estado
[10D](binding_exhaustion_10d_review.md) debe cerrar procedimiento sin visibles y análisis de agotamiento antes de validar partidas. Régimen previo PvE no inicial agotado hasta siguiente turno propio, inicial nunca; PvP/vínculo sin nuevo agotamiento por inferencia. No resolver análisis por omisión. MAT-01/PR-01 pendientes de cierre; 6C pendiente, VC-02B sin techo, Tregua C provisional, mapa aleatorio por nivel. Sin runtime ni merge.
