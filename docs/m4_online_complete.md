# M4 · Partida en línea completa

Rama: `feature/m4-online-complete` (desde `dev/karmany-core`). Estado: **listo para validar**.

## Qué incluye

| Parte | Qué hace | Dónde |
|---|---|---|
| **M4.1 Temporizador de turno** | 90 s por decisión (`TURN_SECONDS`). Al vencer, la **IA de relevo** decide por ese asiento. Cuenta atrás visible en la pantalla de partida. | `match_server.gd` (`_check_timers`), `match_authority.gd` (`submit_relief`), `online_match_screen.gd` |
| **M4.1 Abandono** | Un jugador desconectado recibe 20 s de gracia (`AWAY_SECONDS`); después juega la IA hasta que vuelva. Al volver recupera el control. Los demás lo ven como «desconectado (juega la IA)». | ídem |
| **M4.2 Reconexión sin disco** | Tras cada jugada el servidor guarda el registro (seed + asientos + comandos) en Supabase (`server_save_record_with_secret`). Si el servidor se reinicia (Render gratis no conserva disco), la sala se reconstruye rejugando ese registro y se verifica que seed y asientos coinciden. | `supabase_room_resolver.gd`, migración `20261129020000_m4_records_history.sql` |
| **M4.2 Corrección** | El cliente reiniciaba mal la numeración de vistas tras un reinicio del servidor y se quedaba detenido; ahora la reinicia en cada bienvenida. | `net_client.gd` |
| **M4.2 Historial y perfil** | Botón **MIS PARTIDAS** en el lobby: partidas, victorias, media de PL y lista (fecha, sala, puesto, PL). Cada jugador ve solo sus partidas (`my_match_history`). | `online_backend.gd`, `online_lobby.gd` |
| **M4.2 Servidor dormido** | Primera conexión: «Conectando con el servidor (puede tardar ~1 min si estaba dormido)…». | `online_match_screen.gd` |
| **M4.3 Google** | Botón **ENTRAR CON GOOGLE** (OAuth + PKCE). Web: redirige y vuelve a la página. Escritorio: abre el navegador y recibe el retorno en `http://127.0.0.1:48765/callback`. El nombre de perfil se toma de la cuenta de Google. | `supabase_client.gd`, `online_backend.gd` |

Las reglas no cambian: la IA de relevo es el mismo `KarmanyAiBrain` (sin información oculta) y sus decisiones quedan en el registro como comandos `auto`, por lo que la partida se rejuega idéntica.

## Pruebas

- `m4_turn_timer_test`: plazo vencido, desconexión, vuelta del jugador, el puntual nunca es relevado, restauración exacta con relevos.
- `m3_online_e2e_test` (PostgREST + RLS reales): ahora **reinicia el servidor sin disco a mitad de partida**; la partida vuelve con la misma huella desde la base, termina y aparece en el historial de cada jugador y no en el de un tercero.
- `m3_online_lobby_ui_test`: además, MIS PARTIDAS muestra la partida terminada.
- `m4_google_oauth_test`: reto PKCE contra SHA-256 calculado aparte, URL de autorización, verificador de un solo uso y retorno local real por TCP. El canje final del código lo hace Supabase con la cuenta real (no hay GoTrue local).
- SQL (`m3_lobby_test.sql`, sección M4): guardado solo con secreto y sala en juego, último registro devuelto, rechazo con sala terminada, historial privado, nombres de Google.
- Suite completa: 103 escenas · 98 PASS · 5 fallos preexistentes documentados · 0 nuevos.

## Configuración que hace el propietario (no se puede hacer desde el código)

1. **URL del sitio** (Supabase → Authentication → URL Configuration):
   - Site URL: `https://axenoban.github.io/Karmany-monsta/`
   - Redirect URLs: `https://axenoban.github.io/Karmany-monsta/**` y `http://127.0.0.1:48765/callback`
2. **Google** (Google Cloud Console → APIs y servicios → Credenciales → ID de cliente OAuth, tipo «Aplicación web»):
   - Origen autorizado: `https://axenoban.github.io`
   - URI de redirección: `https://zygilmwrifybfksngrpq.supabase.co/auth/v1/callback`
   - Copiar ID y secreto en Supabase → Authentication → Providers → Google → activar.
3. **Correo propio con Resend** (opcional; el correo de Supabase tiene un límite bajo por hora):
   - Crear cuenta en resend.com y verificar un dominio propio (sin dominio solo se puede enviar a tu propio correo).
   - Supabase → Authentication → Emails → SMTP Settings: host `smtp.resend.com`, puerto `465`, usuario `resend`, contraseña = API key de Resend, remitente `no-reply@tu-dominio`.
4. **Servidor siempre encendido** (opcional): Render Starter (~7 USD/mes) evita la espera de ~1 min al despertar. Sin él todo funciona; la partida sobrevive a los reinicios gracias al registro en la base.

## Limitaciones conocidas

- Google en escritorio usa un puerto fijo (48765); si está ocupado se muestra el error.
- El relevo por IA elige con el cerebro OPTIMIZER solo en decisiones de acción; en el resto toma la primera opción válida.
- Las partidas terminadas conservan su registro en la base (útil para futuras repeticiones); M5 definirá la política de retención.
