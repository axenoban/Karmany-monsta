"""Cada vídeo es una carpeta en salida/<id>/ con su estado y artefactos."""
from __future__ import annotations

import json
import re
import unicodedata
from datetime import datetime
from pathlib import Path
from typing import TypeVar

from pydantic import BaseModel

from .config import SALIDA

T = TypeVar("T", bound=BaseModel)

# Orden del flujo. Cada etapa avanza el estado al siguiente.
ESTADOS = [
    "idea",
    "guion",
    "storyboard",
    "voz",
    "visuales",
    "montaje",
    "copys",
    "revisado",     # el revisor IA lo aprobó
    "aprobado",     # un humano lo aprobó
    "programado",   # enviado a la API con fecha
    "publicado",
    "rechazado",
]


def _slug(texto: str) -> str:
    t = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "-", t.lower()).strip("-")[:40]


class Proyecto:
    def __init__(self, carpeta: Path):
        self.dir = carpeta
        self.meta_path = carpeta / "proyecto.json"
        self.meta: dict = json.loads(self.meta_path.read_text("utf-8")) if self.meta_path.exists() else {}

    # ── creación y búsqueda ──
    @classmethod
    def crear(cls, idea: BaseModel) -> "Proyecto":
        d = idea.model_dump()
        fecha = d.get("fecha") or datetime.now().strftime("%Y-%m-%d")
        ident = f"{fecha}_{_slug(d['titulo'])}"
        p = cls(SALIDA / ident)
        p.dir.mkdir(parents=True, exist_ok=True)
        p.meta = {"id": ident, "estado": "idea", "idea": d, "historial": [], "costo_usd": 0.0}
        p.registrar("idea", "Proyecto creado")
        return p

    @classmethod
    def abrir(cls, ident: str) -> "Proyecto":
        carpeta = SALIDA / ident
        if not (carpeta / "proyecto.json").exists():
            raise FileNotFoundError(f"No existe el proyecto {ident}")
        return cls(carpeta)

    @classmethod
    def todos(cls, estado: str | None = None) -> list["Proyecto"]:
        if not SALIDA.exists():
            return []
        ps = [cls(c) for c in sorted(SALIDA.iterdir()) if (c / "proyecto.json").exists()]
        return [p for p in ps if estado is None or p.estado == estado]

    # ── estado ──
    @property
    def id(self) -> str:
        return self.meta["id"]

    @property
    def estado(self) -> str:
        return self.meta["estado"]

    def ya_paso(self, estado: str) -> bool:
        if self.estado == "rechazado":
            return False
        return ESTADOS.index(self.estado) >= ESTADOS.index(estado)

    def registrar(self, estado: str, nota: str, costo: float = 0.0) -> None:
        self.meta["estado"] = estado
        self.meta.pop("esperando", None)  # cualquier avance resuelve la espera anterior
        self.meta["costo_usd"] = round(self.meta.get("costo_usd", 0.0) + costo, 4)
        self.meta.setdefault("historial", []).append(
            {"fecha": datetime.now().isoformat(timespec="seconds"), "estado": estado, "nota": nota}
        )
        self.guardar_meta()

    def guardar_meta(self) -> None:
        self.meta_path.write_text(json.dumps(self.meta, ensure_ascii=False, indent=2), "utf-8")

    # ── artefactos ──
    def guardar(self, nombre: str, obj: BaseModel | dict) -> None:
        data = obj.model_dump() if isinstance(obj, BaseModel) else obj
        (self.dir / nombre).write_text(json.dumps(data, ensure_ascii=False, indent=2), "utf-8")

    def cargar(self, nombre: str, esquema: type[T]) -> T:
        return esquema.model_validate_json((self.dir / nombre).read_text("utf-8"))

    def cargar_dict(self, nombre: str) -> dict:
        return json.loads((self.dir / nombre).read_text("utf-8"))

    def ruta(self, *partes: str) -> Path:
        r = self.dir.joinpath(*partes)
        r.parent.mkdir(parents=True, exist_ok=True)
        return r
