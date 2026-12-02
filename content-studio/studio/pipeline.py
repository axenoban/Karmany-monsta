"""Orquestador: lleva cada proyecto por las etapas, reanudando donde se quedó."""
from __future__ import annotations

from . import config
from .etapas import copywriter, director, guionista, locutor, montador, revisor, visuales
from .modelos import Guion, Revision
from .proyecto import ESTADOS, Proyecto

# (estado que deja la etapa, función)
ETAPAS = [
    ("guion", guionista.escribir),
    ("storyboard", director.dirigir),
    ("voz", locutor.locutar),
    ("visuales", visuales.generar),
    ("montaje", montador.montar),
    ("copys", copywriter.escribir),
    ("revisado", revisor.revisar),
]


# Etapas que necesitan a Claude. Sin API key las hace el agente de Claude Code indicado.
AGENTE_SI_NO_HAY_API = {
    "guion": ("guionista", "guion.json"),
    "storyboard": ("director-visual", "storyboard.json"),
    "copys": ("copywriter-social", "copys.json"),
    "revisado": ("revisor-calidad", "revision.json"),
}


def _control_presupuesto(p: Proyecto) -> None:
    pres = config.estudio()["presupuesto"]
    costos = pres["costos_estimados_usd"]
    estimado = p.meta.get("costo_usd", 0.0)
    if (p.dir / "guion.json").exists():
        guion = p.cargar("guion.json", Guion)
        video = config.proveedor("video")[0] or config.proveedor("video_respaldo")[0] \
            if config.estudio()["proveedores"].get("video") else ""
        if not p.ya_paso("visuales") and config.proveedor("visuales")[0] != "marcador":
            estimado += costos["imagen"] * len(guion.escenas)
        if not p.ya_paso("visuales") and video:
            maximo = config.estudio().get("clips_ia_por_video")
            n = len(guion.escenas) if maximo is None else min(maximo, len(guion.escenas))
            estimado += costos["video_por_plano"].get(video, 0.0) * n
        if not p.ya_paso("voz") and config.proveedor("voz")[0] != "silencio":
            estimado += sum(len(e.narracion) for e in guion.escenas) / 1000 * costos["voz_por_1000_caracteres"]
    if estimado > pres["max_usd_por_video"]:
        raise RuntimeError(f"{p.id}: costo estimado ${estimado:.2f} supera el máximo "
                           f"${pres['max_usd_por_video']:.2f} (config/estudio.yaml)")


def producir(p: Proyecto) -> Proyecto:
    if p.estado == "rechazado":
        print(f"· {p.id}: rechazado, se omite (usa `rehacer`).")
        return p
    for estado, etapa in ETAPAS:
        if p.ya_paso(estado):
            continue
        _control_presupuesto(p)
        print(f"· {p.id}: {estado}…", flush=True)
        if estado == "copys" and (p.dir / "copys.json").exists():
            p.registrar("copys", "Copys entregados previamente")  # escritos por un agente/humano
            continue
        if estado in AGENTE_SI_NO_HAY_API and not config.llm_disponible():
            agente, archivo = AGENTE_SI_NO_HAY_API[estado]
            p.meta["esperando"] = f"{agente} → {archivo} + `entregar {p.id} {archivo.split('.')[0]}`"
            p.guardar_meta()
            print(f"  ⏸ {p.id}: esperando al agente {agente} ({archivo})")
            return p
        etapa(p)
        p.meta.pop("esperando", None)
        p.guardar_meta()
        if estado == "revisado" and not p.ya_paso("revisado"):
            rev = p.cargar("revision.json", Revision)
            print(f"  ✗ Bloqueado por el revisor:\n    - " + "\n    - ".join(rev.problemas))
            return p
    if not config.estudio()["produccion"]["aprobacion_humana"] and p.estado == "revisado":
        p.registrar("aprobado", "Aprobación automática (aprobacion_humana: false)")
    print(f"  ✓ {p.id}: {p.estado} (≈ ${p.meta.get('costo_usd', 0):.2f})")
    return p


def rehacer(p: Proyecto, desde: str = "guion", notas: str = "") -> Proyecto:
    """Vuelve atrás a una etapa. Por defecto reescribe el guion con las notas del revisor."""
    if desde not in [e for e, _ in ETAPAS]:
        raise ValueError(f"Etapa desconocida: {desde}")
    if not notas and (p.dir / "revision.json").exists():
        rev = p.cargar("revision.json", Revision)
        notas = "; ".join(rev.problemas + rev.sugerencias)
    anterior = ESTADOS[ESTADOS.index(desde) - 1]
    p.registrar(anterior, f"Rehacer desde {desde}")
    # borra artefactos derivados para regenerarlos
    if ESTADOS.index(desde) <= ESTADOS.index("visuales"):
        for f in (p.dir / "escenas").glob("plano_*"):
            f.unlink()
    if desde == "guion":
        guionista.escribir(p, notas=notas)
    return producir(p)
