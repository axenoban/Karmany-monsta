# M5 · Seguridad y operación

Rama: `feature/m5-security-ops` (desde `dev/karmany-core` con M4). Estado: **listo para validar**.

## Decisiones del propietario (2026-11-29)

| Tema | Decisión |
|---|---|
| Retención | El registro jugada a jugada se borra a los **90 días**; el historial (puesto, PL) se conserva. |
| Copias de seguridad | **Sin copias por ahora** (riesgo aceptado hasta la beta). |
| Nombres | **Filtro de palabras + reporte** de jugadores y cambio de nombre. |
| Servidor gratuito | **Se deja dormir**; solo una comprobación de salud cada 6 h. |

## Qué incluye

### M5.1 Límites
**Base de datos** (por usuario, `karmany_private.rate_limit`):

| Acción | Límite |
|---|---|
| Crear sala | 10 por hora |
| Unirse con código | 30 intentos cada 10 min (los códigos falsos cuentan) |
| Cambiar nombre | 5 por día |
| Reportar | 10 por día |

**Servidor de partida** (`match_server.gd`):
- Mensajes: ≤ 8 KB (ya en M2) y ≤ 80 por conexión cada 10 s; si se supera, cierre `4008`.
- 10 mensajes inválidos cierran la conexión (`4003`). Sin identificarse en 10 s, cierre `4001` (M2).
- ≤ 400 conexiones y ≤ 200 salas.
- Como mucho 20 salas cargándose a la vez desde la base.
- Una sala rechazada no se vuelve a consultar en 30 s.
- El resolutor de Supabase solo consulta ids con formato UUID.
- **Pausa:** si no hay nadie conectado en una sala en línea, la IA de relevo no juega sola.
- **Descarga:** una sala sin conectados se libera de memoria a los 5 min. Antes espera a que el último registro esté guardado en la base, y se recarga desde ahí si alguien vuelve.

### M5.2 Retención
`karmany_private.purge_expired()` borra los registros de partida con más de 90 días y los eventos de límite con más de 2 días. Se ejecuta de forma perezosa al crear salas, sin tareas programadas.

### M5.3 Nombres y reportes
- `karmany_private.banned_name_terms` es una lista básica en español e inglés que **el propietario puede ampliar** desde el panel de Supabase.
- El filtro normaliza mayúsculas, `_` y números parecidos a letras (0→o, 1→i, 3→e, 4→a, 5→s, 7→t).
- Un disparador impide guardar un nombre prohibido por cualquier vía.
- Al crear la cuenta, un nombre prohibido (pedido o de Google) se sustituye por `jugador_xxxxx`.
- **CAMBIAR NOMBRE**, en MIS PARTIDAS, usa `change_username`. La tabla de perfiles ya no admite escritura directa.
- **REPORTAR**, en la sala, usa `report_player`, y solo funciona con jugadores con quienes compartes sala.
- Los reportes quedan en `karmany_private.player_reports`, que el propietario revisa en el panel de Supabase (Table Editor → esquema `karmany_private`).

### M5.4 Privacidad
- **BORRAR MI CUENTA**, en MIS PARTIDAS, pide pulsar dos veces y llama a `delete_my_account`.
- No se permite con una partida en juego.
- Las salas que anfitrionabas y tienen otros jugadores pasan a otro miembro, para no borrar el historial ajeno.

Datos que se guardan:

| Dato | Dónde | Quién lo ve |
|---|---|---|
| Correo y contraseña (cifrada) | Supabase Auth | Nadie desde el juego |
| Nombre de jugador | `profiles` | Jugadores con sesión |
| Salas y asientos | `rooms`, `room_members` | Miembros de la sala (públicas: código y anfitrión) |
| Resultado (puesto, PL) | `match_results` | Miembros de la sala; historial propio |
| Registro jugada a jugada | `karmany_private.match_records` | Solo el servidor; 90 días |
| Reportes | `karmany_private.player_reports` | Solo el propietario |

