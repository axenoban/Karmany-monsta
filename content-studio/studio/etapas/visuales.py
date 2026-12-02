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
    if r.status_code in (401, 403):
        detalle = r.json().get("detail", r.text) if r.content else r.status_code
        raise RuntimeError(f"fal rechazó la petición: {detalle}"
                           + (" → recarga saldo en https://fal.ai/dashboard/billing" if "balance" in str(detalle) else ""))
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
    if not ajustes.get("modelo_video"):
        raise RuntimeError("Configura fal.modelo_video en config/estudio.yaml")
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


RUNWAY = "https://api.dev.runwayml.com/v1"


def _runway_video(prompt: str, imagen, destino) -> None:
    """Runway API (image-to-video). Con la misma clave: Gen-4.5, Gen-4 Turbo, Veo 3.1, Kling..."""
    ajustes = config.estudio()["runway"]
    h = {"Authorization": f"Bearer {config.secreto('RUNWAYML_API_SECRET')}",
         "X-Runway-Version": "2024-11-06"}
    # JPEG para respetar el límite de 5 MB de los data URI
    jpg = imagen.with_suffix(".runway.jpg")
    medios.ejecutar(["-i", str(imagen), "-q:v", "3", str(jpg)])
    datos = "data:image/jpeg;base64," + base64.b64encode(jpg.read_bytes()).decode()
    jpg.unlink()
    cuerpo = {"model": ajustes["modelo"], "promptImage": datos, "promptText": prompt[:1000],
              "ratio": ajustes.get("ratio", "720:1280"), "duration": ajustes.get("duracion", 5)}
    r = requests.post(f"{RUNWAY}/image_to_video", headers=h, json=cuerpo, timeout=60)
    if not r.ok:
        raise RuntimeError(f"Runway rechazó la petición ({r.status_code}): {r.text[:500]}")
    tarea = r.json()["id"]
    for _ in range(360):  # hasta ~30 min; la doc pide no consultar más de 1 vez cada 5 s
        time.sleep(5)
        t = requests.get(f"{RUNWAY}/tasks/{tarea}", headers=h, timeout=30).json()
        if t["status"] == "SUCCEEDED":
            destino.write_bytes(requests.get(t["output"][0], timeout=300).content)
            return
        if t["status"] in ("FAILED", "CANCELLED"):
            raise RuntimeError(f"Runway falló ({t.get('failureCode')}): {t.get('failure')}")
    raise TimeoutError(f"Runway no terminó la tarea {tarea}")


def _video(proveedor: str, prompt: str, imagen, destino) -> None:
    if proveedor == "fal":
        _fal_video(prompt, imagen, destino)
    elif proveedor == "runway":
        _runway_video(prompt, imagen, destino)
    else:
        raise ValueError(f"Proveedor de vídeo desconocido: {proveedor}")


class _UsarRelleno(Exception):
    pass


def _planos_con_clip(numeros: list[int], maximo) -> set[int]:
    """Estilo mixto: clip IA en el gancho (plano 1) y en planos repartidos; el resto, imagen animada."""
    if maximo is None or maximo >= len(numeros):
        return set(numeros)
    if maximo <= 0:
        return set()
    if maximo == 1:
        return {numeros[0]}
    paso = (len(numeros) - 1) / (maximo - 1)
    return {numeros[round(i * paso)] for i in range(maximo)}


def generar(p: Proyecto) -> None:
    sb = p.cargar("storyboard.json", Storyboard)
    est = config.estudio()
    proveedor, deg = config.proveedor("visuales")
    video_prov, deg_v = config.proveedor("video")
    respaldo, _ = config.proveedor("video_respaldo")
    if deg:
        print("  ! Sin clave del generador de imágenes: placeholders (modo borrador)")
    if deg_v and not video_prov and respaldo:  # el principal no tiene clave pero el respaldo sí
        video_prov = respaldo
    if deg_v and not video_prov:
        print("  ! Sin clave de vídeo IA: se animarán las imágenes con ffmpeg")
    costos = est["presupuesto"]["costos_estimados_usd"]
    tarifa = costos["imagen"]
    escenas = {e["numero"]: e for e in p.cargar_dict("guion.json")["escenas"]}
    con_clip = _planos_con_clip([pl.numero for pl in sb.planos], est.get("clips_ia_por_video"))
    rellenos: set[int] = set(p.meta.get("planos_relleno", []))
    sin_saldo = False
    costo = 0.0
    for plano in sb.planos:
        destino = p.ruta("escenas", f"plano_{plano.numero:02d}.png")
        prompt = f"{plano.prompt}, {sb.estilo_global}"
        descripcion = escenas.get(plano.numero, {}).get("descripcion_visual", plano.prompt)
        es_relleno = plano.numero in rellenos
        # se genera si no existe, o si era un relleno y ahora hay proveedor real con saldo
        if not destino.exists() or (es_relleno and proveedor != "marcador" and not sin_saldo):
            try:
                if proveedor == "scenario":
                    _scenario(prompt, plano.prompt_negativo, destino)
                    costo += tarifa
                elif proveedor == "fal":
                    _fal_imagen(prompt, plano.prompt_negativo, destino)
                    costo += tarifa
                else:
                    raise _UsarRelleno()
                rellenos.discard(plano.numero)
            except (_UsarRelleno, RuntimeError) as e:
                if isinstance(e, RuntimeError):
                    if "balance" not in str(e) and "saldo" not in str(e):
                        raise
                    if not sin_saldo:
                        print(f"  ! {e}\n  ! Uso imágenes de relleno; se reemplazarán al recargar saldo.")
                    sin_saldo = True
                if not destino.exists() or not es_relleno:
                    _marcador(plano.numero, descripcion, destino)
                if proveedor != "marcador":
                    rellenos.add(plano.numero)
        clip = destino.with_suffix(".mp4")
        if plano.numero in rellenos or sin_saldo:
            continue  # no se anima un relleno ni se gasta en vídeo sin saldo
        if video_prov and plano.numero in con_clip and not clip.exists():
            try:
                _video(video_prov, plano.prompt, destino, clip)
                costo += costos["video_por_plano"].get(video_prov, 0.0)
            except Exception as e:
                if not respaldo or respaldo == video_prov:
                    raise
                print(f"  ! {video_prov} falló en el plano {plano.numero} ({e}); uso {respaldo}")
                _video(respaldo, plano.prompt, destino, clip)
                costo += costos["video_por_plano"].get(respaldo, 0.0)
    p.meta["planos_relleno"] = sorted(rellenos)
    extra = f" + vídeo {video_prov}" if video_prov else ""
    nota = f" — {len(rellenos)} de relleno (sin saldo)" if rellenos else ""
    p.registrar("visuales", f"{len(sb.planos)} planos ({proveedor}{extra}){nota}", costo=costo)
