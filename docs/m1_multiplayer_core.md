# M1 — Núcleo multijugador

> Estado: **READY_FOR_VALIDATION**, pendiente de «prueba correcta».
> Rama: `feature/m1-multiplayer-core`, creada desde `origin/dev/karmany-core` = `b69e440` (M0 integrado).
> Motor: Godot `4.7.1.stable.official.a13da4feb`.
> Criterio de cierre (`roadmap_online.md`): 4 humanos simulados en local terminan sin filtrar información. **Cumplido** (`m1_authority_clients_test`).

## 1. Qué cambia para el juego

El juego deja de suponer «un humano contra tres IA». Ahora una partida puede tener de 1 a 4 humanos en cualquier asiento; cada humano elige en privado su Karmany inicial, ve solo lo que le corresponde y decide por turnos. Una pieza nueva, `KarmanyMatchAuthority`, concentra la entrada de decisiones, las registra y permite guardar y restaurar la partida exacta. Es la base del servidor de M2.

El juego local actual (menú → partida contra 3 IA) no cambia: con un solo humano la IA, las seeds y el HUD se comportan igual que antes.

## 2. Bloques

| Bloque | Cambio | Test |
|---|---|---|
| **M1.1 Asientos** | `KarmanyMultiAiMatchController` y `KarmanyMultiAiAlphaRuntime` aceptan asientos humanos adicionales. Las decisiones de la sesión ya dependían de «el jugador activo es humano», así que cada humano recibe sus `ChoiceRequest` y la IA solo juega sus asientos. | `m1_multi_human_seats_test`: 1, 2 y 4 humanos hasta FINISHED |
| **M1.2 Setup por asiento** | `KarmanyHumanSetupFlow` recorre los asientos humanos en orden. El reparto de iniciales es secuencial (la elección de uno cambia lo que recibe el siguiente), así que cada asiento ve su Entrenador y sus 3 candidatos solo en su turno; la vista previa se recalcula desde la misma seed que la sesión (sal 380011) con las elecciones previas forzadas. | `m1_seat_setup_test`: P1+P3, P2+P4 con IA eligiendo antes, 4 humanos |
| **M1.3 Privacidad** | (a) La IA puntuaba Explorar con el nivel de la loseta oculta cuando el layout no lo daba (`phase_25` fallaba). Ahora cada casilla sabe si su nivel es público; la IA usa `get_public_structural_level`. En MAP41 los niveles son públicos por anillo: el juego real no cambia. (b) `KarmanyPhase46AlphaHudBridge` acepta un asiento espectador y ofrece `get_seat_view()`: mano, misión y decisión pendiente propias; tablero público sin identidad de losetas ocultas; datos públicos de cada participante. | `phase_25_ai_system_test` pasa; `m1_seat_view_test`: 448 vistas sin fugas |
| **M1.4 Guardar/restaurar** | `KarmanyMatchAuthority`: registro = seed + asientos + comandos + huella del estado. Restaurar = rejugar en una partida nueva aislada y aceptar solo si la huella coincide. Escritura a archivo temporal + renombrado. | `m1_match_record_test`: 105 restauraciones exactas en cada comando, continuidad idéntica desde disco hasta FINISHED, 10 registros inválidos rechazados sin tocar la partida activa |
| **M1.5 Registro de comandos y cierre** | El registro de M1.4 es el log ordenado de comandos humanos. Prueba de cierre con clientes que solo ven su vista. | `m1_authority_clients_test`: 4 clientes hasta FINISHED, 22 comandos ilegales rechazados |

## 3. Decisión de persistencia (propietario, 2026-11-29)

Se eligió **repetición de comandos** en lugar de la foto completa que proponía F47.1 §6:

- Exacta por construcción: incluye mapa oculto, RNG, memoria IA, usos especiales F44, decisiones pendientes y trackers sin enumerarlos.
- Atómica: se construye una partida candidata aparte; si falla, la activa no se toca (cubre G08 de F47.1).
- Sirve para la red: el servidor guarda el registro y puede reconstruir tras reinicio o reconexión.
- Contrapartida: un registro solo vale para la misma versión de reglas (`RULES_VERSION`). La huella detecta cualquier divergencia y el registro se rechaza con mensaje claro, sin migración silenciosa (D47-03).

Determinismo verificado: el único azar fuera de los RNG con semilla es la generación de la seed en el shell, que se guarda en el registro. Las decisiones de Aeterna (recompensa, recursos y Resonancia tras derrota) se rejuegan por el mismo router, pero las partidas de prueba no llegaron a esa situación; su lógica sigue cubierta por los tests F45.5.

El servicio F26 sigue existiendo para la escena histórica F24 y su diagnóstico F47.1 no cambia: la partida completa ya no depende de él.

## 4. Verificación

- Suite completa: **95 escenas · 90 PASS · 5 fallos preexistentes documentados · 0 nuevos**. `phase_25` salió de la lista de fallos conocidos.
- Regresiones clave en verde: F38, F41, F42, F45, F46, M0 (shell con HUD y turnos IA a 400 fps).

## 5. Pendiente para bloques siguientes

| Tema | Bloque |
|---|---|
| Registro de eventos con visibilidad por destinatario (hoy la vista de asiento excluye el log en bruto) | M2 |
| Defensa humana ante PvP (hoy automática para cualquier defensor, como en F45.3) | F49.1 |
| Elección del asiento principal y modo local con varios humanos en una pantalla | No previsto: el multijugador será en red |
| Slots, autoguardado y copias de seguridad (D47-04/05) | M3/M4 |
| Volver a probar el viewport real de Axe pendiente desde F47.1 | Al validar |

## 6. Siguiente bloque

**M2 · Red:** servidor Godot headless que aloja `KarmanyMatchAuthority`; protocolo WebSocket (vista de asiento hacia el cliente, `option_id` hacia el servidor); reconexión a partir del registro; prueba con 4 clientes reales en una máquina.
