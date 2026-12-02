"""Cliente de Claude con salidas estructuradas y respaldo ante rechazos."""
from __future__ import annotations

import base64
from pathlib import Path
from typing import TypeVar

import anthropic
from pydantic import BaseModel

from . import config

T = TypeVar("T", bound=BaseModel)

_cliente: anthropic.Anthropic | None = None


def _cli() -> anthropic.Anthropic:
    global _cliente
    if _cliente is None:
        _cliente = anthropic.Anthropic()  # usa ANTHROPIC_API_KEY o el perfil de `ant auth login`
    return _cliente


def generar(rol: str, instrucciones: str, esquema: type[T], imagenes: list[Path] | None = None) -> T:
    """Llama a Claude con el kit de marca como contexto y devuelve un objeto validado.

    `imagenes`: fotogramas JPEG/PNG opcionales (p. ej. para que el revisor vea el vídeo).
    """
    contenido: list[dict] = []
    for img in imagenes or []:
        tipo = "image/png" if img.suffix.lower() == ".png" else "image/jpeg"
        contenido.append({"type": "image", "source": {
            "type": "base64", "media_type": tipo, "data": base64.b64encode(img.read_bytes()).decode()}})
    contenido.append({"type": "text", "text": instrucciones})

    ajustes = config.estudio()["modelos"]
    sistema = [
        {"type": "text", "text": rol},
        {
            "type": "text",
            "text": "KIT DE MARCA (respétalo siempre):\n" + config.marca_como_texto(),
            # el kit de marca es estable entre llamadas → se cachea
            "cache_control": {"type": "ephemeral"},
        },
    ]
    respuesta = _cli().beta.messages.parse(
        model=ajustes["principal"],
        max_tokens=16000,
        betas=["server-side-fallback-2026-07-01"],
        fallbacks="default",  # si el modelo rechaza, el servidor reintenta con otro adecuado
        output_config={"effort": ajustes.get("esfuerzo", "high")},
        system=sistema,
        messages=[{"role": "user", "content": contenido}],
        output_format=esquema,
    )
    if respuesta.stop_reason == "refusal":
        raise RuntimeError("Claude rechazó la petición; revisa el tema o el kit de marca.")
    if respuesta.stop_reason == "max_tokens" or respuesta.parsed_output is None:
        raise RuntimeError("Respuesta incompleta del modelo; vuelve a intentarlo.")
    return respuesta.parsed_output
