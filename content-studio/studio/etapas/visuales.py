"""Generador visual: una imagen por plano del storyboard.

Proveedores:
- scenario: API de Scenario (modelos entrenados con tu propio estilo).
- marcador: placeholders locales con ffmpeg (gratis, para probar el flujo).

Para usar un generador de VÍDEO (Runway, Kling, Veo, Luma...) añade aquí una función
que reciba el plano y guarde `escenas/plano_XX.mp4`; el montador usa el .mp4 si existe.
"""
from __future__ import annotations

import base64
import textwrap
import time

import requests

from .. import config, medios
from ..modelos import Storyboard
from ..proyecto import Proyecto

SCENARIO = "https://api.cloud.scenario.com/v1"
ANCHO, ALTO = 768, 1344  # 9:16; el montador reencuadra para otros formatos


def _scenario_headers() -> dict:
    clave = config.secreto("SCENARIO_API_KEY")  # formato "api_key:api_secret"
    return {"Authorization": "Basic " + base64.b64encode(clave.encode()).decode()}


def _scenario(prompt: str, negativo: str, destino) -> None:
    ajustes = config.estudio()["scenario"]
    if not ajustes.get("model_id"):
        raise RuntimeError("Configura scenario.model_id en config/estudio.yaml")
    h = _scenario_headers()
    r = requests.post(f"{SCENARIO}/generate/txt2img", headers=h, timeout=60, json={
        "modelId": ajustes["model_id"], "prompt": prompt, "negativePrompt": negativo,
        "numSamples": 1, "width": ANCHO, "height": ALTO,
        "numInferenceSteps": ajustes.get("num_inference_steps", 30),
    })
    r.raise_for_status()
    job_id = r.json()["job"]["jobId"]

    for _ in range(120):  # hasta ~6 minutos
        time.sleep(3)
        job = requests.get(f"{SCENARIO}/jobs/{job_id}", headers=h, timeout=30).json()["job"]
        if job["status"] == "success":
            asset_id = job["metadata"]["assetIds"][0]
            url = requests.get(f"{SCENARIO}/assets/{asset_id}", headers=h, timeout=30).json()["asset"]["url"]
            destino.write_bytes(requests.get(url, timeout=120).content)
            return
        if job["status"] in ("failure", "canceled"):
            raise RuntimeError(f"Scenario falló en el job {job_id}: {job.get('statusMessage', '')}")
    raise TimeoutError(f"Scenario no terminó el job {job_id}")


FAL_QUEUE = "https://queue.fal.run"


def _fal(modelo: str, entrada: dict, max_espera_s: int = 900) -> dict:
    """Cola REST de fal.ai: enviar → consultar estado → leer resultado."""
    h = {"Authorization": f"Key {config.secreto('FAL_KEY')}"}
    r = requests.post(f"{FAL_QUEUE}/{modelo}", headers=h, json=entrada, timeout=60)
    r.raise_for_status()
    envio = r.json()
    inicio = time.time()
    while time.time() - inicio < max_espera_s:
        time.sleep(4)
        estado = requests.get(envio["status_url"], headers=h, timeout=30).json()
        if estado.get("status") == "COMPLETED":
            if estado.get("error"):
                raise RuntimeError(f"fal ({modelo}) falló: {estado['error']}")
            return requests.get(envio["response_url"], headers=h, timeout=60).json()
    raise TimeoutError(f"fal ({modelo}) no terminó en {max_espera_s}s")


def _fal_imagen(prompt: str, negativo: str, destino) -> None:
    ajustes = config.estudio()["fal"]
    entrada = {"prompt": prompt, "image_size": ajustes.get("tamano_imagen", "portrait_16_9")}
    if negativo and ajustes.get("usa_prompt_negativo", False):
        entrada["negative_prompt"] = negativo
    res = _fal(ajustes["modelo_imagen"], entrada)
    destino.write_bytes(requests.get(res["images"][0]["url"], timeout=120).content)


def _fal_video(prompt: str, imagen, destino) -> None:
    """Anima la imagen ya generada (image-to-video) para que el estilo sea coherente."""
    ajustes = config.estudio()["fal"]
    datos = "data:image/png;base64," + base64.b64encode(imagen.read_bytes()).decode()
    entrada = {"prompt": prompt, "image_url": datos, **ajustes.get("parametros_video", {})}
    res = _fal(ajustes["modelo_video"], entrada, max_espera_s=1800)
    destino.write_bytes(requests.get(res["video"]["url"], timeout=300).content)


def _marcador(numero: int, descripcion: str, destino) -> None:
    paleta = config.marca()["estilo_visual"]["paleta"]
    c1, c2 = paleta[numero % len(paleta)], paleta[(numero + 1) % len(paleta)]
    texto = textwrap.fill(f"PLANO {numero}\n\n{descripcion}", 28).replace("'", "’").replace(":", "\\:")
    txt = destino.with_suffix(".txt")
    txt.write_text(texto, "utf-8")
    medios.ejecutar([
        "-f", "lavfi", "-i", f"gradients=s={ANCHO}x{ALTO}:c0={c1}:c1={c2}:d=1",
        "-vf", f"drawtext=textfile='{txt}':font='DejaVu Sans':fontcolor=white:fontsize=34:"
               f"x=(w-text_w)/2:y=(h-text_h)/2:line_spacing=10:box=1:boxcolor=black@0.35:boxborderw=24",
        "-frames:v", "1", str(destino),
    ])
    txt.unlink()


def generar(p: Proyecto) -> None:
    sb = p.cargar("storyboard.json", Storyboard)
    proveedor = config.estudio()["proveedores"]["visuales"]
    tarifa = config.estudio()["presupuesto"]["costos_estimados_usd"]["imagen"]
    escenas = {e["numero"]: e for e in p.cargar_dict("guion.json")["escenas"]}
    fal_cfg = config.estudio().get("fal", {})
    animar = proveedor == "fal" and fal_cfg.get("animar_con_video") and fal_cfg.get("modelo_video")
    tarifa_video = config.estudio()["presupuesto"]["costos_estimados_usd"].get("video_por_plano", 0.0)
    costo = 0.0
    for plano in sb.planos:
        destino = p.ruta("escenas", f"plano_{plano.numero:02d}.png")
        prompt = f"{plano.prompt}, {sb.estilo_global}"
        if not destino.exists():  # permite reanudar sin pagar dos veces
            if proveedor == "scenario":
                _scenario(prompt, plano.prompt_negativo, destino)
                costo += tarifa
            elif proveedor == "fal":
                _fal_imagen(prompt, plano.prompt_negativo, destino)
                costo += tarifa
            else:
                _marcador(plano.numero, escenas.get(plano.numero, {}).get("descripcion_visual", plano.prompt), destino)
        clip = destino.with_suffix(".mp4")
        if animar and not clip.exists():
            _fal_video(plano.prompt, destino, clip)
            costo += tarifa_video
    p.registrar("visuales", f"{len(sb.planos)} planos ({proveedor}{' + vídeo' if animar else ''})", costo=costo)
