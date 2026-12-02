"""Montador: imágenes + movimiento + voz + música + subtítulos → MP4 por formato."""
from __future__ import annotations

from pathlib import Path

from .. import config, medios
from ..modelos import Storyboard
from ..proyecto import Proyecto
from .locutor import PAUSA_ENTRE_ESCENAS, PAUSA_FINAL

FPS = 30


def _encuadre(entrada: Path, w: int, h: int, salida: Path) -> None:
    """Fondo desenfocado + imagen completa centrada: funciona para 9:16, 1:1 y 16:9."""
    medios.ejecutar([
        "-i", str(entrada), "-filter_complex",
        f"[0]scale={w}:{h}:force_original_aspect_ratio=increase,crop={w}:{h},boxblur=30:2,eq=brightness=-0.08[bg];"
        f"[0]scale={w}:{h}:force_original_aspect_ratio=decrease[fg];"
        f"[bg][fg]overlay=(W-w)/2:(H-h)/2",
        "-frames:v", "1", str(salida),
    ])


def _movimiento(tipo: str, frames: int) -> tuple[str, str, str]:
    paso = 0.15 / max(frames, 1)
    centro_x, centro_y = "iw/2-(iw/zoom/2)", "ih/2-(ih/zoom/2)"
    return {
        "zoom_in": (f"1+{paso}*on", centro_x, centro_y),
        "zoom_out": (f"1.15-{paso}*on", centro_x, centro_y),
        "paneo_izquierda": ("1.12", f"(iw-iw/zoom)*(1-on/{frames})", centro_y),
        "paneo_derecha": ("1.12", f"(iw-iw/zoom)*on/{frames}", centro_y),
        "estatico": ("1.0", centro_x, centro_y),
    }.get(tipo, (f"1+{paso}*on", centro_x, centro_y))


def _clip(p: Proyecto, numero: int, movimiento: str, dur: float, w: int, h: int, fmt: str) -> Path:
    salida = p.ruta("tmp", fmt, f"clip_{numero:02d}.mp4")
    video_ia = p.dir / "escenas" / f"plano_{numero:02d}.mp4"
    if video_ia.exists():  # el generador entregó vídeo: solo se reencuadra y recorta
        medios.ejecutar([
            "-stream_loop", "-1", "-i", str(video_ia), "-t", f"{dur:.3f}", "-an",
            "-vf", f"scale={w}:{h}:force_original_aspect_ratio=increase,crop={w}:{h},fps={FPS},format=yuv420p",
            "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", str(salida),
        ])
        return salida

    marco = p.ruta("tmp", fmt, f"marco_{numero:02d}.png")
    _encuadre(p.dir / "escenas" / f"plano_{numero:02d}.png", w, h, marco)
    frames = max(int(dur * FPS), 1)
    z, x, y = _movimiento(movimiento, frames)
    medios.ejecutar([
        "-i", str(marco),
        "-vf", f"scale={w * 2}:{h * 2},zoompan=z='{z}':x='{x}':y='{y}':d={frames}:s={w}x{h}:fps={FPS},format=yuv420p",
        "-frames:v", str(frames), "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", str(salida),
    ])
    return salida


def _ass_t(seg: float) -> str:
    h, r = divmod(seg, 3600)
    m, s = divmod(r, 60)
    return f"{int(h)}:{int(m):02d}:{s:05.2f}"


def _limpiar(t: str) -> str:
    return t.replace("{", "(").replace("}", ")").replace("\n", " ").strip()


