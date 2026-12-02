# 🎬 Estudio de contenido IA

Un equipo completo, en parte agentes de IA y en parte código, que lleva cada vídeo **de la idea
a la publicación programada** en TikTok, Instagram Reels, YouTube Shorts, Facebook, X y LinkedIn,
y que aprende de las métricas para planificar mejor la semana siguiente.

```
 Estratega ──► Guionista ──► Director visual ──► Locutor ──► Generador visual ──► Montador
     ▲                                                                              │
     │                                                                              ▼
 Analista ◄── Publicador ◄── 👤 Tú (aprobación) ◄── Revisor de calidad ◄── Copywriter
```

## El equipo

| Rol | Agente de Claude Code | Módulo del pipeline | Qué hace |
|---|---|---|---|
| Estratega | `estratega-contenido` | `etapas/estratega.py` | Calendario semanal por pilares, ganchos, tendencias, horarios |
| Guionista | `guionista` | `etapas/guionista.py` | Guion escena por escena optimizado para retención |
| Director visual | `director-visual` | `etapas/director.py` | Storyboard, prompts de imagen/vídeo y movimientos de cámara |
| Locutor | `productor-audiovisual` | `etapas/locutor.py` | Voz en off por escena (ElevenLabs) + mapa de tiempos |
| Generador visual | `productor-audiovisual` | `etapas/visuales.py` | Imágenes con tu estilo (Scenario) o vídeo IA |
| Montador | `productor-audiovisual` | `etapas/montador.py` | Movimiento, subtítulos, música, 9:16 / 1:1 / 16:9, portada |
| Copywriter | `copywriter-social` | `etapas/copywriter.py` | Texto, título y hashtags por red, etiqueta de IA |
| Revisor | `revisor-calidad` | `etapas/revisor.py` | Ve fotogramas reales; marca, copyright, normas, límites técnicos |
| Publicador | `publicador` | `etapas/publicador.py` | Sube y programa vía Ayrshare (todas las redes con una API) |
| Analista | `analista-metricas` | `etapas/analista.py` | Métricas → `aprendizajes.json` que usa el estratega |
| Ingeniero | `ingeniero-pipeline` | — | Añade proveedores, arregla errores, optimiza costos |

Y un orquestador: el skill **`/producir-video`** coordina a todos desde Claude Code.

## Tres formas de usarlo

**1. Desde Claude Code (sin API key de Anthropic):** escribe `/producir-video 3 vídeos sobre el lore de
las criaturas`. Los agentes escriben guion, storyboard y copys; el pipeline hace voz, imágenes y montaje.

**2. Por línea de comandos (con `ANTHROPIC_API_KEY`):**
```bash
cd content-studio
pip install -r requirements.txt          # y ffmpeg instalado en el sistema
cp .env.example .env                     # rellena tus claves
python -m studio demo                    # prueba gratis: monta un vídeo con placeholders
python -m studio planificar --tema "Refugio Valle Jade"
python -m studio producir                # todos los proyectos pendientes (reanuda si se corta)
python -m studio estado
python -m studio aprobar <id>            # tras ver salida/<id>/video_vertical.mp4
python -m studio programar --simulacro   # muestra lo que se enviaría
python -m studio programar
python -m studio metricas                # unos días después
```
Si el revisor bloquea un vídeo: `python -m studio rehacer <id>` (reescribe el guion con sus notas)
o `--desde visuales` para regenerar solo las imágenes.

**3. En piloto automático (GitHub Actions, `.github/workflows/contenido-ia.yml`):**
- Domingo: planifica y produce la semana; sube los vídeos como artefacto.
- Te llega una solicitud de aprobación (Environment `publicacion`); revisas los vídeos y
  pulsas *Approve* → se programan en las redes.
- Miércoles: recoge métricas y actualiza los aprendizajes.

## Puesta en marcha

1. **Kit de marca** — edita `config/marca.yaml` (audiencia, voz, pilares, estilo visual, límites).
   Es lo que más influye en la calidad.
2. **Redes** — activa las que uses en `config/plataformas.yaml` y ajusta las mejores horas.
3. **Cuentas y claves** (`.env` o secretos de GitHub):

| Servicio | Para qué | Variable |
|---|---|---|
| [Anthropic](https://console.anthropic.com) | Estrategia, guion, storyboard, copys, revisión, análisis | `ANTHROPIC_API_KEY` |
| [ElevenLabs](https://elevenlabs.io) | Voz en off (o clona tu propia voz) | `ELEVENLABS_API_KEY` |
| [Scenario](https://www.scenario.com) | Imágenes con un modelo entrenado en tu estilo | `SCENARIO_API_KEY` (`key:secret`) |
| [Ayrshare](https://www.ayrshare.com) | Publicar, programar y métricas en todas las redes | `AYRSHARE_API_KEY` |

4. **Presupuesto** — `config/estudio.yaml → presupuesto.max_usd_por_video`. El pipeline se detiene
   antes de gastar de más. El coste acumulado de cada vídeo está en `salida/<id>/proyecto.json`.

## Lo que se suele olvidar (y ya está incluido)

- **Aprobación humana** antes de publicar (`aprobacion_humana: true`). Recomendado al menos
  las primeras semanas.
- **Etiquetado de IA:** TikTok, Meta y YouTube exigen declarar contenido realista generado con IA.
  El copywriter añade una línea de aviso y el revisor lo comprueba; además **activa la casilla de
  contenido IA** en cada red si la API no lo hace (puedes añadir campos por red en
  `plataformas.yaml → <red>.opciones_ayrshare` tras confirmarlos en la doc de Ayrshare).
- **Derechos:** nada de personas reales, marcas ni personajes de terceros; música solo con licencia
  (`produccion.musica_fondo`). Si clonas una voz, que sea la tuya o con permiso por escrito.
- **Subtítulos quemados** (la mayoría ve vídeos sin sonido) y **texto en pantalla** para el gancho.
- **Multi-formato** automático y **portada** (`portada.jpg`).
- **Bucle de aprendizaje:** métricas → `aprendizajes.json` → siguiente calendario.
- **Control de costes** y **reanudación** sin pagar dos veces lo ya generado.
- **Comunidad:** publicar es la mitad; responde comentarios en la primera hora (el copywriter
  puede proponerte respuestas) y convierte las preguntas frecuentes en vídeos.

## Ampliar

- **Vídeo IA en vez de imágenes animadas** (Runway, Kling, Veo, Luma…): añade un proveedor en
  `etapas/visuales.py` que guarde `escenas/plano_XX.mp4`; el montador ya lo usa. Pídeselo al
  agente `ingeniero-pipeline`.
- **Avatar presentador** (HeyGen, Synthesia…) o **música generada**: mismo patrón.

## Estructura

```
content-studio/
├── config/          marca.yaml · plataformas.yaml · estudio.yaml
├── studio/          __main__ (CLI) · pipeline · proyecto · modelos · llm · medios · demo
│   └── etapas/      estratega · guionista · director · locutor · visuales · montador
│                    copywriter · revisor · publicador · analista
└── salida/<id>/     proyecto.json · guion.json · storyboard.json · tiempos.json · copys.json
                     revision.json · publicacion.json · voz.mp3 · escenas/ · video_*.mp4 · portada.jpg
```

> ⚠️ Las llamadas a Scenario, ElevenLabs y Ayrshare se escribieron según su documentación pública
> pero no se probaron con claves reales. Antes del primer uso real, ejecuta un vídeo de prueba y
> `programar --simulacro`.
