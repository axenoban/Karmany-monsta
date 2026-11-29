# M3 — Cuentas y lobby (y camino a la web)

> Estado: **DESPLEGADO, pendiente de «prueba correcta»** (2026-11-29). Rama `feature/m3-accounts-lobby`, creada desde `origin/dev/karmany-core` = `d9a9981` (M2 integrado, «prueba correcta» 2026-11-29).
> Objetivo del propietario: partidas multijugador **también desde la web**.

## 1. Arquitectura

```
Cliente Godot (Web/Windows)
  ├─ HTTPS → Supabase: Auth (email; Google después), perfiles, salas, asientos
  └─ WSS  → Servidor de partida (Godot headless): autoridad de la partida (M1/M2)

Supabase ──(clave de servicio, solo en el servidor)──► Servidor de partida
```

- **Cuentas:** Supabase Auth con email y contraseña verificados. Google se añade cuando el propietario cree sus credenciales (no bloquea).
- **Salas:** se crean y gestionan solo mediante funciones SQL (`create_room`, `join_room`, `set_ready`, `leave_room`, `start_room`), con seguridad por filas (RLS): nadie lee ni escribe tablas directamente.
- **Entrada a la partida:** al iniciar una sala, la base de datos genera la seed y un código secreto por asiento (esquema privado). Cada jugador obtiene **solo el suyo** (`get_my_seat_ticket`) y se conecta al servidor con el protocolo de M2 (asiento + código). El servidor carga la sala con la clave de servicio (`server_get_room`) y guarda el resultado al terminar (`server_finish_room`). Así el servidor no necesita validar tokens de Supabase y reutiliza la autenticación de M2.
- **Web:** el navegador solo puede usar `wss://` desde una página `https`. El servidor se publica detrás del TLS del alojamiento (M4) y la web se conecta igual que Windows.

## 2. Qué incluye

| Parte | Contenido | Prueba |
|---|---|---|
| **M3.1 Esquema y seguridad** | Migración SQL: `profiles`, `rooms`, `room_members`, `match_results`, esquema privado de códigos, funciones de sala y de servidor, RLS y permisos | Tests SQL en PostgreSQL 16 local y en CI: flujos válidos, abusos (leer códigos ajenos, unirse a sala llena, iniciar sin ser anfitrión, escribir tablas directamente) |
| **M3.2 Servidor multi-sala** | Un servidor aloja varias partidas a la vez, identificadas por sala; resuelve la sala con Supabase al llegar el primer jugador; LAN sigue funcionando | Test con resolutor simulado: dos salas en paralelo sin mezclar estado |
| **M3.3 Cliente de cuentas** | `KarmanySupabaseClient` (HTTP): registro, inicio de sesión, renovación, sesión guardada, llamadas a funciones | Test contra un backend simulado; prueba real al tener el proyecto |
| **M3.4 Lobby** | Pantallas: iniciar sesión / registrarse, salas públicas, crear sala, unirse con código, sala (asientos, listo, iniciar) y paso automático a la partida | Test de interfaz con backend simulado y capturas |
| **M3.5 Despliegue preparado** | Preset de exportación de servidor Linux, `Dockerfile` del servidor, configuración del cliente (URL de Supabase y clave pública) | Build de servidor en CI |

## 3. Qué necesita al propietario

| Decisión / acción | Cuándo bloquea |
|---|---|
| Proyecto Supabase para el juego (pausar `evalia-qa` o plan Pro) | Para aplicar la migración y probar cuentas reales |
| Alojamiento del servidor de partida con `wss://` (cuenta y, según proveedor, tarjeta) | Para jugar desde la web (M4) |
| Credenciales OAuth de Google | Solo para el botón «Entrar con Google» |

Todo lo demás avanza sin esperar.

## 4. Implementación y evidencia

