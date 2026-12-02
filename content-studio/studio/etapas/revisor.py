"""Revisor de calidad y cumplimiento: nada sale sin pasar por aquí.

Dos capas:
1. Comprobaciones automáticas (duración, longitud de textos, archivos).
2. Revisión de Claude viendo fotogramas reales del vídeo + guion + copys.
"""
from __future__ import annotations

from .. import config, llm, medios
from ..modelos import Copys, Revision
from ..proyecto import Proyecto

ROL = """Eres el editor jefe y responsable de cumplimiento de un estudio de contenido.
Revisas con ojo crítico antes de publicar. Bloqueas (aprobado=false) si hay:
- Afirmaciones falsas, promesas no confirmadas o algo que viole los límites de la marca.
- Parecido con personas reales, marcas, personajes o juegos de terceros (copyright).
- Contenido que incumpla normas de TikTok, Meta o YouTube (incluido etiquetar IA).
- Gancho débil, subtítulos ilegibles o tapando lo importante, errores ortográficos.
Sé concreto: cada problema debe decir qué cambiar."""


def _chequeos(p: Proyecto, copys: Copys) -> list[str]:
    problemas = []
    tiempos = p.cargar_dict("tiempos.json")
    activas = config.plataformas_activas()
    for nombre, reglas in activas.items():
        if tiempos["duracion_total"] > reglas["duracion_max_s"]:
            problemas.append(f"{nombre}: dura {tiempos['duracion_total']:.0f}s y el máximo es {reglas['duracion_max_s']}s")
        if tiempos["duracion_total"] < reglas.get("duracion_min_s", 0):
            problemas.append(f"{nombre}: dura {tiempos['duracion_total']:.0f}s; para monetizar necesita "
                             f"al menos {reglas['duracion_min_s']}s")
        if not (p.dir / f"video_{reglas['formato']}.mp4").exists():
            problemas.append(f"{nombre}: falta video_{reglas['formato']}.mp4")
    por_red = {c.plataforma.lower(): c for c in copys.copys}
    for nombre, reglas in activas.items():
        c = por_red.get(nombre)
        if not c:
            problemas.append(f"{nombre}: no tiene copy")
            continue
        largo = len(c.texto) + sum(len(h) + 2 for h in c.hashtags)
        if largo > reglas["caracteres_max"]:
            problemas.append(f"{nombre}: el copy tiene {largo} caracteres (máx. {reglas['caracteres_max']})")
        if len(c.hashtags) > reglas["hashtags_max"]:
            problemas.append(f"{nombre}: {len(c.hashtags)} hashtags (máx. {reglas['hashtags_max']})")
        if "titulo_max" in reglas and len(c.titulo) > reglas["titulo_max"]:
            problemas.append(f"{nombre}: título demasiado largo")
    return problemas


def revisar(p: Proyecto) -> Revision:
    copys = p.cargar("copys.json", Copys)
    automaticos = _chequeos(p, copys)

    # fotogramas del vídeo principal para que Claude vea el resultado real
    formato = next(iter(config.plataformas_activas().values()))["formato"]
    video = p.dir / f"video_{formato}.mp4"
    total = medios.duracion(video)
    fotogramas = []
    for i, frac in enumerate((0.05, 0.35, 0.65, 0.95)):
        f = p.ruta("tmp", f"revision_{i}.jpg")
        medios.ejecutar(["-ss", f"{total * frac:.2f}", "-i", str(video), "-frames:v", "1",
                         "-vf", "scale=540:-2", str(f)])
        fotogramas.append(f)

    instrucciones = f"""Revisa este vídeo antes de publicarlo. Tienes 4 fotogramas (inicio → final).

GUION:
{(p.dir / 'guion.json').read_text('utf-8')}

COPYS:
{copys.model_dump_json(indent=2)}

PROMPTS VISUALES USADOS:
{(p.dir / 'storyboard.json').read_text('utf-8')}

Problemas ya detectados automáticamente (inclúyelos como bloqueantes si siguen):
{automaticos or 'ninguno'}"""
    rev = llm.generar(ROL, instrucciones, Revision, imagenes=fotogramas)
    if automaticos:
        rev.aprobado = False
        rev.problemas = list(dict.fromkeys(automaticos + rev.problemas))
    p.guardar("revision.json", rev)
    if rev.aprobado:
        p.registrar("revisado", f"Aprobado por el revisor IA ({rev.puntuacion}/10)")
    else:
        p.registrar(p.estado, f"Bloqueado por el revisor: {len(rev.problemas)} problemas")
    return rev