El servidor de partida no escribe en sus registros códigos de asiento, correos ni tokens.

### M5.5 Operación
- **Registros del servidor**: líneas `KARMANY event=…` para:
  - `room_loaded`
  - `room_rejected`
  - `room_finished`
  - `room_unloaded`
  - `relief`
  - `peer_rejected` (`rate`, `bad_messages` o `server_full`)

  Se ven en Render → Logs.
- **Salud** (`.github/workflows/health.yml`): cada 6 h comprueba que Supabase Auth responde y que el servidor acepta WebSocket (espera a que despierte). Si falla, GitHub avisa por correo. También se puede lanzar a mano desde Actions. **GitHub solo ejecuta tareas programadas desde la rama principal (`main`)**: se activa al publicar en `main`. Sus dos comprobaciones se probaron a mano contra los servicios reales (Supabase Auth 200, servidor WebSocket 101).

### M5.6 Revisión de seguridad
Revisión de toda la superficie en línea:

| Punto | Estado |
|---|---|
| Escrituras desde clientes | Solo por funciones `SECURITY DEFINER` con `search_path` vacío; RLS en todas las tablas |
| Funciones del servidor | Solo con secreto propio (`*_with_secret`); en Supabase se guarda su SHA-256 |
| Clave de servicio | Nunca en el cliente ni en el repositorio |
| Códigos de asiento | 6 caracteres sobre 32 símbolos, solo los recibe el dueño del asiento; la sala se identifica por UUID; los intentos por conexión están limitados |
| Información oculta | Vistas por asiento (M1.3) sin cambios |
| Google | OAuth + PKCE; solo redirecciones permitidas en Supabase |
| Registro de partida | Sin códigos ni datos de cuenta |

Avisos del panel de Supabase que quedan, revisados y aceptados:
- Funciones `*_with_secret` ejecutables por `anon`: intencionado, porque las protege el secreto.
- RPC de jugador ejecutables por `authenticated`: intencionado.
- Tablas privadas con RLS sin políticas: intencionado; nadie las lee por la API.
- *Leaked password protection*: requiere plan de pago de Supabase.

## Cambios en tests aprobados (comportamiento cambiado a propósito)
- `m3_lobby_test.sql` «código inexistente»: antes esperaba un error de la base. Ahora la base devuelve fila vacía, para que el intento cuente en el límite, y el cliente muestra «No existe una sala con ese código». Nadie entra con un código falso.
- `m3_lobby_test.sql` «se edita el propio perfil»: antes por `UPDATE` directo; ahora por `change_username`, que aplica el filtro. El perfil ajeno sigue sin poder editarse.

## Pruebas
- Suite local: se ejecuta como el CI. `run_tests.sh` va en paralelo y sin las variables `KARMANY_LOCAL_*`; los tests en línea van aparte y en secuencia contra una pila recién creada (comparten puerto y base).
- `m5_server_limits_test` (nuevo):
  - inundación de mensajes y basura cortadas;
  - sala rechazada en caché;
  - sin conectados no juega la IA;
  - descarga y recarga de sala;
  - el relevo sigue actuando con el jugador conectado.
- `m3_lobby_test.sql`, sección M5: límites, filtro, reportes, borrado (con traspaso de anfitrión y bloqueo con partida en juego) y purga a 90 días.
- `m3_online_e2e_test` (PostgREST + RLS reales): código falso, nombre prohibido, cambio de nombre, reporte permitido y prohibido, y borrado de cuenta.
- Suite completa en CI.

## Limitaciones
- Sin copias de seguridad, por decisión del propietario: una pérdida de la base de Supabase perdería cuentas e historial.
- La lista de palabras es básica y busca subcadenas: puede haber falsos positivos raros; se amplía o corrige desde el panel.
- Los límites del servidor son por conexión. Detrás del proxy de Render no se distingue la IP real del jugador.
