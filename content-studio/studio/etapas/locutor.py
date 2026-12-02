"""Locutor: voz en off por escena + mapa de tiempos para sincronizar todo."""
from __future__ import annotations

import requests

from .. import config, medios
from ..modelos import Guion
from ..proyecto import Proyecto

PALABRAS_POR_SEGUNDO = 2.6
PAUSA_ENTRE_ESCENAS = 0.25
PAUSA_FINAL = 1.2


def _elevenlabs(texto: str, destino) -> None:
    ajustes = config.estudio()["elevenlabs"]
    if not ajustes.get("voice_id"):
        raise RuntimeError("Elige una voz: elevenlabs.voice_id en config/estudio.yaml")
    r = requests.post(
        f"https://api.elevenlabs.io/v1/text-to-speech/{ajustes['voice_id']}",
        headers={"xi-api-key": config.secreto("ELEVENLABS_API_KEY"), "accept": "audio/mpeg"},
        json={"text": texto, "model_id": ajustes["modelo"]},
        timeout=120,
    )
    r.raise_for_status()
    destino.write_bytes(r.content)


def locutar(p: Proyecto) -> list[dict]:
    medios.requerir_ffmpeg()
    guion = p.cargar("guion.json", Guion)
    proveedor, degradado = config.proveedor("voz")
    if degradado:
        print("  ! Sin clave de voz: voz muda con la duración estimada (modo borrador)")
    tarifa = config.estudio()["presupuesto"]["costos_estimados_usd"]["voz_por_1000_caracteres"]

    partes, tiempos, t, caracteres = [], [], 0.0, 0
    for esc in guion.escenas:
        mp3 = p.ruta("audio", f"escena_{esc.numero:02d}.mp3")
        if proveedor == "elevenlabs":
            _elevenlabs(esc.narracion, mp3)
            caracteres += len(esc.narracion)
        else:  # "silencio": duración estimada, útil para probar el montaje gratis
            medios.silencio(mp3, max(len(esc.narracion.split()) / PALABRAS_POR_SEGUNDO, 1.5))
        ultima = esc.numero == guion.escenas[-1].numero
        silencio_tras = PAUSA_FINAL if ultima else PAUSA_ENTRE_ESCENAS  # respiro final antes del corte
        pausa = p.ruta("audio", f"pausa_{esc.numero:02d}.mp3")
        medios.silencio(pausa, silencio_tras)

        dur = medios.duracion(mp3) + silencio_tras
        tiempos.append({"numero": esc.numero, "inicio": round(t, 3), "fin": round(t + dur, 3),
                        "narracion": esc.narracion, "texto_en_pantalla": esc.texto_en_pantalla})
        t += dur
        partes += [mp3, pausa]

    medios.concatenar_audio(partes, p.ruta("voz.mp3"))
    p.guardar("tiempos.json", {"duracion_total": round(t, 3), "escenas": tiempos})
    p.registrar("voz", f"Voz ({proveedor}) de {t:.1f}s", costo=caracteres / 1000 * tarifa)
    return tiempos
