"""Guionista: convierte una idea en un guion escena por escena."""
from __future__ import annotations

import json

from .. import config, llm
from ..modelos import Guion
from ..proyecto import Proyecto

ROL = """Eres un guionista experto en vídeo vertical corto (TikTok, Reels, Shorts).
Reglas de oro:
- La escena 1 ES el gancho: se entiende sin sonido y atrapa en menos de 2 segundos.
- Una idea por escena, frases cortas y habladas (se van a locutar).
- Bucle de curiosidad: plantea una pregunta pronto y respóndela al final.
- Cada 3-5 segundos debe pasar algo nuevo (cambio visual o giro).
- Termina con UNA llamada a la acción del kit de marca.
- Velocidad real de la voz: ~3,0 palabras por segundo (medido). Para superar 61 s escribe 195-210 palabras.
- Cumple `estructura_narrativa`, `monetizacion` y `limites` del kit de marca: morbo sin detalle
  gráfico; si es ficción, tipo="dramatizada" y la escena 1 lleva texto_en_pantalla "HISTORIA DRAMATIZADA";
  si es un caso real, tipo="caso_real" con las URLs de los medios en `fuentes` y solo hechos publicados."""


def escribir(p: Proyecto, notas: str = "") -> Guion:
    duracion = config.estudio()["produccion"]["duracion_objetivo_s"]
    instrucciones = f"""Escribe el guion para esta idea:
{json.dumps(p.meta['idea'], ensure_ascii=False, indent=2)}

Duración objetivo: unos {duracion} segundos (entre 5 y 9 escenas).
{f'Correcciones pedidas en la revisión anterior: {notas}' if notas else ''}"""
    guion = llm.generar(ROL, instrucciones, Guion)
    p.guardar("guion.json", guion)
    p.registrar("guion", f"Guion de {len(guion.escenas)} escenas")
    return guion
