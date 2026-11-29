# Skills de Godot (fuente: skills-hub.ai/sources/godot-skills)

Guías genéricas de Godot 4.x. **Las reglas del proyecto mandan** (`AGENTS.md`):

- GDScript con avisos tratados como error: no inferir tipos desde Variant
  (`var x: Variant = ...` o tipo explícito), `as` tiene precedencia sobre `==`,
  las lambdas capturan locales por copia, no usar el nombre `rpc` en Nodes.
- La UI es proyección de `KarmanyFullMatchSession` / `KarmanyMatchAuthority`;
  nunca fuente de verdad. No inventar reglas, nombres ni contenido.
- `godot-live-edit` requiere el editor abierto en el PC del propietario con el
  plugin godot-ai-bridge y sus herramientas MCP: **solo sesiones locales**.
  En la nube se trabaja con Godot headless (tests y capturas con xvfb).
- `godot-shader`: reservado para la fase de arte (F50).
