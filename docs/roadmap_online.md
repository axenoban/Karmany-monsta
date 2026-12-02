# Camino al juego en línea (M0–M6)

> Aprobado por el propietario el 2026-11-29. Complementa `roadmap_to_1_0.md`: adelanta la partida en línea con jugadores reales antes del arte final (F50).
> Decisiones: **Web + Windows** · **partidas en vivo con temporizador de turno** (la IA cubre a quien abandone) · **cuentas email verificado + Google** (Supabase Auth) · proyecto Supabase propio para el juego (pausando `evalia-qa`, a confirmar al llegar a M3).

## Arquitectura objetivo

```
Cliente Godot (Web + Windows) ── WebSocket + token ──► Servidor de partida (Godot headless)
        │                                                KarmanyFullMatchSession = autoridad
        │                                                vista privada por asiento
        └── Supabase: Auth, perfiles, lobby, salas, historial (Postgres + RLS)
```

Las reglas no se reescriben: el mismo GDScript corre en el servidor. El cliente envía la opción elegida de un `ChoiceRequest` (`option_id`) y el servidor la valida y aplica.

## Bloques

| Bloque | Contenido | Criterio de cierre | Estado |
|---|---|---|---|
| **M0 · Base remota** | CI, builds Web/Windows, humo web, Pages, HUD F46 en el shell | Cada push se prueba solo y deja builds | **Integrado en dev** (`b69e440`, «prueba correcta» 2026-11-29) |
| **M1 · Núcleo multijugador** | M1.1 asientos humanos/IA configurables · M1.2 preparación por asiento humano · M1.3 vista privada por asiento e IA sin información oculta · M1.4 F47-A (estado completo, validado y atómico) · M1.5 registro de comandos | 4 humanos simulados en local terminan sin filtrar información | **Integrado en dev** (`5100c20`, «prueba correcta» 2026-11-29) |
| **M2 · Red** | Servidor headless, protocolo comandos/eventos, reconexión, 4 clientes | Partida en red local completa con una desconexión a mitad | **Integrado en dev** («prueba correcta» 2026-11-29) |
| **M3 · Cuentas y lobby** | Supabase Auth, perfiles, salas por código y públicas, «listo», relleno con IA | Cuenta → sala → invitación → inicio | **Integrado en dev** («prueba correcta» 2026-11-29: partida real de 2 jugadores) |
| **M4 · Partida en línea completa** | Temporizador, abandono/reconexión, resultados e historial | 4 personas reales en equipos distintos terminan | **Integrado en dev** (`1bcc82b`, «prueba correcta» 2026-11-29) |
| **M5 · Seguridad y operación** | Límites, logs, copias, monitorización, privacidad, moderación de nombres | Revisión de seguridad aprobada | **Integrado en dev** (`868eae2`, «prueba correcta» 2026-11-29) |
| **UX-1 · Interacción directa con componentes** | Ver abajo | Toda acción disponible desde su componente | **Integrado en dev** (`a4b0076`, «prueba correcta» 2026-11-30) |
| **F48 · Cobertura canónica** | Cerrar o justificar los componentes `PARTIAL`/`DATA_ONLY` (hoy 14 FULLY · 155 PARTIAL · 36 DATA_ONLY) | Ningún componente sin disposición aceptada | F48.1 aprobada; F48.1–F48.4 integrados; F48.1–F48.7 integrados; F48.1–F48.10 integrados; Losetas tandas 1–2 integradas; Losetas y Entrenadores integrados; R-22/K-26 validados internamente (0 jugables sin completar): 110 FULLY · 84 PARTIAL · 11 DATA_ONLY |
| **M6 · Beta cerrada** | Pruebas con jugadores reales | Lista de correcciones priorizada | — |

Después: F49 (paridad y modos), F50 (arte), F51–F55 según `roadmap_to_1_0.md`.

## Observaciones del propietario tras UX-1 (2026-11-30) · pendiente UX-2

- Las acciones de la IA se ven instantáneas: falta un ritmo visible (pausa o animación por acción de la IA) para que los humanos sigan la partida.
- El modo sin conexión aún no tiene la interacción directa sobre el mapa de UX-1: falta llevarla al tablero local.
- El diseño visual del multijugador en línea es provisional y no convence: se rehará con la fase de arte y UX (F50/F51).

## UX-1 · Interacción directa con componentes (pedido del propietario, 2026-11-29)

Hoy el jugador elige su acción en una lista del panel de decisiones. Es válido para validar reglas, pero el objetivo es actuar **sobre los componentes**:

- **Losetas:** seleccionar una loseta muestra solo las acciones legales sobre ella (Mover, Explorar, Interactuar, Combatir con lo que haya, Llamar…), con su coste y lo que se sabe públicamente.
- **Mano de Resonancias, Equipo, mercado, Karmany y Libro:** cada componente ofrece sus acciones (jugar, descartar, craftear, mejorar, vincular…).
- **Decisiones forzadas** (descarte por límite, Instinto, consecuencias Aeterna) siguen pidiéndose de forma explícita, sin poder ignorarse.

Opción A autorizada. El router proyecta el tipo, el destino aplicable y las referencias públicas o privadas permitidas para el asiento. El cliente asocia cada componente con las opciones que recibió. La sección 6 de `docs/handoff.md` detalla el contrato y su validación. No cambia reglas, no cambia el protocolo de red de M2 (se sigue enviando `option_id`) y la lista actual se conserva como alternativa accesible. Se sitúa después de M5 para diseñarla una sola vez sobre el cliente en red; se puede adelantar si las pruebas con personas lo piden.

## Componentes aún no implementados del todo

Contemplado en **F48**: re-auditoría y cierre por bloques de 8–15 componentes, con tests por componente. Se mantiene antes de la beta (M6) para que los jugadores reales no se encuentren reglas a medias. Mientras tanto, el inspector y los textos muestran el texto canónico aunque su automatización sea parcial.
