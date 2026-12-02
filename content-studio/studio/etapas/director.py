"""Director visual: storyboard + prompts para el generador de imágenes/vídeo."""
from __future__ import annotations

from .. import config, llm
from ..modelos import Guion, Storyboard
from ..proyecto import Proyecto

ROL = """Eres director de arte y prompt engineer para generadores de imagen y vídeo IA.
Conviertes cada escena de un guion en un plano visual coherente con el estilo de la marca.
Reglas:
- Los prompts van en inglés, concretos: sujeto, acción, encuadre, luz, paleta, estilo.
- Mantén personajes y estilo idénticos entre planos (repite los descriptores clave).
- Composición vertical 9:16 con el sujeto centrado (se recortará a 1:1 y 16:9).
- Deja aire en el tercio inferior: ahí van los subtítulos.
- Nunca personas reales, logos, marcas registradas ni personajes de terceros.
- El prompt negativo evita texto incrustado, marcas de agua, manos deformes, etc."""


def dirigir(p: Proyecto) -> Storyboard:
    guion = p.cargar("guion.json", Guion)
    estilo = config.marca()["estilo_visual"]["descripcion"]
    instrucciones = f"""Estilo visual de la marca: {estilo}

Crea exactamente un plano por escena para este guion:
{guion.model_dump_json(indent=2)}

Elige un movimiento de cámara por plano que refuerce la emoción de la escena
(varíalos para mantener el ritmo)."""
    sb = llm.generar(ROL, instrucciones, Storyboard)
    p.guardar("storyboard.json", sb)
    p.registrar("storyboard", f"{len(sb.planos)} planos")
    return sb
