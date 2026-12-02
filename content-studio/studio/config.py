"""Carga de configuración (YAML + variables de entorno)."""
from __future__ import annotations

import os
from functools import lru_cache
from pathlib import Path

import yaml

RAIZ = Path(__file__).resolve().parent.parent
CONFIG = RAIZ / "config"
SALIDA = RAIZ / "salida"

try:  # .env opcional
    from dotenv import load_dotenv

    load_dotenv(RAIZ / ".env")
except ImportError:  # pragma: no cover
    pass


def _leer(nombre: str) -> dict:
    with open(CONFIG / nombre, encoding="utf-8") as f:
        return yaml.safe_load(f) or {}


@lru_cache
def marca() -> dict:
    return _leer("marca.yaml")


@lru_cache
def plataformas() -> dict:
    return _leer("plataformas.yaml")


@lru_cache
def estudio() -> dict:
    return _leer("estudio.yaml")


def plataformas_activas() -> dict:
    return {k: v for k, v in plataformas()["plataformas"].items() if v.get("activa")}


def formatos_necesarios() -> set[str]:
    return {p["formato"] for p in plataformas_activas().values()}


def secreto(nombre: str) -> str:
    valor = os.environ.get(nombre, "").strip()
    if not valor:
        raise RuntimeError(
            f"Falta la variable {nombre}. Añádela a content-studio/.env "
            f"(ver .env.example) o cambia el proveedor en config/estudio.yaml."
        )
    return valor


# ── Modo borrador: el ciclo funciona aunque falten claves ─────────────────
# Para cada etapa: proveedor → variable que necesita, y a qué se degrada si falta.
REQUISITOS = {
    "voz": {"claves": {"elevenlabs": "ELEVENLABS_API_KEY"}, "degradado": "silencio"},
    "visuales": {"claves": {"fal": "FAL_KEY", "scenario": "SCENARIO_API_KEY"}, "degradado": "marcador"},
    "video": {"claves": {"fal": "FAL_KEY", "runway": "RUNWAYML_API_SECRET"}, "degradado": ""},
    "video_respaldo": {"claves": {"fal": "FAL_KEY", "runway": "RUNWAYML_API_SECRET"}, "degradado": ""},
    "publicacion": {"claves": {"ayrshare": "AYRSHARE_API_KEY"}, "degradado": "simulacro"},  # "manual" no necesita clave
}


def tiene(variable: str) -> bool:
    return bool(os.environ.get(variable, "").strip())


def llm_disponible() -> bool:
    """¿Puede el pipeline llamar a Claude por API? Si no, los agentes de Claude Code hacen ese trabajo."""
    return tiene("ANTHROPIC_API_KEY") or tiene("ANTHROPIC_AUTH_TOKEN")


def proveedor(etapa: str) -> tuple[str, bool]:
    """Proveedor que se usará realmente y si está degradado por falta de clave."""
    configurado = estudio()["proveedores"].get(etapa) or ""
    req = REQUISITOS.get(etapa)
    if not req or configurado not in req["claves"]:
        return configurado, False
    if tiene(req["claves"][configurado]):
        return configurado, False
    return req["degradado"], True


def pendientes() -> list[str]:
    """Configuraciones que faltan para pasar de modo borrador a producción real."""
    faltan = []
    if not llm_disponible():
        faltan.append("ANTHROPIC_API_KEY — solo para el modo automático (en Claude Code lo hacen los agentes)")
    for etapa, req in REQUISITOS.items():
        if etapa == "video_respaldo" and not estudio()["proveedores"].get("video"):
            continue  # sin vídeo IA activado, el respaldo no hace falta todavía
        configurado = estudio()["proveedores"].get(etapa) or ""
        var = req["claves"].get(configurado)
        if var and not tiene(var):
            faltan.append(f"{var} — {etapa} ({configurado}); mientras tanto: {req['degradado'] or 'sin clips IA'}")
    if estudio()["proveedores"].get("visuales") == "scenario" and not estudio()["scenario"].get("model_id"):
        faltan.append("scenario.model_id en config/estudio.yaml")
    if estudio()["proveedores"].get("video") == "fal" and not estudio()["fal"].get("modelo_video"):
        faltan.append("fal.modelo_video en config/estudio.yaml (lo elige el generador-visual-ia)")
    return list(dict.fromkeys(faltan))


def marca_como_texto() -> str:
    """Kit de marca serializado para los prompts de sistema."""
    return yaml.safe_dump(marca(), allow_unicode=True, sort_keys=False)
