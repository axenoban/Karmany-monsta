"""CLI del estudio.  Uso:  python -m studio <comando> [opciones]

  planificar   El estratega crea el calendario de la semana (un proyecto por idea).
  producir     Guion → storyboard → voz → visuales → montaje → copys → revisión.
  estado       Tabla con todos los proyectos y en qué etapa están.
  aprobar      Aprobación humana de un vídeo revisado.
  rechazar     Descarta un vídeo.
  rehacer      Vuelve a generar desde una etapa (por defecto, el guion con las notas del revisor).
  programar    Sube y programa en las redes todos los vídeos aprobados.
  metricas     Recoge métricas y genera aprendizajes para el próximo calendario.
  semana       planificar + producir (lo que ejecuta el cron semanal).
  nuevo        Crea un proyecto a mano.
  entregar     Valida un guion/storyboard/copys escrito a mano o por un agente y avanza.
  demo        Prueba local sin APIs: monta un vídeo de ejemplo con placeholders.
"""
from __future__ import annotations

import argparse
import sys
from datetime import date

from . import pipeline
from .proyecto import Proyecto


def _objetivos(args) -> list[Proyecto]:
    if getattr(args, "id", None):
        return [Proyecto.abrir(args.id)]
    return [p for p in Proyecto.todos() if p.estado not in ("revisado", "aprobado", "programado",
                                                            "publicado", "rechazado")]


def cmd_planificar(a):
    from .etapas import estratega
    inicio = date.fromisoformat(a.inicio) if a.inicio else None
    for p in estratega.planificar(inicio, a.cantidad, a.tema or ""):
        i = p.meta["idea"]
        print(f"+ {p.id}  [{i['pilar']}]  {i['fecha']} {i['hora']}  «{i['gancho']}»")


def cmd_producir(a):
    errores = 0
    for p in _objetivos(a):
        try:
            pipeline.producir(p)
        except Exception as e:  # sigue con el resto de vídeos
            errores += 1
            print(f"  ✗ {p.id}: {e}", file=sys.stderr)
    sys.exit(1 if errores else 0)


def cmd_estado(_):
    ps = Proyecto.todos()
    if not ps:
        print("No hay proyectos. Empieza con: python -m studio planificar")
        return
    print(f"{'PROYECTO':<55} {'ESTADO':<11} {'PUBLICAR':<17} COSTO")
    for p in ps:
        i = p.meta["idea"]
        print(f"{p.id:<55} {p.estado:<11} {i['fecha']} {i['hora']:<6} ${p.meta.get('costo_usd', 0):.2f}")


def cmd_aprobar(a):
    if a.id == "todos":  # usado por el workflow tras la aprobación en GitHub Environments
        ps = Proyecto.todos("revisado")
    else:
        ps = [Proyecto.abrir(a.id)]
        if ps[0].estado != "revisado":
            sys.exit(f"{ps[0].id} está en '{ps[0].estado}'; solo se aprueban vídeos en 'revisado'.")
    for p in ps:
        p.registrar("aprobado", f"Aprobado por humano. {a.nota or ''}".strip())
        print(f"✓ {p.id} aprobado")


def cmd_rechazar(a):
    p = Proyecto.abrir(a.id)
    p.registrar("rechazado", a.motivo or "Rechazado")
    print(f"✗ {p.id} rechazado")


def cmd_rehacer(a):
    pipeline.rehacer(Proyecto.abrir(a.id), a.desde, a.notas or "")


def cmd_programar(a):
    from .etapas import publicador
    listos = Proyecto.todos("aprobado")
    if not listos:
        print("No hay vídeos aprobados para programar.")
    for p in listos:
        r = publicador.programar(p, simulacro=a.simulacro)
        print(f"{'(simulacro) ' if a.simulacro else ''}→ {p.id}: {r['programado_para_utc']} "
              f"en {', '.join(r['publicaciones'])}")


def cmd_metricas(_):
    from .etapas import analista
    ap = analista.analizar()
    if ap:
        print("Funciona:", *ap.que_funciona, sep="\n  + ")
        print("No funciona:", *ap.que_no_funciona, sep="\n  - ")
        print("Próxima semana:", *ap.recomendaciones_para_la_proxima_semana, sep="\n  → ")


def cmd_semana(a):
    cmd_planificar(a)
    a.id = None
    cmd_producir(a)


def cmd_nuevo(a):
    from .modelos import Idea
    p = Proyecto.crear(Idea(titulo=a.titulo, pilar=a.pilar, gancho=a.gancho or a.titulo,
                            angulo=a.angulo or "", fecha=a.fecha, hora=a.hora))
    print(p.id)


ENTREGABLES = {"guion": ("guion.json", "Guion"), "storyboard": ("storyboard.json", "Storyboard"),
               "copys": ("copys.json", "Copys")}


def cmd_entregar(a):
    """Valida un JSON escrito a mano (o por un agente de Claude Code) y avanza el estado."""
    from . import modelos
    archivo, clase = ENTREGABLES[a.etapa]
    p = Proyecto.abrir(a.id)
    try:
        obj = p.cargar(archivo, getattr(modelos, clase))
    except Exception as e:
        sys.exit(f"✗ {archivo} no cumple el esquema {clase}:\n{e}")
    if a.etapa == "copys" and not p.ya_paso("montaje"):
        p.guardar(archivo, obj)  # se guarda, el estado avanzará al terminar el montaje
        print("✓ copys válidos (se usarán tras el montaje)")
        return
    p.registrar(a.etapa, f"Entregado manualmente ({archivo})")
    print(f"✓ {p.id}: {a.etapa} entregado")


def cmd_demo(_):
    from . import demo
    demo.ejecutar()


def main():
    ap = argparse.ArgumentParser(prog="studio", description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)

    for nombre in ("planificar", "semana"):
        s = sub.add_parser(nombre)
        s.add_argument("--inicio", help="YYYY-MM-DD (por defecto, mañana)")
        s.add_argument("--cantidad", type=int)
        s.add_argument("--tema", help="Campaña o tema prioritario")
    s = sub.add_parser("producir"); s.add_argument("id", nargs="?")
    sub.add_parser("estado")
    s = sub.add_parser("aprobar"); s.add_argument("id", help="id del proyecto o 'todos' (todos los revisados)"); s.add_argument("--nota")
    s = sub.add_parser("rechazar"); s.add_argument("id"); s.add_argument("--motivo")
    s = sub.add_parser("rehacer"); s.add_argument("id")
    s.add_argument("--desde", default="guion", choices=[e for e, _ in pipeline.ETAPAS])
    s.add_argument("--notas")
    s = sub.add_parser("programar")
    s.add_argument("--simulacro", action="store_true", help="Muestra lo que se enviaría sin publicar")
    sub.add_parser("metricas")
    s = sub.add_parser("nuevo", help="Crea un proyecto a mano (sin estratega)")
    s.add_argument("--titulo", required=True); s.add_argument("--pilar", required=True)
    s.add_argument("--gancho"); s.add_argument("--angulo")
    s.add_argument("--fecha", required=True, help="YYYY-MM-DD"); s.add_argument("--hora", default="19:00")
    s = sub.add_parser("entregar", help="Valida guion/storyboard/copys escritos a mano y avanza")
    s.add_argument("id"); s.add_argument("etapa", choices=list(ENTREGABLES))
    sub.add_parser("demo")

    a = ap.parse_args()
    globals()[f"cmd_{a.cmd}"](a)


if __name__ == "__main__":
    main()