def _subtitulos(tiempos: dict, w: int, h: int, destino: Path) -> None:
    ev = config.marca()["estilo_visual"]
    fuente, color, borde = ev["fuente_subtitulos"], ev["color_subtitulos"], ev["borde_subtitulos"]
    base = min(w, h)
    lineas = [
        "[Script Info]", "ScriptType: v4.00+", f"PlayResX: {w}", f"PlayResY: {h}", "",
        "[V4+ Styles]",
        "Format: Name, Fontname, Fontsize, PrimaryColour, OutlineColour, BackColour, Bold, "
        "BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV",
        f"Style: Sub,{fuente},{int(base * 0.075)},{color},{borde},&H64000000,1,1,{int(base * 0.008)},2,2,60,60,{int(h * 0.22)}",
        f"Style: Titular,{fuente},{int(base * 0.065)},&H0041A5F2,{borde},&H64000000,1,1,{int(base * 0.007)},2,8,60,60,{int(h * 0.10)}",
        "", "[Events]", "Format: Layer, Start, End, Style, Text",
    ]
    ultima = tiempos["escenas"][-1]["numero"] if tiempos["escenas"] else None
    for esc in tiempos["escenas"]:
        ini, fin = esc["inicio"], esc["fin"]
        silencio = PAUSA_FINAL if esc["numero"] == ultima else PAUSA_ENTRE_ESCENAS
        if esc.get("texto_en_pantalla"):
            lineas.append(f"Dialogue: 1,{_ass_t(ini)},{_ass_t(fin)},Titular,{_limpiar(esc['texto_en_pantalla']).upper()}")
        # trozos de ~3 palabras, repartidos según su longitud (lectura cómoda en móvil)
        palabras = esc["narracion"].split()
        trozos = [" ".join(palabras[i:i + 3]) for i in range(0, len(palabras), 3)] or [""]
        total = sum(len(t) for t in trozos) or 1
        util = max(fin - ini - silencio, 0.1)  # la pausa final de la escena queda sin texto
        t = ini
        for trozo in trozos:
            d = util * len(trozo) / total
            lineas.append(f"Dialogue: 0,{_ass_t(t)},{_ass_t(t + d)},Sub,{_limpiar(trozo)}")
            t += d
    destino.write_text("\n".join(lineas) + "\n", "utf-8")


def montar(p: Proyecto) -> list[Path]:
    medios.requerir_ffmpeg()
    sb = p.cargar("storyboard.json", Storyboard)
    movs = {pl.numero: pl.movimiento for pl in sb.planos}
    tiempos = p.cargar_dict("tiempos.json")
    prod = config.estudio()["produccion"]
    formatos = config.plataformas()["formatos"]
    salidas = []

    for fmt in sorted(config.formatos_necesarios()):
        w, h = formatos[fmt]["ancho"], formatos[fmt]["alto"]
        clips = [_clip(p, e["numero"], movs.get(e["numero"], "zoom_in"), e["fin"] - e["inicio"], w, h, fmt)
                 for e in tiempos["escenas"]]
        lista = p.ruta("tmp", fmt, "clips.txt")
        lista.write_text("".join(f"file '{c.resolve()}'\n" for c in clips), "utf-8")
        mudo = p.ruta("tmp", fmt, "mudo.mp4")
        medios.ejecutar(["-f", "concat", "-safe", "0", "-i", str(lista), "-c", "copy", str(mudo)])

        ass = p.ruta(f"subtitulos_{fmt}.ass")
        _subtitulos(tiempos, w, h, ass)
        final = p.ruta(f"video_{fmt}.mp4")
        entradas = ["-i", str(mudo), "-i", str(p.dir / "voz.mp3")]
        musica = prod.get("musica_fondo")
        if musica and Path(musica).exists():
            entradas += ["-stream_loop", "-1", "-i", musica]
            audio = (f"[2:a]volume={prod.get('volumen_musica', 0.12)}[m];"
                     f"[1:a][m]amix=inputs=2:duration=first:dropout_transition=2[a]")
        else:
            audio = "[1:a]anull[a]"
        medios.ejecutar([
            *entradas, "-filter_complex", f"[0:v]ass='{ass}'[v];{audio}",
            "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-preset", "medium", "-crf", "20",
            "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(final),
        ])
        salidas.append(final)

    # portada (miniatura) a partir del primer segundo del vídeo principal
    principal = salidas[0]
    medios.ejecutar(["-ss", "0.8", "-i", str(principal), "-frames:v", "1", str(p.ruta("portada.jpg"))])
    p.registrar("montaje", "Vídeos: " + ", ".join(s.name for s in salidas))
    return salidas
