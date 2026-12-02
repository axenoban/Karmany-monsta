---
name: producir-video
description: Orquesta al equipo de contenido IA de content-studio para llevar uno o varios vídeos de la idea a la publicación programada (estrategia, guion, storyboard, voz, visuales, montaje, copys, revisión, aprobación, programación). Úsalo cuando el usuario pida crear, producir o programar vídeos para redes sociales.
---

# Producir vídeo(s) con el equipo

Argumentos opcionales: tema, cantidad de vídeos, id de un proyecto existente.

## 0. Preparación
- `cd content-studio && python -m studio estado` para ver qué hay en curso.
- Comprueba qué claves hay en `content-studio/.env` (sin mostrar sus valores) y qué proveedores
  están configurados en `config/estudio.yaml`. Sin claves de voz/imagen, usa `silencio`/`marcador`
  y avísalo al usuario.

## 1. Estrategia → subagente `estratega-contenido`
Pide N ideas (por defecto `produccion.videos_por_semana`) para el tema dado. Debe crear los
proyectos con `python -m studio nuevo ...`. Enseña el plan al usuario y espera su visto bueno
antes de seguir si es la primera vez o si lo pidió.

## 2. Por cada proyecto (en paralelo cuando sean independientes)
1. `guionista` → `guion.json` + `entregar <id> guion`
2. `director-visual` → `storyboard.json` + `entregar <id> storyboard`
3. `copywriter-social` → `copys.json` + `entregar <id> copys`
4. Si hay herramientas `mcp__fal__*`: `generador-visual-ia` genera los planos (y clips de vídeo si
   se pidieron) en `escenas/`. Si no, el pipeline los genera con el proveedor de `config/estudio.yaml`.
5. `productor-audiovisual` → `python -m studio producir <id>` (voz, visuales, montaje) y control
   de calidad visual con hoja de contacto.
6. `revisor-calidad` → informe. Si BLOQUEA: vuelve al agente responsable con los problemas
   (guion → guionista, imagen → director-visual, copy → copywriter) y repite. Máximo 2 vueltas;
   después, pregunta al usuario.

Si existe `ANTHROPIC_API_KEY`, los pasos 1-6 también pueden hacerse de una vez con
`python -m studio producir <id>` (incluye revisión automática con fotogramas).

## 3. Aprobación humana
Muestra al usuario por cada vídeo: gancho, duración, portada (`salida/<id>/portada.jpg`),
veredicto del revisor y fecha programada. Solo con su OK: `python -m studio aprobar <id>`.

## 4. Programación → subagente `publicador`
Simulacro primero (`programar --simulacro`), confirmación explícita del usuario, luego `programar`.

## 5. Cierre
Resumen final: vídeos programados (red, fecha local), costo estimado por vídeo
(`proyecto.json → costo_usd`), y recordatorio de ejecutar el `analista-metricas` en unos días.
