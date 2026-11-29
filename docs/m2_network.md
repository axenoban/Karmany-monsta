# M2 — Red

> Estado: **EN CURSO**. Rama `feature/m2-network`, creada desde `origin/dev/karmany-core` = `5100c20` (M1 integrado, «prueba correcta» 2026-11-29).
> Criterio de cierre (`roadmap_online.md`): partida en red local completa con 4 clientes, incluida una desconexión y reconexión a mitad de partida.

## 1. Objetivo

Jugar una partida de Karmany Monsta entre varias personas conectadas por red. Un **servidor** con la autoridad de la partida (`KarmanyMatchAuthority`, M1) y **clientes** que solo reciben su vista de asiento y envían decisiones. Al terminar M2 se podrá jugar en **red local (LAN)** desde la build de Windows: una persona crea la partida y las demás se unen con la IP y un código de asiento.

## 2. Qué incluye

| Parte | Contenido | Criterio |
|---|---|---|
| **M2.1 Protocolo** | Mensajes JSON sobre WebSocket con versión de protocolo. Cliente → servidor: `hello` (asiento + código), `command` (setup o decisión, con número de secuencia), `ping`. Servidor → cliente: `welcome`, `view` (vista de asiento + versión de estado), `result` (aceptado/rechazado por secuencia), `events`, `error`. Validación estricta de tipos y tamaños; mensajes desconocidos o mal formados se rechazan sin afectar la partida. | Test de validación del protocolo |
| **M2.2 Servidor** | Nodo `KarmanyMatchServer` (escucha WebSocket, una partida por servidor). Códigos secretos por asiento generados con `Crypto`. Cada comando pasa por la autoridad; tras cada cambio, cada cliente recibe solo su vista. Escena headless `res://server/match_server.tscn` para correrlo sin pantalla (`--port`, `--seed`, `--humans`). | 4 clientes juegan hasta FINISHED |
| **M2.3 Eventos públicos** | Cada acción resuelta (humana o IA) genera un evento público con su etiqueta de acción. No se envía el registro en bruto (puede contener datos privados). | Ningún cliente recibe datos privados de otro |
| **M2.4 Reconexión y recuperación** | Un cliente que se desconecta vuelve con su código y recibe su vista actual; la partida espera. El servidor guarda el registro de la partida en disco tras cada comando (archivo temporal + renombrado) y, si se reinicia, la reconstruye rejugándola (M1.4). | Desconexión a mitad de partida y reinicio del servidor sin pérdida |
| **M2.5 Cliente** | Nodo `KarmanyNetClient` (conexión, reintento, envío de comandos) y pantalla de partida en red: tablero hexagonal 2D con la información pública, panel propio (recursos, mano, misión), participantes, eventos y panel de decisiones con las opciones de la vista. Es funcional, no la UI final (UX-1 y F50 la sustituyen). | Partida completa jugable con la interfaz |
| **M2.6 Menú LAN** | En el menú principal: **Crear partida en red** (elegir 2–4 humanos; la app aloja el servidor y muestra IP y códigos) y **Unirse a partida** (IP + código). | Prueba manual de Axe con 2 instancias o 2 PCs |
| **M2.7 Pruebas y CI** | Tests automáticos con servidor y clientes reales en `localhost`, dentro de la suite de CI. Capturas de la interfaz en red. | Suite en verde en GitHub |

## 3. Qué no incluye (y dónde va)

| Tema | Bloque |
|---|---|
| Cuentas, inicio de sesión, lobby y salas | M3 (Supabase) |
| Servidor en Internet, conexión cifrada (`wss://`), jugar desde la web | M4 (alojamiento). Nota: la web en Pages usa `https`, y el navegador bloquea conexiones `ws://` sin cifrar; por eso la web se conecta en M4 |
| Temporizador de turno y la IA cubriendo a quien abandone | M4 |
| Límites de abuso, monitorización, copias | M5 |
| Interacción directa con losetas y componentes | UX-1 |

## 4. Seguridad en M2

- El servidor es la única autoridad: el cliente solo envía un `option_id` de su propia vista y el servidor lo valida (M1.5).
- Cada asiento tiene un código secreto aleatorio; sin él no se puede jugar en ese asiento.
- Tamaño máximo de mensaje y validación de esquema antes de procesar.
- Sin cifrado en LAN: aceptable para pruebas locales; el cifrado llega en M4.
