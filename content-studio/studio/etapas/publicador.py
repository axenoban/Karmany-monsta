"""Publicador: sube los vídeos y los deja programados en cada red vía Ayrshare.

Ayrshare (https://www.ayrshare.com) conecta TikTok, Instagram, YouTube, Facebook,
X y LinkedIn con una sola API, así no hay que pasar la revisión de apps de cada red.
"""
from __future__ import annotations

import base64
from datetime import datetime, timedelta, timezone
from zoneinfo import ZoneInfo

import requests

from .. import config
from ..modelos import Copys
from ..proyecto import Proyecto

API = "https://api.ayrshare.com/api"

# nombre interno → nombre de plataforma en Ayrshare
NOMBRES = {"tiktok": "tiktok", "instagram": "instagram", "youtube": "youtube",
           "facebook": "facebook", "x": "twitter", "linkedin": "linkedin"}


def _headers() -> dict:
    return {"Authorization": f"Bearer {config.secreto('AYRSHARE_API_KEY')}"}


def _subir(ruta) -> str:
    datos = base64.b64encode(ruta.read_bytes()).decode()
    r = requests.post(f"{API}/media/upload", headers=_headers(), timeout=600,
                      json={"file": f"data:video/mp4;base64,{datos}", "fileName": ruta.name})
    r.raise_for_status()
    return r.json()["url"]


def fecha_programada(p: Proyecto) -> datetime:
    zona = ZoneInfo(config.plataformas()["zona_horaria"])
    idea = p.meta["idea"]
    local = datetime.fromisoformat(f"{idea['fecha']}T{idea['hora']}").replace(tzinfo=zona)
    minimo = datetime.now(zona) + timedelta(minutes=15)
    return max(local, minimo).astimezone(timezone.utc)  # si la fecha ya pasó, lo antes posible


def programar(p: Proyecto, simulacro: bool = False) -> dict:
    if config.proveedor("publicacion")[1] and not simulacro:
        print("  ! Sin AYRSHARE_API_KEY: solo simulacro (modo borrador)")
        simulacro = True
    copys = {c.plataforma.lower(): c for c in p.cargar("copys.json", Copys).copys}
    cuando = fecha_programada(p)
    urls: dict[str, str] = {}
    resultado = {"programado_para_utc": cuando.isoformat(), "publicaciones": {}}

    for nombre, reglas in config.plataformas_activas().items():
        c = copys[nombre]
        fmt = reglas["formato"]
        if fmt not in urls:
            urls[fmt] = "SIMULACRO" if simulacro else _subir(p.dir / f"video_{fmt}.mp4")
        texto = c.texto + ("\n\n" + " ".join("#" + h.lstrip("#") for h in c.hashtags) if c.hashtags else "")
        cuerpo = {
            "post": texto,
            "platforms": [NOMBRES[nombre]],
            "mediaUrls": [urls[fmt]],
            "isVideo": True,
            "scheduleDate": cuando.strftime("%Y-%m-%dT%H:%M:%SZ"),
        }
        if nombre == "youtube":
            cuerpo["youTubeOptions"] = {"title": c.titulo or p.meta["idea"]["titulo"],
                                        "visibility": "public", "shorts": fmt == "vertical"}
        cuerpo.update(reglas.get("opciones_ayrshare", {}))  # campos extra por red (config)

        if simulacro:
            resultado["publicaciones"][nombre] = {"simulacro": True, "peticion": cuerpo}
            continue
        r = requests.post(f"{API}/post", headers=_headers(), json=cuerpo, timeout=120)
        resultado["publicaciones"][nombre] = r.json() if r.content else {"status": r.status_code}
        r.raise_for_status()

    p.guardar("publicacion.json", resultado)
    if not simulacro:
        p.registrar("programado", f"Programado para {cuando:%Y-%m-%d %H:%M} UTC")
    return resultado
