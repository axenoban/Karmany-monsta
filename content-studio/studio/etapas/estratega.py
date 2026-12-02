"""Estratega: decide QUÉ publicar y CUÁNDO (calendario semanal)."""
from __future__ import annotations

import json
from datetime import date, timedelta

from .. import config, llm
from ..config import SALIDA
from ..modelos import PlanContenido
from ..proyecto import Proyecto

ROL = """Eres el estratega de contenido de un estudio de vídeo corto para redes sociales.
Diseñas calendarios que hacen crecer la audiencia: variedad de pilares, ganchos fuertes,
temas con potencial de compartirse y nada repetido. Piensas en retención y en comunidad,
no en volumen vacío."""


def planificar(inicio: date | None = None, cantidad: int | None = None, tema: str = "") -> list[Proyecto]:
    inicio = inicio or (date.today() + timedelta(days=1))
    cantidad = cantidad or config.estudio()["produccion"]["videos_por_semana"]
    plats = config.plataformas()
    horas = {k: v["mejores_horas"] for k, v in config.plataformas_activas().items()}

    publicados = [p.meta["idea"]["titulo"] for p in Proyecto.todos()]
    aprendizajes = SALIDA / "aprendizajes.json"
    contexto_aprendizaje = aprendizajes.read_text("utf-8") if aprendizajes.exists() else "Aún no hay datos."

    instrucciones = f"""Crea un plan de {cantidad} vídeos cortos para publicar entre el {inicio}
y el {inicio + timedelta(days=6)} (zona horaria {plats['zona_horaria']}).

Reparte las ideas según el peso de cada pilar del kit de marca.
Horas con mejor rendimiento por red: {json.dumps(horas, ensure_ascii=False)}
{f'Tema o campaña prioritaria de esta semana: {tema}' if tema else ''}

Títulos ya producidos (NO los repitas ni hagas variaciones obvias):
{json.dumps(publicados[-60:], ensure_ascii=False)}

Aprendizajes de las métricas anteriores (úsalos):
{contexto_aprendizaje}

Cada gancho debe poder decirse en menos de 2 segundos y generar curiosidad."""

    plan = llm.generar(ROL, instrucciones, PlanContenido)
    SALIDA.mkdir(exist_ok=True)
    (SALIDA / f"plan_{inicio}.json").write_text(plan.model_dump_json(indent=2), "utf-8")

    proyectos = [Proyecto.crear(idea) for idea in plan.ideas]
    costo = config.estudio()["presupuesto"]["costos_estimados_usd"]["guion"] / max(len(proyectos), 1)
    for p in proyectos:
        p.meta["costo_usd"] = round(costo, 4)
        p.guardar_meta()
    return proyectos
