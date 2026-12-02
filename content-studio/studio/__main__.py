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
  entregar     Valida guion/storyboard/copys/revision escrito por un agente y avanza.
  orden        Registra una instrucción del usuario (nueva | fase | vincular | ver).
  tablero      Vista del ciclo: órdenes, vídeos, siguiente paso y lo que espera de ti.
  requisitos   Canal que usa cada etapa ahora y configuración pendiente.
  demo       Prueba local sin APIs: monta un vídeo de ejemplo con placeholders.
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


def _vincular(orden_id: str | None, p: Proyecto) -> None:
    if not orden_id:
        return
    from .ordenes import Orden
    o = Orden.abrir(orden_id)
    o.vincular(p.id)
    p.meta["orden"] = o.id
    p.guardar_meta()


def cmd_planificar(a):
    from .etapas import estratega
    inicio = date.fromisoformat(a.inicio) if a.inicio else None
    for p in estratega.planificar(inicio, a.cantidad, a.tema or ""):
        _vincular(getattr(a, "orden", None), p)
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


def cmd_publicado(a):
    """Marca como publicado un vídeo subido a mano (o comprobado en la red)."""
    p = Proyecto.abrir(a.id)
    if p.estado not in ("aprobado", "programado"):
        sys.exit(f"{p.id} está en '{p.estado}'.")
    if a.enlace:
        p.meta.setdefault("enlaces", []).extend(a.enlace)
    p.registrar("publicado", "Publicado " + ("(" + ", ".join(a.enlace) + ")" if a.enlace else "manualmente"))
    print(f"✓ {p.id} publicado")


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
    _vincular(a.orden, p)
    print(p.id)


ENTREGABLES = {"guion": ("guion.json", "Guion"), "storyboard": ("storyboard.json", "Storyboard"),
               "copys": ("copys.json", "Copys"), "revision": ("revision.json", "Revision")}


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
    if a.etapa == "revision":
        if not p.ya_paso("copys"):
            sys.exit(f"✗ {p.id} está en '{p.estado}': solo se revisa tras montaje y copys.")
        from .etapas.revisor import _chequeos
        from .modelos import Copys
        automaticos = _chequeos(p, p.cargar("copys.json", Copys))
        if automaticos:
            obj.aprobado = False
            obj.problemas = list(dict.fromkeys(automaticos + obj.problemas))
            p.guardar("revision.json", obj)
        if obj.aprobado:
            p.registrar("revisado", f"Aprobado por el revisor ({obj.puntuacion}/10)")
            print(f"✓ {p.id}: revisado — listo para tu aprobación")
        else:
            p.registrar(p.estado, f"Bloqueado por el revisor: {'; '.join(obj.problemas)}")
            print(f"✗ {p.id}: bloqueado por el revisor:\n  - " + "\n  - ".join(obj.problemas))
        return
    p.registrar(a.etapa, f"Entregado manualmente ({archivo})")
    print(f"✓ {p.id}: {a.etapa} entregado")


def cmd_orden(a):
    from .ordenes import FASES, Orden
    if a.accion == "nueva":
        o = Orden.crear(a.texto, a.tipo)
        print(o.id)
    elif a.accion == "fase":
        if a.fase not in FASES:
            sys.exit(f"Fases: {', '.join(FASES)}")
        Orden.abrir(a.texto).anotar(a.fase, a.nota or "", a.costo)
        print("✓")
    elif a.accion == "vincular":
        _vincular(a.texto, Proyecto.abrir(a.proyecto))
        print("✓")
    elif a.accion == "ver":
        import json
        print(json.dumps(Orden.abrir(a.texto).d, ensure_ascii=False, indent=2))


