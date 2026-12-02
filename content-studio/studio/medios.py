"""Utilidades de ffmpeg/ffprobe."""
from __future__ import annotations

import shutil
import subprocess
from pathlib import Path


def requerir_ffmpeg() -> None:
    for b in ("ffmpeg", "ffprobe"):
        if not shutil.which(b):
            raise RuntimeError(f"No se encontró {b}. Instálalo (p. ej. `sudo apt install ffmpeg`).")


def ejecutar(args: list[str]) -> None:
    r = subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", *args],
                       capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(f"ffmpeg falló:\n{r.stderr[-2000:]}")


def duracion(ruta: Path) -> float:
    r = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(ruta)],
        capture_output=True, text=True, check=True,
    )
    return float(r.stdout.strip())


def silencio(ruta: Path, segundos: float) -> None:
    ejecutar(["-f", "lavfi", "-i", "anullsrc=r=44100:cl=mono", "-t", f"{segundos:.2f}",
              "-c:a", "libmp3lame", "-q:a", "4", str(ruta)])


def concatenar_audio(partes: list[Path], destino: Path) -> None:
    lista = destino.with_suffix(".txt")
    lista.write_text("".join(f"file '{p.resolve()}'\n" for p in partes), "utf-8")
    ejecutar(["-f", "concat", "-safe", "0", "-i", str(lista), "-c:a", "libmp3lame", "-q:a", "2", str(destino)])
    lista.unlink()
