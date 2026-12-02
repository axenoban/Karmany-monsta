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


def marca_como_texto() -> str:
    """Kit de marca serializado para los prompts de sistema."""
    return yaml.safe_dump(marca(), allow_unicode=True, sort_keys=False)
