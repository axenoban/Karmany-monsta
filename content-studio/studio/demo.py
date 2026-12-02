"""Demo sin APIs ni costos: comprueba que el montaje funciona en tu máquina."""
from __future__ import annotations

from datetime import date, timedelta

from . import config
from .etapas import locutor, montador, visuales
from .modelos import Escena, Guion, Idea, Plano, Storyboard
from .proyecto import Proyecto


def ejecutar() -> None:
    ajustes = config.estudio()
    ajustes["proveedores"]["voz"] = "silencio"
    ajustes["proveedores"]["visuales"] = "marcador"

    manana = date.today() + timedelta(days=1)
    p = Proyecto.crear(Idea(titulo="Demo del estudio", pilar="Karma instantáneo",
                            gancho="La corrieron por llegar dos minutos tarde…", angulo="Prueba técnica",
                            fecha=str(manana), hora="19:00"))
    escenas = [
        ("La corrieron por llegar dos minutos tarde… y una semana después su jefe le pidió perdón.", "HISTORIA DRAMATIZADA", "Mujer joven frente a la puerta de una oficina, jefe señalando el reloj"),
        ("Laura llevaba seis años en la empresa y nunca había faltado.", "6 AÑOS SIN FALTAR", "Oficina mexicana, escritorio lleno de reconocimientos"),
        ("Ese día el metro se detuvo veinte minutos, pero a su jefe no le importó.", "", "Andén del metro lleno, gente esperando"),
        ("Lo que él no sabía es que Laura era la única que conocía al cliente más importante.", "NADIE LO SABÍA", "Laura hablando por teléfono con un cliente"),
        ("¿Tú qué hubieras hecho en su lugar? Te leo en comentarios.", "¿TÚ QUÉ HARÍAS? 👇", "Jefe sudando frente a una sala de juntas vacía"),
    ]
    guion = Guion(titulo="Demo", gancho=escenas[0][0], cta=escenas[-1][0], duracion_estimada_s=15, tipo="dramatizada", fuentes=[], escenas=[
        Escena(numero=i + 1, narracion=n, texto_en_pantalla=t, descripcion_visual=v, duracion_s=3)
        for i, (n, t, v) in enumerate(escenas)])
    movs = ["zoom_in", "paneo_derecha", "zoom_out", "paneo_izquierda", "zoom_in"]
    sb = Storyboard(estilo_global="demo", planos=[
        Plano(numero=i + 1, prompt=v, prompt_negativo="", movimiento=movs[i]) for i, (_, _, v) in enumerate(escenas)])
    p.guardar("guion.json", guion); p.registrar("guion", "Guion de demo")
    p.guardar("storyboard.json", sb); p.registrar("storyboard", "Storyboard de demo")

    locutor.locutar(p)
    visuales.generar(p)
    salidas = montador.montar(p)
    print("Demo lista:")
    for s in salidas:
        print("  ", s)
