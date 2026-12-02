# Cómo funciona el ciclo (y cómo darme órdenes)

Tú das **instrucciones** en lenguaje normal. Yo (Claude, el orquestador) las registro como
**órdenes**, las reparto entre el equipo y las llevo por el ciclo hasta cerrarlas.

```
 ① Orden ─► ② Plan ─► ③ Producción ─► ④ Revisión ─► ⑤ Aprobación ─► ⑥ Publicación ─► ⑦ Medición ─► ⑧ Aprendizaje
   TÚ        estratega   guionista,      revisor        TÚ               publicador        analista       ↺ vuelve a ②
                         director visual,
                         generador IA,
                         copywriter,
                         productor
```

## Tus tres puntos de decisión
1. **Plan** (solo en campañas o lotes de vídeos): "vale" o "cambia la idea 2 por…".
2. **Aprobación** (siempre): te enseño portada, gancho, duración y veredicto del revisor →
   "aprueba", "aprueba todo" o "cambia…".
3. **Publicación** (siempre): te enseño el simulacro → "publica".

Todo lo demás lo hace el equipo solo.

## Ejemplos de órdenes

| Quieres… | Dime algo como… |
|---|---|
| Producir | "Haz 3 vídeos sobre las criaturas del Valle Jade para esta semana" |
| Campaña | "Campaña de 5 vídeos para anunciar la demo, tono misterioso" |
| Cambiar algo | "El gancho del vídeo 2 es flojo", "Pon otra voz", "Rehaz el plano 3 más oscuro" |
| Subir calidad | "Anima los planos con IA", "Hazlo con Runway Gen-4.5" |
| Decidir | "Aprueba todo", "Rechaza el de los bugs" |
| Publicar | "Programa lo aprobado" |
| Saber cómo va | "Tablero", "¿Qué espera de mí?", "¿Cuánto llevamos gastado?" |
| Aprender | "¿Qué funcionó esta semana?", "Informe mensual" |
| Ajustar el equipo | "Usa Veo para vídeo", "Cambia la paleta de marca", "Activa LinkedIn" |

Cuanto más concreta la orden (tema, número, tono, fecha, red), menos supongo. Si no lo dices,
uso el kit de marca (`config/marca.yaml`) y te digo lo que he supuesto.

## Dónde queda todo
- Órdenes: `salida/ordenes/<id>.json` (texto original, fase, vídeos, historial, costes).
- Vídeos: `salida/<id>/` (guion, storyboard, copys, revisión, vídeo, portada…).
- Vista general: `python -m studio tablero` (o pídeme "tablero").

## Modo borrador → producción
Sin configurar nada, el ciclo ya funciona: guion, storyboard, copys y revisión los hacen los
agentes; la voz sale muda, las imágenes son de relleno y la publicación se queda en simulacro.
Sirve para validar ideas, ritmo y textos. Cuando quieras calidad real, configuramos al final
(`python -m studio requisitos` lista lo que falta) y el mismo ciclo produce en serio.
