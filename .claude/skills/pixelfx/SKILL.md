---
name: pixelfx
description: Crear, revisar, recolorear o exportar efectos visuales pixel art, animaciones de sprites y sprite sheets para Godot con PixelFX. Usar ante pedidos de VFX pixelados, destellos, impactos, partículas, transiciones animadas o revisión visual de estos efectos.
license: MIT
compatibility: Node.js 18+ para renderizar. FFmpeg opcional para GIF y MP4.
---

# PixelFX en Karmany Monsta

Aplicar `AGENTS.md`, `.claude/skills/README.md` y el alcance visual autorizado. La integración artística corresponde a F50. Para una propuesta, trabajar fuera del proyecto y mostrar la previsualización. Los ejemplos del catálogo son referencias de movimiento y color. Usar las referencias aprobadas de Karmany para decidir qué representan en el juego.

## Preparar el taller de efectos

Usar una copia de trabajo externa de [patch-gg/pixelfx](https://github.com/patch-gg/pixelfx), revisión `5294518ce7c72e48b6100a744596e0acf57f2826`. La skill está adaptada de `skills/pixelfx/SKILL.md` de esa revisión. Desde un directorio de trabajo fuera de Karmany:

```sh
git clone https://github.com/patch-gg/pixelfx.git pixelfx-taller
cd pixelfx-taller
git switch --detach 5294518ce7c72e48b6100a744596e0acf57f2826
node tools/list.mjs torch
node tools/render.mjs fire/torch --sheet
```

Si ya existe un taller, verificar su revisión y preservar sus cambios. Ejecutar allí todos los comandos `tools/*.mjs` de esta guía. Abrir `records/fire/torch/contact.png` para inspeccionar el movimiento. La exportación produce `torch.png` y `torch.json` en ese mismo directorio. Node se usa durante la creación del recurso.

## Integrar un efecto aprobado en Godot

- Elegir el candidato según su legibilidad al tamaño real del tablero. Comparar la silueta y el contraste con el fondo de la escena.
- Importar el PNG con compresión sin pérdida, usar filtrado nearest en el nodo o su ancestro y configurar los fotogramas en SpriteFrames según los rectángulos y duraciones del JSON. Respetar el pivote, el bucle y los tiempos de la exportación.
- Reproducir el efecto a partir de eventos visibles ya resueltos por la sesión. Respetar la compuerta de revelación y mantener cualquier pausa visual limitada a la animación. La autoridad de partida conserva el control de turnos, azar y resultados.
- Verificar reproducción, finalización o bucle y salida de escena. Incluir únicamente los recursos utilizados con su licencia, y conservar la receta de generación si se personaliza el efecto.

## 1. Look for an existing effect first

`node tools/list.mjs <words>` searches ids, names, tags and descriptions (`node tools/list.mjs frost`,
`node tools/list.mjs slash loop`). `docs/CATALOG.md` lists everything by category. Render the candidates and
look at them before choosing. Most requests are an existing effect with different options:

- `palette`: the main ramp, dark to bright, as hex strings. Any `PAL` ramp in `src/core/color.js` (fire ember
  lava smoke dust ice water electric volt poison holy heal arcane shadow blood earth stone gold leaf wood metal
  bone neon cyber matrix candy night) or your own. A blue fire is `{"palette": PAL.ice}`.
- `seed` for a different but equivalent take; `flip` to face left; `angle` to rotate; `light` (0..1+) for glow
  strength; plus each effect's own knobs in its `meta.options` (size, count, radius, text, height...).
- Try options without editing code: `node tools/render.mjs fire/torch --opts '{"palette":["#102","#215","#43a","#8cf","#fff"]}'`.

## 3. Make a new one

Read `docs/AUTHORING.md` first: it is the contract (meta, `draw(p, t, o)` for pure effects or `create(o)` for
simulated ones, local coordinates, seamless loops, ending empty), the toolkit, the painter API and the quality bar.
Then:

1. **Say it in one line** with art direction: what it is, how it moves, its palette, its timing. "A frost nova:
   crystals erupt in a ring from the feet outward, a white flash at the center, shards spin off, the floor stays
   frosted and fades."
2. **Find references** in the library: `node tools/list.mjs <words>`, then read the two or three closest effect
   files and borrow their techniques (`Particles` and `Bits` in `src/core/sim.js` for sparks, smoke and debris,
   `p.disc` for translucent volumes, `cycle` for seamless particles, `tileFbm` scrolls for flames and water). Look at
   the closest of [Hugo Duprez's effects](https://www.spritefusion.com/pixel-art-vfx) too: they are the quality bar.
   If his has more detail, light or life at the same size on screen, yours isn't done.
3. **Draft.** `node tools/new.mjs <category>/<name>` (add `--loop` for a loop) gives a working file. When the
   direction is open, write 3 to 5 genuinely different drafts (`<name>-a.js` .. `-e.js`), render them all
   (`node tools/render.mjs "<category>/<name>-*"`) and look at every contact sheet before choosing. Show the user
   the strongest two or three if they're around (`--gif` makes animations to share).
4. **Look, judge, fix.** Render, open `records/<id>/contact.png`, and judge like a picky pixel artist. Fix the
   worst thing, render again. Three rounds minimum; a showpiece takes more. `--all` shows every frame,
   `--mp4` shows motion at full speed.
5. **Act it out** if a character is involved: add `export const act` (see "Acts" in `docs/AUTHORING.md`), with a wind-up before t = 0,
   a pose change on the release frame, a freeze on contact and a recovery. `node tools/act.mjs <id>` shows consecutive 12 fps steps:
   judge motion from those and from `--mp4`, not from a contact sheet's samples.
6. **Check.** `node tools/check.mjs <id>` catches drawing outside the canvas, one-shots that don't end empty,
   loop seams, unseeded randomness and slow frames, and in an act: keys out of order, unknown pose fields and hands
   that teleport. Fix until it passes clean. Delete the drafts you didn't keep.

What to look for, and the usual fix:

| you see | fix |
|---|---|
| it reads as mush at 1x | fewer colors, a clear silhouette, one focal point, bigger shapes |
| speckle: lone noise pixels inside shapes | threshold noise less, quantize with `at()`, no noise on small shapes |
| floaty, no punch | fast in, slow out (`ease.outQuart`/`outExpo`), a 1 to 2 frame white hero frame, shorter total time |
| stiff or mechanical | vary every particle (size, speed, delay, life), add secondary motion (sparks, smoke, debris) |
| washed out | less glow (k 0.2 to 0.5), darker edge steps, keep white for the hottest core only |
| flat | light from one side: brighter top-left, darker bottom-right step; a darker ramp step at the base |
| smooth gradients, vector look | hard ramp steps in color; softness only in light and in translucent smoke |
| a checkerboard where smoke should be | `SMOKE`, `VAPOUR` or `DUST` particles, or `p.disc`: truly translucent, lit on top |
| seam when a loop wraps | `cycle`, `loopNoise(phase)`, whole-cell `tileNoise` scrolls, `sin(phase * TAU * n)` |
| a one-shot that pops off | let it shrink, dither out or fall away before t = duration |
| a great effect on a dead character | give it an act: wind-up, release pose, freeze on contact, a target that reacts, recovery |
| the act feels weightless | a wind-up the opposite way to the blow, a longer freeze (up to 0.2 s), a bigger silhouette change, shake |
| the hit lands out of sync | move the hit key to the effect's own constant, not to a time you eyeballed |
| he holds the weapon badly | keep a bend in the elbow, shafts in front of the chest; on a swing the blade lags the hand; arms reach about 15 px and don't stretch, so step the body in |
| his arms cross or the pose looks flat | he faces three-quarters towards us: for open arms the near hand goes left (`fx < 0`), far hand right, with `turn: 1`; `yaw` really turns him |

Directional effects face right, ground effects stand on y = 0, actor effects wrap `o.actor` (a 24 x 38 stock
character's mask and pixels), and nothing uses `Math.random`. Generic motifs are fine; never recreate a specific game's
sprites, characters or logos.

