"""Órdenes: cada instrucción del usuario es una orden que agrupa vídeos y recorre el ciclo.

    recibida → planificada → en_produccion → esperando_aprobacion → programada → medida → cerrada
"""
from __future__ import annotations

import json
from datetime import datetime
from pathlib import Path

from .config import SALIDA
from .proyecto import ESTADOS, Proyecto, _slug

DIR = SALIDA / "ordenes"

FASES = ["recibida", "planificada", "en_produccion", "esperando_aprobacion",
         "programada", "medida", "cerrada", "cancelada"]

# Qué toca hacer con un vídeo según su estado (lo usa el tablero y el orquestador)
SIGUIENTE = {
    "idea": "guionista escribe guion.json",
    "guion": "director-visual escribe storyboard.json (copywriter puede ir en paralelo)",
    "storyboard": "producir: voz + visuales + montaje",
    "voz": "producir: visuales + montaje",
    "visuales": "producir: montaje",
    "montaje": "copywriter-social escribe copys.json",
    "copys": "revisor-calidad revisa",
    "revisado": "👤 TÚ: aprobar o pedir cambios",
    "aprobado": "👤 TÚ: ordenar publicar (simulacro primero)",
    "programado": "👤 TÚ: subir con el kit (publicar/LEEME.md) → `publicado <id>`",
    "publicado": "analista: métricas y aprendizajes",
    "rechazado": "—",
}


class Orden:
    def __init__(self, ruta: Path):
        self.ruta = ruta
        self.d: dict = json.loads(ruta.read_text("utf-8")) if ruta.exists() else {}

    @classmethod
    def crear(cls, texto: str, tipo: str = "produccion") -> "Orden":
        DIR.mkdir(parents=True, exist_ok=True)
        ahora = datetime.now()
        base = f"{ahora:%Y%m%d-%H%M}-{_slug(texto)[:30]}"
        o = cls(DIR / f"{base}.json")
        o.d = {"id": base, "creada": ahora.isoformat(timespec="seconds"), "texto": texto,
               "tipo": tipo, "fase": "recibida", "proyectos": [], "historial": []}
        o.anotar("recibida", "Orden recibida")
        return o

    @classmethod
    def abrir(cls, ident: str) -> "Orden":
        candidatos = sorted(DIR.glob(f"{ident}*.json")) if DIR.exists() else []
        if not candidatos:
            raise FileNotFoundError(f"No existe la orden {ident}")
        return cls(candidatos[0])

    @classmethod
    def todas(cls, abiertas: bool = False) -> list["Orden"]:
        if not DIR.exists():
            return []
        os_ = [cls(r) for r in sorted(DIR.glob("*.json"))]
        return [o for o in os_ if not abiertas or o.fase not in ("cerrada", "cancelada")]

    @property
    def id(self) -> str:
        return self.d["id"]

    @property
    def fase(self) -> str:
        return self.d["fase"]

    def anotar(self, fase: str, nota: str, costo: float | None = None) -> None:
        if fase not in FASES:
            raise ValueError(f"Fase desconocida: {fase}. Opciones: {', '.join(FASES)}")
        self.d["fase"] = fase
        entrada = {"fecha": datetime.now().isoformat(timespec="seconds"), "fase": fase, "nota": nota}
        if costo is not None:
            entrada["costo_usd"] = costo
        self.d["historial"].append(entrada)
        self.guardar()

    def vincular(self, proyecto_id: str) -> None:
        if proyecto_id not in self.d["proyectos"]:
            self.d["proyectos"].append(proyecto_id)
        self.guardar()

    def guardar(self) -> None:
        self.ruta.write_text(json.dumps(self.d, ensure_ascii=False, indent=2), "utf-8")

    def proyectos(self) -> list[Proyecto]:
        ps = []
        for pid in self.d["proyectos"]:
            try:
                ps.append(Proyecto.abrir(pid))
            except FileNotFoundError:
                pass
        return ps

    def fase_sugerida(self) -> str:
        """Deduce la fase de la orden a partir del estado de sus vídeos."""
        ps = [p for p in self.proyectos() if p.estado != "rechazado"]
        if self.fase in ("cerrada", "cancelada") or not ps:
            return self.fase
        minimo = min(ESTADOS.index(p.estado) for p in ps)
        if minimo >= ESTADOS.index("publicado"):
            return "medida" if all((p.dir / "metricas.json").exists() for p in ps) else "programada"
        if minimo >= ESTADOS.index("programado"):
            return "programada"
        if minimo >= ESTADOS.index("revisado"):
            return "esperando_aprobacion"
        if minimo >= ESTADOS.index("guion"):
            return "en_produccion"
        return "planificada"

    def sincronizar(self) -> None:
        nueva = self.fase_sugerida()
        if nueva != self.fase:
            self.anotar(nueva, "Avance automático según el estado de los vídeos")
