"""Esquemas de datos que se pasan entre los agentes (salidas estructuradas)."""
from __future__ import annotations

from typing import Literal

from pydantic import BaseModel, Field


# ── Estratega ────────────────────────────────────────────────
class Idea(BaseModel):
    titulo: str
    pilar: str = Field(description="Uno de los pilares de contenido del kit de marca")
    gancho: str = Field(description="Primera frase del vídeo, debe atrapar en <2 s")
    angulo: str = Field(description="Qué hace único este vídeo y por qué alguien lo compartiría")
    fecha: str = Field(description="Fecha de publicación sugerida, formato YYYY-MM-DD")
    hora: str = Field(description="Hora sugerida HH:MM en la zona horaria configurada")


class PlanContenido(BaseModel):
    resumen_estrategia: str
    ideas: list[Idea]


# ── Guionista ────────────────────────────────────────────────
class Escena(BaseModel):
    numero: int
    narracion: str = Field(description="Texto exacto que dice la voz en off")
    texto_en_pantalla: str = Field(description="Texto corto superpuesto (máx. 6 palabras) o vacío")
    descripcion_visual: str = Field(description="Qué se ve en pantalla durante esta escena")
    duracion_s: float


class Guion(BaseModel):
    titulo: str
    gancho: str
    escenas: list[Escena]
    cta: str = Field(description="Llamada a la acción final")
    duracion_estimada_s: float
    tipo: Literal["dramatizada", "caso_real"] = Field(
        description="dramatizada = ficción (se marca como tal); caso_real = hechos publicados con fuente")
    fuentes: list[str] = Field(description="URLs de medios que respaldan un caso real; lista vacía si es dramatizada")


# ── Director visual ──────────────────────────────────────────
Movimiento = Literal["zoom_in", "zoom_out", "paneo_izquierda", "paneo_derecha", "estatico"]


class Plano(BaseModel):
    numero: int = Field(description="Número de escena al que corresponde")
    prompt: str = Field(description="Prompt en inglés para el generador de imagen/vídeo")
    prompt_negativo: str
    movimiento: Movimiento


class Storyboard(BaseModel):
    estilo_global: str
    planos: list[Plano]


# ── Copywriter ───────────────────────────────────────────────
class CopyRed(BaseModel):
    plataforma: str
    titulo: str = Field(description="Título (YouTube) o cadena vacía si la red no lo usa")
    texto: str
    hashtags: list[str]


class Copys(BaseModel):
    copys: list[CopyRed]


# ── Revisor ──────────────────────────────────────────────────
class Revision(BaseModel):
    aprobado: bool
    puntuacion: int = Field(description="Calidad global 1-10")
    problemas: list[str] = Field(description="Problemas que bloquean la publicación")
    sugerencias: list[str] = Field(description="Mejoras opcionales")
    requiere_etiqueta_ia: bool


# ── Analista ─────────────────────────────────────────────────
class Aprendizajes(BaseModel):
    que_funciona: list[str]
    que_no_funciona: list[str]
    recomendaciones_para_la_proxima_semana: list[str]