def cmd_tablero(a):
    """Vista del ciclo: órdenes abiertas, sus vídeos, el siguiente paso y lo que espera de ti."""
    from . import config
    from .ordenes import SIGUIENTE, Orden
    ordenes = Orden.todas(abiertas=not a.todo)
    sueltos = [p for p in Proyecto.todos() if not p.meta.get("orden")
               and p.estado not in ("publicado", "rechazado")]
    tuyo = []
    if not ordenes and not sueltos:
        print("Tablero vacío. Dale una orden al orquestador para empezar el ciclo.")
    for o in ordenes:
        o.sincronizar()
        ps = o.proyectos()
        costo = sum(p.meta.get("costo_usd", 0) for p in ps)
        print(f"\n■ {o.id}  [{o.fase}]  ${costo:.2f}\n  «{o.d['texto']}»")
        for p in ps:
            sig = p.meta.get("esperando") or SIGUIENTE.get(p.estado, "")
            if p.estado == "programado" and not p.meta.get("publicacion_manual"):
                sig = "programado en la API → métricas"
            print(f"   · {p.id:<45} {p.estado:<11} → {sig}")
            if p.estado in ("revisado", "aprobado") or (p.estado == "programado" and p.meta.get("publicacion_manual")):
                tuyo.append(f"{p.id}: {sig.replace('👤 TÚ: ', '')}")
    if sueltos:
        print("\n■ Vídeos sin orden")
        for p in sueltos:
            print(f"   · {p.id:<45} {p.estado:<11} → {p.meta.get('esperando') or SIGUIENTE.get(p.estado, '')}")
    if tuyo:
        print("\n👤 Esperan tu decisión:", *tuyo, sep="\n   - ")
    faltan = config.pendientes()
    modo = "PRODUCCIÓN" if not faltan else "BORRADOR (funciona; faltan configuraciones para producción real)"
    print(f"\nModo: {modo}")
    if faltan and a.todo:
        print("Configuración pendiente (para el final):", *faltan, sep="\n   - ")


def cmd_requisitos(_):
    """Qué canal usa cada rol ahora mismo y qué configuración falta."""
    from . import config
    print(f"{'ETAPA':<16} {'CONFIGURADO':<12} {'EN USO':<12}")
    for etapa in config.REQUISITOS:
        conf = config.estudio()["proveedores"].get(etapa) or "—"
        real, deg = config.proveedor(etapa)
        print(f"{etapa:<16} {conf:<12} {(real or '—'):<12} {'⚠ degradado' if deg else ''}")
    llm = "API de Claude" if config.llm_disponible() else "agentes de Claude Code"
    print(f"{'guion/copys/rev.':<16} {'claude':<12} {llm}")
    faltan = config.pendientes()
    print("\nConfiguración pendiente:" if faltan else "\nTodo configurado ✓", *faltan, sep="\n  - ")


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
        s.add_argument("--orden", help="id de la orden a la que pertenecen los vídeos")
    s = sub.add_parser("orden", help="Registro de órdenes del ciclo")
    s.add_argument("accion", choices=["nueva", "fase", "vincular", "ver"])
    s.add_argument("texto", help="texto de la orden (nueva) o id de la orden (resto)")
    s.add_argument("--tipo", default="produccion")
    s.add_argument("--fase"); s.add_argument("--nota"); s.add_argument("--costo", type=float)
    s.add_argument("--proyecto")
    s = sub.add_parser("tablero", help="Vista del ciclo completo")
    s.add_argument("--todo", action="store_true", help="incluye órdenes cerradas y configuración pendiente")
    sub.add_parser("requisitos", help="Canales en uso y configuración pendiente")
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
    s = sub.add_parser("publicado", help="Marca un vídeo como publicado (publicación manual)")
    s.add_argument("id"); s.add_argument("--enlace", action="append", help="URL del post (repetible)")
    s = sub.add_parser("nuevo", help="Crea un proyecto a mano (sin estratega)")
    s.add_argument("--titulo", required=True); s.add_argument("--pilar", required=True)
    s.add_argument("--gancho"); s.add_argument("--angulo")
    s.add_argument("--fecha", required=True, help="YYYY-MM-DD"); s.add_argument("--hora", default="19:00")
    s.add_argument("--orden", help="id de la orden a la que pertenece")
    s = sub.add_parser("entregar", help="Valida guion/storyboard/copys escritos a mano y avanza")
    s.add_argument("id"); s.add_argument("etapa", choices=list(ENTREGABLES))
    sub.add_parser("demo")

    a = ap.parse_args()
    globals()[f"cmd_{a.cmd}"](a)


if __name__ == "__main__":
    main()
