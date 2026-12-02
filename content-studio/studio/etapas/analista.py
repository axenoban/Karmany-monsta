"""Analista: recoge métricas y convierte los números en decisiones para el estratega."""
from __future__ import annotations

import json

import requests

from .. import config, llm
from ..config import SALIDA
from ..modelos import Aprendizajes
from ..proyecto import Proyecto
from .publicador import API, NOMBRES, _headers

ROL = """Eres analista de datos de redes sociales. Encuentras patrones accionables:
qué ganchos, pilares, duraciones y horarios retienen y convierten mejor.
Separa señal de ruido (pocos datos = conclusiones prudentes). Sé concreto."""


def recoger() -> list[dict]:
    filas = []
    for p in Proyecto.todos("programado") + Proyecto.todos("publicado"):
        pub = p.cargar_dict("publicacion.json")
        metricas = {}
        for red, resp in pub.get("publicaciones", {}).items():
            post_id = resp.get("id")
            if not post_id:
                continue
            r = requests.post(f"{API}/analytics/post", headers=_headers(), timeout=60,
                              json={"id": post_id, "platforms": [NOMBRES[red]]})
            if r.ok:
                metricas[red] = r.json()
        if metricas:
            p.guardar("metricas.json", metricas)
            if p.estado == "programado":
                p.registrar("publicado", "Métricas disponibles: ya está publicado")
        filas.append({"id": p.id, "idea": p.meta["idea"], "metricas": metricas})
    return filas


def analizar() -> Aprendizajes | None:
    filas = recoger()
    if not any(f["metricas"] for f in filas):
        print("Todavía no hay métricas para analizar.")
        return None
    instrucciones = f"""Analiza el rendimiento de estos vídeos (idea + métricas brutas por red):
{json.dumps(filas, ensure_ascii=False)[:150000]}

Pilares disponibles: {[p['nombre'] for p in config.marca()['pilares_de_contenido']]}"""
    ap = llm.generar(ROL, instrucciones, Aprendizajes)
    (SALIDA / "aprendizajes.json").write_text(ap.model_dump_json(indent=2), "utf-8")
    return ap
