"""Copywriter social: texto, título y hashtags adaptados a cada red."""
from __future__ import annotations

import json

from .. import config, llm
from ..modelos import Copys, Guion
from ..proyecto import Proyecto

ROL = """Eres copywriter de redes sociales. Escribes descripciones que hacen que la gente
vea el vídeo completo, comente y guarde. Adaptas el registro a cada red:
TikTok directo y con humor, Instagram con algo más de contexto, YouTube con título
optimizado para búsqueda, LinkedIn profesional, X ultracorto.
La primera línea es lo único que se ve sin pulsar "más": hazla irresistible.
Hashtags: mezcla 1-2 amplios con nicho específico; sin '#' repetidos; nunca spam."""


def escribir(p: Proyecto) -> Copys:
    guion = p.cargar("guion.json", Guion)
    reglas = {
        k: {c: v[c] for c in ("caracteres_max", "hashtags_max", "etiqueta_ia") if c in v}
        | ({"titulo_max": v["titulo_max"]} if "titulo_max" in v else {})
        for k, v in config.plataformas_activas().items()
    }
    instrucciones = f"""Escribe un copy por cada una de estas redes, respetando sus límites:
{json.dumps(reglas, ensure_ascii=False, indent=2)}

Si etiqueta_ia es true, incluye al final una línea breve y honesta indicando que el
vídeo se hizo con ayuda de IA (p. ej. "🤖 Creado con ayuda de IA").
Los hashtags van en la lista `hashtags` (sin '#'), no dentro de `texto`.

Guion del vídeo:
{guion.model_dump_json(indent=2)}"""
    copys = llm.generar(ROL, instrucciones, Copys)
    p.guardar("copys.json", copys)
    p.registrar("copys", f"Copys para {', '.join(c.plataforma for c in copys.copys)}")
    return copys