| Parte | Archivos | Prueba | Resultado |
|---|---|---|---|
| M3.1 | `supabase/migrations/20261129000000_m3_accounts_lobby.sql` | `supabase/tests/m3_lobby_test.sql` (`tools/ci/run_sql_tests.sh`, job CI `sql`) | Flujos válidos y abusos: leer códigos ajenos, unirse a sala llena o en juego, iniciar como invitado, escritura directa, funciones de servidor desde cliente, acceso anónimo. Una mutación (quitar el filtro por usuario del ticket) hace fallar el test |
| M3.2 | `scripts/net/match_server.gd`, `scripts/online/supabase_room_resolver.gd`, `server/match_server_main.gd` (`--service`) | `m3_multi_room_test` | Dos salas en paralelo aisladas; sala inexistente y código de otra sala rechazados; resultado informado; reinicio reconstruido desde disco sin volver a consultar Supabase |
| M3.3 | `scripts/online/supabase_client.gd`, `online_backend.gd`, `online_config.gd` | `m3_online_e2e_test` contra PostgREST 12.2.3 + PostgreSQL 16 + migración real (`tools/dev/local_supabase.sh`, job CI `online`) | Crear → listar → unirse → sala llena → listo → inicio (solo anfitrión) → tickets privados → servidor con rol de servicio → partida completa por WebSocket → resultado guardado; abusos REST rechazados |
| M3.4 | `scripts/online/online_lobby.gd`, `scripts/app/main.gd` (JUGAR EN LÍNEA) | `m3_online_lobby_ui_test` (job CI `online`) | Alice crea la sala desde el menú; Bob se une con el código y se marca listo; Alice inicia; ambos pasan solos a la partida y la terminan desde la interfaz (35 decisiones) |
| M3.5 | preset `Linux Server`, `deploy/Dockerfile`, CI | Build y arranque del binario de servidor en CI (artefacto `karmany-server-linux`) | El binario arranca en modo LAN y en modo servicio (`--service`) |

Única parte no probada aún: **Supabase Auth real** (registro, confirmación de correo, inicio de sesión y renovación). La pila local sustituye Auth por JWT firmados en el test; el cliente implementa los endpoints estándar `/auth/v1/signup`, `/auth/v1/token` y `/auth/v1/logout`. Se prueba en cuanto exista el proyecto.

## 5. Despliegue (cuando existan proyecto y alojamiento)

1. **Supabase:** aplicar la migración (SQL Editor o CLI). En *Authentication* activar email con confirmación. Rellenar `karmany_private.app_config.game_server_url` con la URL `wss://` del servidor.
2. **Cliente:** poner `SUPABASE_URL` y la clave pública (*anon/publishable*) en `scripts/online/online_config.gd`. Ambas son públicas por diseño; la seguridad está en RLS.
3. **Servidor:** construir la imagen con `deploy/Dockerfile` y configurar en el proveedor `SUPABASE_URL` y `SUPABASE_SERVICE_ROLE_KEY` como secretos. El proveedor publica el puerto 8910 tras HTTPS, lo que da `wss://`.
4. **Web:** con lo anterior, el botón JUGAR EN LÍNEA se activa en la web y en Windows.

## 6. Despliegue realizado (2026-11-29)

| Pieza | Estado |
|---|---|
| Supabase | Proyecto `karmany` (`zygilmwrifybfksngrpq`, sa-east-1) con las migraciones `m3_accounts_lobby` y `m3_server_secret`. `evalia-qa` pausado por decisión del propietario (reactivable). Revisor de seguridad: solo avisos esperados (funciones de sala `SECURITY DEFINER` intencionadas y tablas privadas sin políticas) |
| Servidor | Render, plan gratuito, región Virginia: `karmany-server` → `wss://karmany-server.onrender.com`, construido con `deploy/Dockerfile.render` desde la release `server-latest`. Variables: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `KARMANY_SERVER_SECRET` (secreto; en Supabase solo su SHA-256). Despliegue automático desactivado: se redespliega a petición |
| Cliente | `online_config.gd` apunta al proyecto; JUGAR EN LÍNEA activo en Web y Windows |

Notas de operación:

- El plan gratuito de Render duerme el servidor tras 15 minutos sin uso; la primera conexión lo despierta (~1 minuto) y el cliente reintenta solo.
- Las comprobaciones de puerto de Render llegan como HTTP sin WebSocket y aparecen como errores de handshake en el log; no afectan a las partidas.
- El correo de confirmación de Supabase, sin SMTP propio, solo se envía a direcciones del equipo de la organización. Para que se registren otros jugadores hace falta un SMTP propio o desactivar temporalmente «Confirm email» (decisión del propietario).
