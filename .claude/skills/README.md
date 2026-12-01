# Skills del proyecto

Guías de Godot 4.x procedentes de skills-hub.ai/sources/godot-skills. **Las reglas del proyecto mandan** (`AGENTS.md`):

- GDScript con avisos tratados como error: no inferir tipos desde Variant
  (`var x: Variant = ...` o tipo explícito), `as` tiene precedencia sobre `==`,
  las lambdas capturan locales por copia, no usar el nombre `rpc` en Nodes.
- La UI es proyección de `KarmanyFullMatchSession` / `KarmanyMatchAuthority`;
  nunca fuente de verdad. No inventar reglas, nombres ni contenido.
- `godot-live-edit` requiere el editor abierto en el PC del propietario con el
  plugin godot-ai-bridge y sus herramientas MCP: **solo sesiones locales**.
  En la nube se trabaja con Godot headless (tests y capturas con xvfb).
- `godot-shader`: reservado para la fase de arte (F50).

## Efectos pixel art

Para crear, revisar o exportar VFX pixelados, usar [PixelFX](pixelfx/SKILL.md). Claude Code también permite invocarla con `/pixelfx`. Las propuestas se preparan en un taller externo. La incorporación al juego sigue el alcance aprobado de F50 o de la tarea visual autorizada.
