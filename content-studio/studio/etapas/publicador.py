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


CHECKLIST = {
    "tiktok": ["Activa «Contenido generado por IA» en Más opciones",
               "Añade un sonido en tendencia a volumen bajo (lo hace crecer en el algoritmo)",
               "Programa desde TikTok Studio en la web (hasta 10 días antes)"],
    "instagram": ["Activa la etiqueta «Hecho con IA»",
                  "Programa desde Meta Business Suite (gratis) o la app (Opciones avanzadas → Programar)",
                  "Elige la portada (portada.jpg) y comparte también en Facebook si lo tienes vinculado"],
    "youtube": ["YouTube Studio → Subir → Detalles: marca «Contenido alterado o sintético» = Sí",
                "Pega el título y la descripción; visibilidad «Programar» a la hora indicada",
                "Shorts: el vídeo vertical de ≤3 min se clasifica como Short solo"],
    "facebook": ["Meta Business Suite → Reel → etiqueta de IA → Programar"],
    "x": ["Publica o programa desde x.com"],
    "linkedin": ["Publica o programa desde LinkedIn (icono de reloj)"],
}


def kit_manual(p: Proyecto) -> dict:
    """Publicación gratuita: deja todo listo para subir a mano con los programadores nativos."""
    copys = {c.plataforma.lower(): c for c in p.cargar("copys.json", Copys).copys}
    zona = ZoneInfo(config.plataformas()["zona_horaria"])
    cuando = fecha_programada(p).astimezone(zona)
    kit = p.ruta("publicar", "LEEME.md")
    lineas = [f"# Kit de publicación — {p.meta['idea']['titulo']}",
              f"\n**Publicar el {cuando:%d/%m/%Y a las %H:%M} ({zona.key})**\n"]
    for nombre, reglas in config.plataformas_activas().items():
        c = copys.get(nombre)
        if not c:
            continue
        texto = c.texto + ("\n\n" + " ".join("#" + h.lstrip("#") for h in c.hashtags) if c.hashtags else "")
        (p.ruta("publicar", f"{nombre}.txt")).write_text(
            (f"TÍTULO: {c.titulo}\n\n" if c.titulo else "") + texto + "\n", "utf-8")
        lineas += [f"## {nombre.capitalize()}", f"- Vídeo: `video_{reglas['formato']}.mp4` · Portada: `portada.jpg`",
                   f"- Texto: `publicar/{nombre}.txt`", *[f"- [ ] {paso}" for paso in CHECKLIST.get(nombre, [])], ""]
    lineas.append(f"Cuando esté subido: `python -m studio publicado {p.id}`")
    kit.write_text("\n".join(lineas), "utf-8")
    p.meta["publicacion_manual"] = True
    p.registrar("programado", f"Kit de publicación manual listo para {cuando:%d/%m %H:%M}")
    return {"programado_para_utc": cuando.astimezone(timezone.utc).isoformat(),
            "publicaciones": {n: {"manual": str(kit)} for n in config.plataformas_activas()}}


def programar(p: Proyecto, simulacro: bool = False) -> dict:
    if config.estudio()["proveedores"].get("publicacion") == "manual":
        return kit_manual(p) if not simulacro else {
            "programado_para_utc": fecha_programada(p).isoformat(),
            "publicaciones": {n: {"simulacro": "kit manual"} for n in config.plataformas_activas()}}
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
