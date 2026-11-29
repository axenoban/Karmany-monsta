# M3 — Cuentas y lobby (y camino a la web)

> Estado: **EN CURSO**. Rama `feature/m3-accounts-lobby`, creada desde `origin/dev/karmany-core` = `d9a9981` (M2 integrado, «prueba correcta» 2026-11-29).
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
