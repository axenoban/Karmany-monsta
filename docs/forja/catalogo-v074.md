# Catálogo estructurado de componentes · v0.74

Fuente: `Karmany_Monsta_Catalogo_Estructurado_v0_74.json`. Transcripción de consulta. Para discrepancias de reglas, aplicar las [decisiones aprobadas de F43](../phase_43_canonical_decisions.md).

```json
{
  "esquema": "karmany-catalogo-1.0",
  "fuente": {
    "titulo": "Karmany Monsta: Forja de Resonancia - Libro de Reglas e Informacion Completa v0.74",
    "nombre_archivo": "Karmany_Monsta_Forja_de_Resonancia_Libro_de_Reglas_v0_74_Movimiento_y_Bonificacion_de_Entrada.docx",
    "sha256_docx": "9eab3f6723525ae4cb59121194252acab18bc58fa247e9428c24d3ccc79f4cf3",
    "version": "0.74",
    "extraccion": "tablas del archivo DOCX; textos conservados sin reescritura creativa",
    "nota": "La fuente de cada registro contiene indice de tabla DOCX (desde 0) y fila (desde 1; encabezado=1)."
  },
  "conteos": {
    "entrenadores": 8,
    "karmany": 28,
    "bestias": 24,
    "equipos": 36,
    "resonancias": 40,
    "losetas": 41,
    "objetivos_publicos": 12,
    "misiones_entrenador": 16,
    "total_fichas_principales": 205,
    "karmany_iniciales": 8,
    "karmany_salvajes": 5,
    "componentes_fisicos_tipos": 24
  },
  "catalogos": {
    "entrenadores": [
      {
        "codigo": "E-01",
        "nombre": "Alderion, Explorador Errante",
        "estilo": "Exploracion / posicionamiento",
        "dificultad": "media",
        "pasiva": "La primera vez que explores en cada ronda, mira 1 loseta oculta adyacente adicional del mismo nivel antes de elegir. Si revelas una loseta que miraste, despues de resolverla obten 1 recurso basico a eleccion. La primera vez que reveles una loseta Nivel 2 o superior en cada ronda, elige: obten 1 recurso basico adicional o roba 1 Resonancia.",
        "activa": "Una vez por ronda, despues de explorar una loseta oculta, roba 2 Resonancias y descarta 1.",
        "bonificacion_inicial": "Mira 1 loseta Nivel 1 adyacente antes de tu primera exploracion.",
        "funcion_balance": "Reduce azar y convierte exploracion en progreso. Mejora su cierre sin dar PL directo.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.1 Entrenadores",
          "tabla_docx": 32,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "E-02",
        "nombre": "Lyra, Guardiana de Vinculo",
        "estilo": "Karmany / vinculo",
        "dificultad": "media-alta",
        "pasiva": "La primera vez en cada ronda que intentes vincular, mira 1 Karmany adicional o reduce el costo en 1 recurso comun. No reduce FA. Tu primer vinculo de la partida: roba 2 Resonancias y descarta 1.",
        "activa": "Una vez por ronda, cuando uses Llamar Karmany, puedes intentar Vincular inmediatamente al elegido dentro de esa misma accion.",
        "bonificacion_inicial": "Mira la primera carta del mazo de Karmany; puedes dejarla arriba o ponerla al fondo.",
        "funcion_balance": "Especialista de tempo: ahorra una accion al buscar y vincular. La loseta de Vinculo guiado sigue siendo util, pero Lyra depende menos de ella.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.1 Entrenadores",
          "tabla_docx": 32,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "E-03",
        "nombre": "Dorian, Duelista de Vael",
        "estilo": "PvP / presion",
        "dificultad": "media",
        "pasiva": "Cuando ganas un PvP, roba 2 Resonancias y descarta 1.",
        "activa": "Una vez por ronda desde ronda 2, puedes iniciar PvP contra un rival en tu loseta o adyacente con igual o mas PL, aunque la loseta no lo habilite. En tu primer PvP de la ronda ganas +3 Poder. Tregua se aplica normalmente.",
        "bonificacion_inicial": "Roba 1 Resonancia adicional durante la preparacion.",
        "funcion_balance": "Duelista de catch-up: encuentra enfrentamientos relevantes sin perseguir al jugador mas debil.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.1 Entrenadores",
          "tabla_docx": 32,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "E-04",
        "nombre": "Nara, Forjadora Karmica",
        "estilo": "Crafteo / Equipo",
        "dificultad": "baja-media",
        "pasiva": "La primera vez que craftees en cada ronda, reduce el costo en 1 recurso comun. Nunca reduce FA.",
        "activa": "Una vez por ronda, puedes crear 1 Equipo Basico visible del mercado desde cualquier loseta revelada. Si estas en N2 o N3, puedes crear 1 Equipo Avanzado visible. Equipo Ancestral requiere Forja o efecto especifico.",
        "bonificacion_inicial": "Mira la primera carta del mazo de Equipo; puedes dejarla arriba o ponerla al fondo.",
        "funcion_balance": "Especialista de Equipo: 3 Equipos y un Ancestral son metas reales si invierte bien; no ignora la progresion hacia N3.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.1 Entrenadores",
          "tabla_docx": 32,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "E-05",
        "nombre": "Maelis, Tejedora de Resonancia",
        "estilo": "Resonancia / control de mano",
        "dificultad": "media",
        "pasiva": "La primera vez en cada ronda que juegues una Resonancia +0, roba 1 Resonancia.",
        "activa": "Una vez por ronda, una Resonancia +0 que juegues en combate obtiene +4 Poder.",
        "bonificacion_inicial": "Roba 1 Resonancia adicional y luego descarta 1 Resonancia.",
        "funcion_balance": "Convierte cartas +0 en breakpoints reales de combate sin mantener estados permanentes.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.1 Entrenadores",
          "tabla_docx": 32,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "E-06",
        "nombre": "Kael, Cazador del Umbral",
        "estilo": "Bestias / PvE",
        "dificultad": "baja-media",
        "pasiva": "La primera vez que combatas contra una Bestia media, compleja, jefe o legendaria en cada ronda, gana +2 Poder si no has iniciado PvP esta ronda. Contra Bestias basicas gana +1.",
        "activa": "Una vez por ronda, despues de derrotar una Bestia, elige: obten +2 recursos basicos del tipo de la recompensa, o mira la primera carta de Bestia del mazo correspondiente.",
        "bonificacion_inicial": "Mira la primera carta del mazo de Bestias basicas y dejala arriba o ponla al fondo.",
        "funcion_balance": "Especialista PvE: conserva control temprano y obtiene ventaja real contra Aeterna sin asegurar la victoria.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.1 Entrenadores",
          "tabla_docx": 32,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "E-07",
        "nombre": "Saira, Cartografa de Terrenos",
        "estilo": "Posicionamiento / exploracion",
        "dificultad": "media-alta",
        "pasiva": "La primera vez que entres en una loseta revelada nueva para ti en cada ronda, elige: obten 1 recurso basico o gana +1 Poder en tu proximo combate esta ronda. La primera vez que entres en una loseta de un nivel que no habias visitado esta partida, roba 1 Resonancia u obten 1 recurso basico.",
        "activa": "Una vez por ronda, despues de moverte, puedes mirar una loseta oculta N2/N3 adyacente o moverte 1 loseta revelada adicional.",
        "bonificacion_inicial": "Mira 1 loseta Nivel 1 adyacente antes de tu primera exploracion.",
        "funcion_balance": "Gran movilidad y lectura del mapa sin rutas. Convierte visitar niveles nuevos en tempo real.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.1 Entrenadores",
          "tabla_docx": 32,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "E-08",
        "nombre": "Oryn, Apostador del Eco",
        "estilo": "Riesgo / dado",
        "dificultad": "alta",
        "pasiva": "La primera vez que lances Dado de Riesgo en cada ronda: con 3-4 roba 1 Resonancia; con 5-6, si ganas, gana +1 PL. Maximo 2 PL por partida por esta pasiva.",
        "activa": "Una vez por ronda, permite que un Karmany no Salvaje lance Dado de Riesgo. Si ese lanzamiento sale 1 o 2, puedes tratarlo como 3.",
        "bonificacion_inicial": "Roba 1 Resonancia adicional durante la preparacion.",
        "funcion_balance": "Especialista de riesgo: mantiene picos altos, pero puede neutralizar un fallo por ronda.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.1 Entrenadores",
          "tabla_docx": 32,
          "fila_tabla": 9
        }
      }
    ],
    "karmany": [
      {
        "codigo": "K-01",
        "nombre": "Terrakor",
        "subtitulo": "Coloso de Raices",
        "nivel": "Inicial / Nivel 1",
        "inicial": true,
        "legendario": false,
        "salvaje": false,
        "tipo": "Estable",
        "poder": 6,
        "defensa_vinculo_base": null,
        "pl_directo": "0 al vincular",
        "obtencion": "Karmany inicial",
        "habilidad": "Una vez por ronda, cuando combate contra una Bestia, gana +2 Poder. Este bono no puede aplicarse mas de una vez por ronda, aunque combata varias Bestias.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "K-02",
        "nombre": "Aquaris",
        "subtitulo": "Guardian de Bruma",
        "nivel": "Inicial / Nivel 1",
        "inicial": true,
        "legendario": false,
        "salvaje": false,
        "tipo": "Defensivo",
        "poder": 5,
        "defensa_vinculo_base": null,
        "pl_directo": "0 al vincular",
        "obtencion": "Karmany inicial",
        "habilidad": "Si pierdes contra una Bestia, evita el retroceso o reduce en 2 recursos basicos la perdida de derrota.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "K-03",
        "nombre": "Pyrox",
        "subtitulo": "Salamandra Ignea",
        "nivel": "Inicial / Nivel 1",
        "inicial": true,
        "legendario": false,
        "salvaje": true,
        "tipo": "Salvaje",
        "poder": 5,
        "defensa_vinculo_base": null,
        "pl_directo": "0 al vincular",
        "obtencion": "Karmany inicial",
        "habilidad": "Puedes lanzar el Dado de Riesgo 2.0 al combatir. Solo las caras 5-6 agregan Poder, pero el impacto es alto.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "K-04",
        "nombre": "Lumirra",
        "subtitulo": "Cria de Luz",
        "nivel": "Inicial / Nivel 1",
        "inicial": true,
        "legendario": false,
        "salvaje": false,
        "tipo": "Tactico",
        "poder": 5,
        "defensa_vinculo_base": null,
        "pl_directo": "0 al vincular",
        "obtencion": "Karmany inicial",
        "habilidad": "Una vez por combate, puedes descartar 1 Resonancia para robar 2 Resonancias y elegir 1 para ese combate; descarta la otra.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "K-05",
        "nombre": "Floravia",
        "subtitulo": "Custodia Verde",
        "nivel": "Nivel 1",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Recolector",
        "poder": 5,
        "defensa_vinculo_base": 8,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 2 MN + 1 EK o derrota Defensa 8",
        "habilidad": "Una vez por ronda, cuando recolectes MN, obten +2 MN adicionales.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "K-06",
        "nombre": "Brisu",
        "subtitulo": "Pequeno Veloz",
        "nivel": "Nivel 1",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Tactico",
        "poder": 5,
        "defensa_vinculo_base": 8,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 2 EK o derrota Defensa 8",
        "habilidad": "Despues de explorar una loseta Nivel 1, mira 1 loseta oculta adyacente.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "K-07",
        "nombre": "Rocerno",
        "subtitulo": "Cria de Piedra",
        "nivel": "Nivel 1",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Defensivo",
        "poder": 5,
        "defensa_vinculo_base": 9,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 2 MR + 1 MN o derrota Defensa 9",
        "habilidad": "La primera vez por ronda que una derrota te haga perder recursos basicos, pierde 2 recursos menos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "K-08",
        "nombre": "Mistolin",
        "subtitulo": "Eco de Niebla",
        "nivel": "Nivel 1",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Tactico",
        "poder": 5,
        "defensa_vinculo_base": 8,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 2 EK",
        "habilidad": "Una vez por ronda, cuando robes Resonancias, roba 1 adicional y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 9
        }
      },
      {
        "codigo": "K-09",
        "nombre": "Verdan",
        "subtitulo": "Brote de Vael",
        "nivel": "Nivel 1",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Estable",
        "poder": 6,
        "defensa_vinculo_base": 9,
        "pl_directo": "0 al vincular",
        "obtencion": "Derrota Defensa 9",
        "habilidad": "No tiene efecto adicional. Su valor esta en su Poder estable superior para Nivel 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 10
        }
      },
      {
        "codigo": "K-10",
        "nombre": "Brumak",
        "subtitulo": "Rastreador de Niebla",
        "nivel": "Nivel 2",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Tactico",
        "poder": 8,
        "defensa_vinculo_base": 12,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 3 EK o derrota Defensa 12",
        "habilidad": "Contra Bestias en losetas Nivel 2, gana +2 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 11
        }
      },
      {
        "codigo": "K-11",
        "nombre": "Rauk Colmillo",
        "subtitulo": "Depredador Salvaje",
        "nivel": "Nivel 2",
        "inicial": false,
        "legendario": false,
        "salvaje": true,
        "tipo": "Salvaje",
        "poder": 8,
        "defensa_vinculo_base": 14,
        "pl_directo": "0 al vincular",
        "obtencion": "Derrota Defensa 14",
        "habilidad": "Puede lanzar el Dado de Riesgo 2.0. Si obtiene 6 y gana, gana +1 PL adicional. Maximo una vez por partida.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 12
        }
      },
      {
        "codigo": "K-12",
        "nombre": "Nimbara",
        "subtitulo": "Guardiana de Lluvia",
        "nivel": "Nivel 2",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Defensivo",
        "poder": 7,
        "defensa_vinculo_base": 12,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 1 EK + 2 MR o derrota Defensa 12",
        "habilidad": "Cuando pierdas contra una Bestia media o compleja, pierde 2 recursos basicos menos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 13
        }
      },
      {
        "codigo": "K-13",
        "nombre": "Ferrak",
        "subtitulo": "Mandibula Runica",
        "nivel": "Nivel 2",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Estable",
        "poder": 9,
        "defensa_vinculo_base": 14,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 2 MR + 2 MN o derrota Defensa 14",
        "habilidad": "Cuando combate contra Bestias medias, gana +2 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 14
        }
      },
      {
        "codigo": "K-14",
        "nombre": "Selenix",
        "subtitulo": "Zorro de Resonancia",
        "nivel": "Nivel 2",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Tactico",
        "poder": 7,
        "defensa_vinculo_base": 12,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 1 MN + 2 EK",
        "habilidad": "Una vez por ronda, despues de ganar un combate, roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 15
        }
      },
      {
        "codigo": "K-15",
        "nombre": "Lignar",
        "subtitulo": "Guardabosque Viejo",
        "nivel": "Nivel 2",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Recolector",
        "poder": 7,
        "defensa_vinculo_base": 12,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 2 MN + 1 EK o derrota Defensa 12",
        "habilidad": "Cuando recolectes mediante Interactuar con loseta, puedes convertir 1 recurso basico obtenido en otro recurso basico.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 16
        }
      },
      {
        "codigo": "K-16",
        "nombre": "Volcrin",
        "subtitulo": "Ala de Ceniza",
        "nivel": "Nivel 2",
        "inicial": false,
        "legendario": false,
        "salvaje": true,
        "tipo": "Salvaje",
        "poder": 8,
        "defensa_vinculo_base": 14,
        "pl_directo": "0 al vincular",
        "obtencion": "Derrota Defensa 14",
        "habilidad": "Puedes lanzar el Dado de Riesgo 2.0. Si sale 1, ademas de la penalizacion del dado, descarta 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 17
        }
      },
      {
        "codigo": "K-17",
        "nombre": "Orial",
        "subtitulo": "Ciervo Luminico",
        "nivel": "Nivel 2",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Defensivo",
        "poder": 8,
        "defensa_vinculo_base": 12,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 3 EK o derrota Defensa 12",
        "habilidad": "Cuando defiendes en PvP, gana +2 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 18
        }
      },
      {
        "codigo": "K-18",
        "nombre": "Torkal",
        "subtitulo": "Tortuga de Ruinas",
        "nivel": "Nivel 2",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Defensivo",
        "poder": 7,
        "defensa_vinculo_base": 14,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 3 MR o derrota Defensa 14",
        "habilidad": "Si pierdes contra Bestia, puedes descartar 1 Resonancia en lugar de perder recursos basicos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 19
        }
      },
      {
        "codigo": "K-19",
        "nombre": "Velkar",
        "subtitulo": "Acechador de Ruinas",
        "nivel": "Nivel 3",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Tactico",
        "poder": 11,
        "defensa_vinculo_base": 16,
        "pl_directo": "0 al vincular",
        "obtencion": "Derrota Defensa 16",
        "habilidad": "En PvP, el rival debe jugar o declarar su Resonancia antes que tu. Tu decides despues de verla.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 20
        }
      },
      {
        "codigo": "K-20",
        "nombre": "Dravok",
        "subtitulo": "Colmillo de Obsidiana",
        "nivel": "Nivel 3",
        "inicial": false,
        "legendario": false,
        "salvaje": true,
        "tipo": "Salvaje",
        "poder": 12,
        "defensa_vinculo_base": 18,
        "pl_directo": "0 al vincular",
        "obtencion": "Derrota Defensa 18",
        "habilidad": "Puede lanzar el Dado de Riesgo 2.0. Si gana con resultado 6, obten 2 recursos basicos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 21
        }
      },
      {
        "codigo": "K-21",
        "nombre": "Celestia",
        "subtitulo": "Guardiana del Santuario",
        "nivel": "Nivel 3",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Defensivo",
        "poder": 11,
        "defensa_vinculo_base": 16,
        "pl_directo": "0 al vincular",
        "obtencion": "Paga 1 FA + 2 EK o derrota Defensa 16",
        "habilidad": "La primera vez en cada ronda que pierdas un combate, no pierdes recursos basicos por esa derrota.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 22
        }
      },
      {
        "codigo": "K-22",
        "nombre": "Runakar",
        "subtitulo": "Titan de Cristal",
        "nivel": "Nivel 3",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Estable",
        "poder": 13,
        "defensa_vinculo_base": 20,
        "pl_directo": "0 al vincular",
        "obtencion": "Derrota Defensa 20 o paga 1 FA + 3 MR",
        "habilidad": "Gana +2 Poder contra Bestias complejas, Jefes o Legendarias.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 23
        }
      },
      {
        "codigo": "K-23",
        "nombre": "Eryndra",
        "subtitulo": "Ave de Resonancia",
        "nivel": "Nivel 3",
        "inicial": false,
        "legendario": false,
        "salvaje": false,
        "tipo": "Tactico",
        "poder": 11,
        "defensa_vinculo_base": 16,
        "pl_directo": "0 al vincular",
        "obtencion": "Derrota Defensa 16 o paga 1 FA + 2 EK",
        "habilidad": "Una Resonancia +0 que uses en combate puede valer +4 Poder. Maximo una vez por combate.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 24
        }
      },
      {
        "codigo": "K-24",
        "nombre": "Aeterna Draconis",
        "subtitulo": "Guardian de Memoria",
        "nivel": "Legendaria",
        "inicial": false,
        "legendario": true,
        "salvaje": false,
        "tipo": "Ancestral / Legendario",
        "poder": 18,
        "defensa_vinculo_base": 26,
        "pl_directo": "8 al derrotar",
        "obtencion": "Solo en Santuario de Aeterna. Requiere Libro III, 1 FA disponible para intento, ronda 6 o 7 en mapa base / 8 o 9 en mapa 41 y Karmany activo.",
        "habilidad": "Una vez por partida, puedes repetir una carta de Resonancia usada en combate. No entra al mercado normal. Cuenta como Karmany Legendario.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 25
        }
      },
      {
        "codigo": "K-25",
        "nombre": "Zephyr",
        "subtitulo": "Cria de Viento Bruma",
        "nivel": "Inicial / Nivel 1",
        "inicial": true,
        "legendario": false,
        "salvaje": false,
        "tipo": "Tactico / movilidad",
        "poder": 5,
        "defensa_vinculo_base": null,
        "pl_directo": "0 al vincular",
        "obtencion": "Karmany inicial",
        "habilidad": "Despues de explorar una loseta oculta, gana +2 Poder en tu proximo combate esta ronda. Si no combates este turno, roba 1 Resonancia al final del turno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 26
        }
      },
      {
        "codigo": "K-26",
        "nombre": "Umbrio",
        "subtitulo": "Sombra del Primer Eco",
        "nivel": "Inicial / Nivel 1",
        "inicial": true,
        "legendario": false,
        "salvaje": false,
        "tipo": "Control / defensivo",
        "poder": 5,
        "defensa_vinculo_base": null,
        "pl_directo": "0 al vincular",
        "obtencion": "Karmany inicial",
        "habilidad": "Una vez por ronda, cuando una Bestia o rival te obligue a descartar una carta, puedes gastar 1 recurso basico para evitar ese descarte.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 27
        }
      },
      {
        "codigo": "K-27",
        "nombre": "Gemmir",
        "subtitulo": "Topo de Cristal Tierno",
        "nivel": "Inicial / Nivel 1",
        "inicial": true,
        "legendario": false,
        "salvaje": false,
        "tipo": "Recolector / forja",
        "poder": 5,
        "defensa_vinculo_base": null,
        "pl_directo": "0 al vincular",
        "obtencion": "Karmany inicial",
        "habilidad": "La primera vez por ronda que recolectes MN o MR, puedes convertir 1 recurso basico obtenido en otro recurso basico.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 28
        }
      },
      {
        "codigo": "K-28",
        "nombre": "Vulkai",
        "subtitulo": "Chispa Salvaje Menor",
        "nivel": "Inicial / Nivel 1",
        "inicial": true,
        "legendario": false,
        "salvaje": true,
        "tipo": "Salvaje controlado",
        "poder": 5,
        "defensa_vinculo_base": null,
        "pl_directo": "0 al vincular",
        "obtencion": "Karmany inicial",
        "habilidad": "Puede lanzar el Dado de Riesgo solo contra Bestias. Si gana con resultado 5 o 6, obten +1 recurso basico.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.9 Karmany - 28 cartas",
          "tabla_docx": 40,
          "fila_tabla": 29
        }
      }
    ],
    "bestias": [
      {
        "codigo": "B-01",
        "nombre": "Garravol",
        "clasificacion": "Depredador de Valle",
        "nivel": "Basica",
        "defensa_base": 8,
        "recompensa": "1 PL + 2 MN",
        "derrota": "Descarta 2 recursos basicos de tu eleccion.",
        "efecto": "Ninguno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "B-02",
        "nombre": "Picorroca",
        "clasificacion": "Ave de Penasco",
        "nivel": "Basica",
        "defensa_base": 8,
        "recompensa": "1 PL + 2 MR",
        "derrota": "Retrocede 1 loseta.",
        "efecto": "Si usaste Dado de Riesgo 2.0, gana +2 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "B-03",
        "nombre": "Raicillo Feral",
        "clasificacion": "Brote Salvaje",
        "nivel": "Basica",
        "defensa_base": 9,
        "recompensa": "1 PL + 2 MN",
        "derrota": "Pierdes 2 MN si tienes; si no, 2 recursos basicos de tu eleccion.",
        "efecto": "Si tu Karmany es Recolector, gana +2 Poder en este combate.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "B-04",
        "nombre": "Murcielago Bruma",
        "clasificacion": "Criatura de Niebla",
        "nivel": "Basica",
        "defensa_base": 8,
        "recompensa": "1 PL + roba 3 Resonancias y descarta 1",
        "derrota": "Descarta 1 Resonancia.",
        "efecto": "Ninguno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "B-05",
        "nombre": "Cuernillo Verde",
        "clasificacion": "Herbivoro Agresivo",
        "nivel": "Basica",
        "defensa_base": 9,
        "recompensa": "1 PL + 2 MN o 2 EK",
        "derrota": "Descarta 2 recursos basicos de tu eleccion.",
        "efecto": "No puede ser evitada con cartas de movimiento.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "B-06",
        "nombre": "Limo de Runa",
        "clasificacion": "Masa Karmica Menor",
        "nivel": "Basica",
        "defensa_base": 9,
        "recompensa": "1 PL + 2 EK",
        "derrota": "Retrocede 1 loseta.",
        "efecto": "Las Resonancias +0 no suman efectos contra esta Bestia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "B-07",
        "nombre": "Terranuk",
        "clasificacion": "Bestia de Roca",
        "nivel": "Media",
        "defensa_base": 12,
        "recompensa": "2 PL + 2 MR",
        "derrota": "Descarta 2 recursos basicos de tu eleccion y retrocedes 1 loseta.",
        "efecto": "Si lo derrotas con Karmany Estable, obtienes +2 MN.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "B-08",
        "nombre": "Brumacerno",
        "clasificacion": "Bestia de Niebla",
        "nivel": "Media",
        "defensa_base": 14,
        "recompensa": "2 PL + 2 EK",
        "derrota": "Retrocede 1 loseta y descarta 1 Resonancia.",
        "efecto": "Las Resonancias +0 no pueden usarse contra esta Bestia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 9
        }
      },
      {
        "codigo": "B-09",
        "nombre": "Garraespina",
        "clasificacion": "Depredador de Bosque",
        "nivel": "Media",
        "defensa_base": 12,
        "recompensa": "2 PL + 2 MN + roba 3 Resonancias y descarta 1",
        "derrota": "Descarta 2 recursos basicos de tu eleccion.",
        "efecto": "Si pierdes, no puedes recolectar en tu siguiente accion.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 10
        }
      },
      {
        "codigo": "B-10",
        "nombre": "Vigia de Atalaya",
        "clasificacion": "Guardian Salvaje",
        "nivel": "Media",
        "defensa_base": 14,
        "recompensa": "2 PL + mira una loseta oculta adyacente",
        "derrota": "Retrocede 1 loseta.",
        "efecto": "-",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 11
        }
      },
      {
        "codigo": "B-11",
        "nombre": "Escarabajo Runico",
        "clasificacion": "Insecto Mineral",
        "nivel": "Media",
        "defensa_base": 12,
        "recompensa": "2 PL + 2 MR",
        "derrota": "Pierdes 2 MR si tienes; si no, 2 recursos basicos de tu eleccion.",
        "efecto": "Si ganas con Catalizador equipado, gana +1 PL.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 12
        }
      },
      {
        "codigo": "B-12",
        "nombre": "Aullador de Bruma",
        "clasificacion": "Cazador Sonoro",
        "nivel": "Media",
        "defensa_base": 14,
        "recompensa": "2 PL + 2 EK",
        "derrota": "Descarta 1 carta de tu mano.",
        "efecto": "Antes del combate, debes jugar tu Resonancia boca abajo.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 13
        }
      },
      {
        "codigo": "B-13",
        "nombre": "Raptor de Ruinas",
        "clasificacion": "Depredador Antiguo",
        "nivel": "Media",
        "defensa_base": 14,
        "recompensa": "2 PL + puedes renovar 1 carta de Equipo del mercado",
        "derrota": "Pierdes 2 recursos basicos y retrocedes.",
        "efecto": "Si usas Herramienta equipada, gana +2 Poder contra esta Bestia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 14
        }
      },
      {
        "codigo": "B-14",
        "nombre": "Feraluz",
        "clasificacion": "Criatura de Resonancia",
        "nivel": "Media",
        "defensa_base": 12,
        "recompensa": "2 PL + roba 3 Resonancias y descarta 1",
        "derrota": "Descarta 1 Resonancia si tienes.",
        "efecto": "Si no jugaste Resonancia en este combate, esta Bestia gana +1 Defensa.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 15
        }
      },
      {
        "codigo": "B-15",
        "nombre": "Vermis de Cristal",
        "clasificacion": "Criatura Subterranea",
        "nivel": "Compleja",
        "defensa_base": 18,
        "recompensa": "3 PL + 1 FA",
        "derrota": "Descarta 2 recursos basicos de tu eleccion y 1 carta de la mano.",
        "efecto": "Permanece si no es derrotada.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 16
        }
      },
      {
        "codigo": "B-16",
        "nombre": "Colmillo de Ceniza",
        "clasificacion": "Bestia Ignea",
        "nivel": "Compleja",
        "defensa_base": 16,
        "recompensa": "3 PL + 2 MR + 2 EK",
        "derrota": "Descarta 3 recursos basicos de tu eleccion.",
        "efecto": "Si usas Dado de Riesgo 2.0 y sacas 1, descarta tambien 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 17
        }
      },
      {
        "codigo": "B-17",
        "nombre": "Guardian del Umbral",
        "clasificacion": "Protector de Santuario",
        "nivel": "Compleja",
        "defensa_base": 20,
        "recompensa": "3 PL + 1 FA",
        "derrota": "Retrocede 1 loseta y descarta 1 Resonancia.",
        "efecto": "Solo puede enfrentarse si tienes Libro II o superior.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 18
        }
      },
      {
        "codigo": "B-18",
        "nombre": "Cervix de Obsidiana",
        "clasificacion": "Bestia de Cristal Negro",
        "nivel": "Compleja",
        "defensa_base": 18,
        "recompensa": "3 PL + roba 2 Equipo y conserva 1 del mazo; puedes dejarlo en mercado",
        "derrota": "Pierdes 2 MR y retrocedes.",
        "efecto": "Los efectos de Proteccion no evitan el retroceso contra esta Bestia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 19
        }
      },
      {
        "codigo": "B-19",
        "nombre": "Brumagor",
        "clasificacion": "Titan de Niebla",
        "nivel": "Compleja",
        "defensa_base": 16,
        "recompensa": "3 PL + 2 EK + roba 3 Resonancias y descarta 1",
        "derrota": "Descarta 2 Resonancias.",
        "efecto": "Si ganas usando carta +3 o mayor, gana +1 PL.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 20
        }
      },
      {
        "codigo": "B-20",
        "nombre": "Raiz Devora",
        "clasificacion": "Planta Karmica Salvaje",
        "nivel": "Compleja",
        "defensa_base": 18,
        "recompensa": "3 PL + 2 MN + 1 FA",
        "derrota": "Pierdes 1 recurso y no puedes moverte en tu siguiente accion.",
        "efecto": "Si tu Karmany es Recolector, esta Bestia gana +1 Defensa.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 21
        }
      },
      {
        "codigo": "B-21",
        "nombre": "Centinela Runico",
        "clasificacion": "Armadura Viva",
        "nivel": "Compleja",
        "defensa_base": 20,
        "recompensa": "3 PL + 2 MR + roba 1 Resonancia",
        "derrota": "Descarta 1 Equipo equipado de tu eleccion si tienes; si no, descarta 1 recurso basico de tu eleccion.",
        "efecto": "Permanece si no es derrotada.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 22
        }
      },
      {
        "codigo": "B-22",
        "nombre": "Custodio del Santuario",
        "clasificacion": "Guardian Ancestral",
        "nivel": "Jefe",
        "defensa_base": 22,
        "recompensa": "5 PL + 1 FA",
        "derrota": "Descarta 3 recursos basicos de tu eleccion y retrocedes 1 loseta.",
        "efecto": "Solo puede enfrentarse con Libro II o superior.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 23
        }
      },
      {
        "codigo": "B-23",
        "nombre": "Drakmaw",
        "clasificacion": "Falso Dragon de Ruinas",
        "nivel": "Jefe",
        "defensa_base": 24,
        "recompensa": "6 PL + 2 FA + roba 2 Equipo y conserva 1 ancestral si esta disponible",
        "derrota": "Pierdes 2 recursos basicos, 1 Resonancia y retrocedes 1 loseta.",
        "efecto": "Durante este combate no puedes repetir ni modificar el Dado de Riesgo.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 24
        }
      },
      {
        "codigo": "B-24",
        "nombre": "Eco de Aeterna",
        "clasificacion": "Sombra de Memoria",
        "nivel": "Jefe",
        "defensa_base": 23,
        "recompensa": "5 PL + roba 2 Resonancias y conserva 1",
        "derrota": "Descarta 1 Resonancia y pierde 2 EK.",
        "efecto": "Si tienes Libro III, gana +2 Poder contra esta Bestia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.10 Bestias - 24 cartas",
          "tabla_docx": 41,
          "fila_tabla": 25
        }
      }
    ],
    "equipos": [
      {
        "codigo": "EQ-01",
        "nombre": "Cristal de Crecimiento",
        "rareza": "Basico",
        "costo": "2 MN + 1 EK",
        "costo_recursos": {
          "MN": 2,
          "EK": 1
        },
        "efecto": "Tu Karmany gana +2 Poder contra Bestias.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "EQ-02",
        "nombre": "Guante Runico",
        "rareza": "Basico",
        "costo": "2 MR + 1 EK",
        "costo_recursos": {
          "MR": 2,
          "EK": 1
        },
        "efecto": "La primera Resonancia +0 que juegues en cada ronda gana +2 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "EQ-03",
        "nombre": "Baculo de Bruma",
        "rareza": "Basico",
        "costo": "2 MN + 1 MR",
        "costo_recursos": {
          "MN": 2,
          "MR": 1
        },
        "efecto": "Despues de Explorar, gana +2 Poder en tu proximo combate de ese turno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "EQ-04",
        "nombre": "Daga de Resonancia",
        "rareza": "Basico",
        "costo": "2 MR",
        "costo_recursos": {
          "MR": 2
        },
        "efecto": "Despues de un PvP, roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "EQ-05",
        "nombre": "Nucleo Luminico",
        "rareza": "Avanzado",
        "costo": "2 EK + 2 MR",
        "costo_recursos": {
          "EK": 2,
          "MR": 2
        },
        "efecto": "Una vez por ronda, antes de combatir, roba 2 Resonancias y conserva 1; descarta la otra.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "EQ-06",
        "nombre": "Sello de Impacto",
        "rareza": "Avanzado",
        "costo": "2 MR + 2 EK",
        "costo_recursos": {
          "MR": 2,
          "EK": 2
        },
        "efecto": "La primera vez por ronda que derrotes una Bestia media o compleja, gana +1 PL.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "EQ-07",
        "nombre": "Anillo del Eco",
        "rareza": "Avanzado",
        "costo": "2 MR + 2 EK",
        "costo_recursos": {
          "MR": 2,
          "EK": 2
        },
        "efecto": "Una vez por ronda, repite un Dado de Riesgo. Debes conservar el nuevo resultado.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "EQ-08",
        "nombre": "Prisma Ancestral",
        "rareza": "Ancestral",
        "costo": "1 FA + 2 EK",
        "costo_recursos": {
          "FA": 1,
          "EK": 2
        },
        "efecto": "La Resonancia que juegues en combate gana +2 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 9
        }
      },
      {
        "codigo": "EQ-09",
        "nombre": "Catalizador de Aeterna",
        "rareza": "Ancestral",
        "costo": "1 FA + 2 MR + 1 EK",
        "costo_recursos": {
          "FA": 1,
          "MR": 2,
          "EK": 1
        },
        "efecto": "Contra Jefes o Legendarios, gana +4 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 10
        }
      },
      {
        "codigo": "EQ-10",
        "nombre": "Armadura de Terracota",
        "rareza": "Basico",
        "costo": "2 MR + 1 MN",
        "costo_recursos": {
          "MR": 2,
          "MN": 1
        },
        "efecto": "La primera vez por ronda que pierdas contra una Bestia, pierde 2 recursos basicos menos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 11
        }
      },
      {
        "codigo": "EQ-11",
        "nombre": "Capa de Bruma",
        "rareza": "Basico",
        "costo": "2 MN + 1 EK",
        "costo_recursos": {
          "MN": 2,
          "EK": 1
        },
        "efecto": "La primera vez por ronda que pierdas contra una Bestia, no retrocedes.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 12
        }
      },
      {
        "codigo": "EQ-12",
        "nombre": "Escudo de Raiz",
        "rareza": "Basico",
        "costo": "3 MN",
        "costo_recursos": {
          "MN": 3
        },
        "efecto": "Cuando defiendes en PvP, gana +2 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 13
        }
      },
      {
        "codigo": "EQ-13",
        "nombre": "Brazal de Piedra",
        "rareza": "Basico",
        "costo": "2 MR",
        "costo_recursos": {
          "MR": 2
        },
        "efecto": "La primera vez por ronda que perderias MN o MR, evita hasta 2 de esos recursos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 14
        }
      },
      {
        "codigo": "EQ-14",
        "nombre": "Manto de Serenidad",
        "rareza": "Avanzado",
        "costo": "2 EK + 1 MN",
        "costo_recursos": {
          "EK": 2,
          "MN": 1
        },
        "efecto": "La primera vez por ronda que una Bestia te obligue a descartar una Resonancia, ignora ese descarte.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 15
        }
      },
      {
        "codigo": "EQ-15",
        "nombre": "Coraza Runica",
        "rareza": "Avanzado",
        "costo": "2 MR + 2 EK",
        "costo_recursos": {
          "MR": 2,
          "EK": 2
        },
        "efecto": "Una vez por ronda, ignora el efecto negativo de una cara 1 o 2 del Dado de Riesgo.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 16
        }
      },
      {
        "codigo": "EQ-16",
        "nombre": "Guardia del Libro",
        "rareza": "Avanzado",
        "costo": "2 MR + 2 EK",
        "costo_recursos": {
          "MR": 2,
          "EK": 2
        },
        "efecto": "Una vez por ronda, despues de perder un combate, roba 2 Resonancias y conserva 1; descarta la otra.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 17
        }
      },
      {
        "codigo": "EQ-17",
        "nombre": "Placa Ancestral",
        "rareza": "Ancestral",
        "costo": "1 FA + 2 MR",
        "costo_recursos": {
          "FA": 1,
          "MR": 2
        },
        "efecto": "La primera vez por ronda que pierdas contra una Bestia compleja o jefe, no pierdes recursos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 18
        }
      },
      {
        "codigo": "EQ-18",
        "nombre": "Velo de Aeterna",
        "rareza": "Ancestral",
        "costo": "1 FA + 2 EK",
        "costo_recursos": {
          "FA": 1,
          "EK": 2
        },
        "efecto": "Contra Jefes o Legendarios, puedes jugar hasta 2 Resonancias en ese combate. Este efecto es una excepcion al limite normal de 1 Resonancia por jugador por combate.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 19
        }
      },
      {
        "codigo": "EQ-19",
        "nombre": "Pico Runico",
        "rareza": "Basico",
        "costo": "2 MN + 1 MR",
        "costo_recursos": {
          "MN": 2,
          "MR": 1
        },
        "efecto": "Cuando recolectes MR, obten +2 MR adicionales. Maximo una vez por ronda.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 20
        }
      },
      {
        "codigo": "EQ-20",
        "nombre": "Botas Ligeras",
        "rareza": "Basico",
        "costo": "3 MN",
        "costo_recursos": {
          "MN": 3
        },
        "efecto": "Una vez por ronda, si llegas a una loseta Nivel 2 o superior, puedes moverte 1 loseta revelada adyacente adicional sin gastar accion.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 21
        }
      },
      {
        "codigo": "EQ-21",
        "nombre": "Brujula de Vael",
        "rareza": "Basico",
        "costo": "2 MN + 1 EK",
        "costo_recursos": {
          "MN": 2,
          "EK": 1
        },
        "efecto": "Antes de Explorar, mira 1 loseta oculta adyacente.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 22
        }
      },
      {
        "codigo": "EQ-22",
        "nombre": "Mochila Reforzada",
        "rareza": "Basico",
        "costo": "2 MN",
        "costo_recursos": {
          "MN": 2
        },
        "efecto": "Tu limite de mano aumenta a 7.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 23
        }
      },
      {
        "codigo": "EQ-23",
        "nombre": "Lampara de Ruinas",
        "rareza": "Avanzado",
        "costo": "2 MR + 1 MN",
        "costo_recursos": {
          "MR": 2,
          "MN": 1
        },
        "efecto": "La primera vez por ronda que explores una loseta Nivel 2, mira la primera carta del mazo de Bestias y puedes dejarla arriba o ponerla al fondo.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 24
        }
      },
      {
        "codigo": "EQ-24",
        "nombre": "Cuerda de Atalaya",
        "rareza": "Avanzado",
        "costo": "2 MN + 1 EK",
        "costo_recursos": {
          "MN": 2,
          "EK": 1
        },
        "efecto": "Una vez por ronda, despues de resolver una loseta, puedes moverte 1 loseta revelada adyacente.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 25
        }
      },
      {
        "codigo": "EQ-25",
        "nombre": "Kit de Artesano",
        "rareza": "Avanzado",
        "costo": "2 MN + 1 MR",
        "costo_recursos": {
          "MN": 2,
          "MR": 1
        },
        "efecto": "Tu primer Equipo basico que craftees cada ronda cuesta 1 recurso comun menos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 26
        }
      },
      {
        "codigo": "EQ-26",
        "nombre": "Taladro de Cristal",
        "rareza": "Ancestral",
        "costo": "3 MR + 1 EK",
        "costo_recursos": {
          "MR": 3,
          "EK": 1
        },
        "efecto": "Una vez por partida, la primera vez que obtengas FA mediante una loseta o al derrotar una Bestia despues de crear este Equipo, obten +1 FA adicional. No se activa con Mision ni Sintonia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 27
        }
      },
      {
        "codigo": "EQ-27",
        "nombre": "Mapa de las Derivas",
        "rareza": "Ancestral",
        "costo": "1 FA + 2 MN",
        "costo_recursos": {
          "FA": 1,
          "MN": 2
        },
        "efecto": "Antes de Explorar una loseta Nivel 3, mira hasta 2 losetas Nivel 3 ocultas adyacentes y elige cual explorar.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 28
        }
      },
      {
        "codigo": "EQ-28",
        "nombre": "Colgante de Armonia",
        "rareza": "Basico",
        "costo": "2 EK + 1 MR",
        "costo_recursos": {
          "EK": 2,
          "MR": 1
        },
        "efecto": "Tu primer vinculo de cada ronda cuesta 1 recurso comun menos. No reduce FA.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 29
        }
      },
      {
        "codigo": "EQ-29",
        "nombre": "Piedra de Calma",
        "rareza": "Basico",
        "costo": "2 EK",
        "costo_recursos": {
          "EK": 2
        },
        "efecto": "Despues de perder un PvP, roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 30
        }
      },
      {
        "codigo": "EQ-30",
        "nombre": "Amuleto de Raiz",
        "rareza": "Basico",
        "costo": "2 MN + 1 EK",
        "costo_recursos": {
          "MN": 2,
          "EK": 1
        },
        "efecto": "Al final de tu turno, si no combatiste, roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 31
        }
      },
      {
        "codigo": "EQ-31",
        "nombre": "Medallon del Eco",
        "rareza": "Basico",
        "costo": "2 MR",
        "costo_recursos": {
          "MR": 2
        },
        "efecto": "La primera vez por ronda que juegues una Resonancia +0, roba 1 Resonancia y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 32
        }
      },
      {
        "codigo": "EQ-32",
        "nombre": "Reliquia de Vinculo",
        "rareza": "Avanzado",
        "costo": "2 EK + 1 MN",
        "costo_recursos": {
          "EK": 2,
          "MN": 1
        },
        "efecto": "Tu primer Karmany Nivel 2 vinculado cada ronda cuesta 1 recurso comun menos. No reduce FA.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 33
        }
      },
      {
        "codigo": "EQ-33",
        "nombre": "Totem del Guardian",
        "rareza": "Avanzado",
        "costo": "2 EK + 2 MR",
        "costo_recursos": {
          "EK": 2,
          "MR": 2
        },
        "efecto": "Si tienes un Karmany Defensivo activo, gana +2 Poder contra Bestias.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 34
        }
      },
      {
        "codigo": "EQ-34",
        "nombre": "Sello del Santuario",
        "rareza": "Avanzado",
        "costo": "1 FA + 2 EK",
        "costo_recursos": {
          "FA": 1,
          "EK": 2
        },
        "efecto": "Contra Legendarios, gana +4 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 35
        }
      },
      {
        "codigo": "EQ-35",
        "nombre": "Fragmento del Libro",
        "rareza": "Ancestral",
        "costo": "1 FA + 2 EK",
        "costo_recursos": {
          "FA": 1,
          "EK": 2
        },
        "efecto": "Una vez por partida, despues de usar una Resonancia, devuelvela a tu mano en vez de descartarla.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 36
        }
      },
      {
        "codigo": "EQ-36",
        "nombre": "Corona de Resonancia",
        "rareza": "Ancestral",
        "costo": "1 FA + 2 EK + 1 MR",
        "costo_recursos": {
          "FA": 1,
          "EK": 2,
          "MR": 1
        },
        "efecto": "Al final de la partida, si tienes Libro III, gana +3 PL.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.11 Equipo - 36 cartas",
          "tabla_docx": 42,
          "fila_tabla": 37
        }
      }
    ],
    "resonancias": [
      {
        "codigo": "R-01",
        "nombre": "Impulso Luminico",
        "tipo": "Ataque",
        "valor": "+4",
        "uso": "Combate",
        "efecto": "Si ganas, recupera 2 EK.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "R-02",
        "nombre": "Golpe Salvaje",
        "tipo": "Ataque",
        "valor": "+6",
        "uso": "Combate",
        "efecto": "Despues del combate, descarta 1 carta de tu mano. Si tu Karmany no usa Dado de Riesgo, puedes lanzar el Dado de Riesgo 2.0; aplica resultados 1-6 completos. Ese dado no puede repetirse ni modificarse por otro efecto.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "R-03",
        "nombre": "Corte de Bruma",
        "tipo": "Ataque",
        "valor": "+4",
        "uso": "Combate",
        "efecto": "Si estas en una loseta revelada o explorada este turno, roba 2 Resonancias y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "R-04",
        "nombre": "Embate de Raiz",
        "tipo": "Ataque",
        "valor": "+3",
        "uso": "Combate",
        "efecto": "Si combates contra Bestia, gana +2 Poder adicional.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "R-05",
        "nombre": "Furia Controlada",
        "tipo": "Ataque",
        "valor": "+6",
        "uso": "PvP",
        "efecto": "Solo PvP legal. Si pierdes, descarta 1 Resonancia adicional de tu mano si tienes. Puedes lanzar Dado de Riesgo 2.0 aunque tu Karmany no sea Salvaje; aplica resultados 1-6 completos. No puede combinarse con otro efecto que permita Dado en este PvP.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "R-06",
        "nombre": "Chispa del Libro",
        "tipo": "Ataque",
        "valor": "+3",
        "uso": "Combate",
        "efecto": "Si tienes Libro II o III, roba 2 Resonancias y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "R-07",
        "nombre": "Golpe Certero",
        "tipo": "Ataque",
        "valor": "+4",
        "uso": "Combate",
        "efecto": "Carta segura de buen valor. Si esta carta te hace igualar exactamente la Defensa, roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "R-08",
        "nombre": "Resonancia Creciente",
        "tipo": "Ataque",
        "valor": "+3",
        "uso": "Combate",
        "efecto": "Si usas Karmany Estable, gana +2 Poder adicional.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 9
        }
      },
      {
        "codigo": "R-09",
        "nombre": "Ruptura Runica",
        "tipo": "Ataque",
        "valor": "+4",
        "uso": "Combate",
        "efecto": "Si ganas contra Bestia, obten +2 MR.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 10
        }
      },
      {
        "codigo": "R-10",
        "nombre": "Pulso de Batalla",
        "tipo": "Ataque",
        "valor": "+4",
        "uso": "Combate",
        "efecto": "En PvP, si el rival jugo una Resonancia en este combate, gana +2 Poder adicional; si no jugo Resonancia, gana +1 Poder adicional.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 11
        }
      },
      {
        "codigo": "R-11",
        "nombre": "Destello Final",
        "tipo": "Ataque",
        "valor": "+8",
        "uso": "Combate",
        "efecto": "Solo puedes usarla en ronda 6 o 7. No puede usarse contra Aeterna. Despues descarta 2 recursos basicos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 12
        }
      },
      {
        "codigo": "R-12",
        "nombre": "Ira del Santuario",
        "tipo": "Ataque",
        "valor": "+5",
        "uso": "Combate",
        "efecto": "Contra Jefes o Legendario, gana +3 Poder adicional.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 13
        }
      },
      {
        "codigo": "R-13",
        "nombre": "Defensa Instintiva",
        "tipo": "Defensa",
        "valor": "+3",
        "uso": "Combate",
        "efecto": "Si pierdes, no retrocedes.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 14
        }
      },
      {
        "codigo": "R-14",
        "nombre": "Guardia de Raiz",
        "tipo": "Defensa",
        "valor": "+0",
        "uso": "Reaccion",
        "efecto": "Si pierdes contra Bestia, no pierdes recursos basicos. Si evita al menos 1 recurso perdido, roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 15
        }
      },
      {
        "codigo": "R-15",
        "nombre": "Reflejo Karmico",
        "tipo": "Defensa",
        "valor": "+3",
        "uso": "Combate",
        "efecto": "Si pierdes PvP, el rival no puede robar carta ni asimilar carta. Si pierdes el PvP, roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 16
        }
      },
      {
        "codigo": "R-16",
        "nombre": "Escudo Breve",
        "tipo": "Defensa",
        "valor": "+4",
        "uso": "Combate",
        "efecto": "Si pierdes, reduce la penalizacion en hasta 2 recursos basicos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 17
        }
      },
      {
        "codigo": "R-17",
        "nombre": "Paso Cubierto",
        "tipo": "Defensa",
        "valor": "+0",
        "uso": "Reaccion",
        "efecto": "Juega al sufrir un retroceso: evita ese retroceso y despues puedes moverte 1 loseta revelada adyacente.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 18
        }
      },
      {
        "codigo": "R-18",
        "nombre": "Calma Interior",
        "tipo": "Defensa",
        "valor": "+0",
        "uso": "Reaccion",
        "efecto": "Cancela el descarte de 1 Resonancia provocado por derrota. Si cancelas ese descarte, roba 1 Resonancia y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 19
        }
      },
      {
        "codigo": "R-19",
        "nombre": "Piel de Bruma",
        "tipo": "Defensa",
        "valor": "+0",
        "uso": "Reaccion",
        "efecto": "Juega cuando pierdas un combate: no retrocedes.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 20
        }
      },
      {
        "codigo": "R-20",
        "nombre": "Ultima Defensa",
        "tipo": "Defensa",
        "valor": "+5",
        "uso": "Combate",
        "efecto": "Si pierdes de todos modos, roba 2 Resonancias y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 21
        }
      },
      {
        "codigo": "R-21",
        "nombre": "Paso Silencioso",
        "tipo": "Exploracion",
        "valor": "+0",
        "uso": "Reaccion",
        "efecto": "Juega antes de un combate obligatorio contra Bestia para evitarlo. No funciona contra Jefes ni Legendarios.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 22
        }
      },
      {
        "codigo": "R-22",
        "nombre": "Mirada del Sendero",
        "tipo": "Exploracion",
        "valor": "+0",
        "uso": "Exploracion",
        "efecto": "Mira 1 loseta oculta adyacente antes de explorar. Si es Nivel 1, puedes mirar otra Nivel 1 adyacente. Despues roba 1 Resonancia y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 23
        }
      },
      {
        "codigo": "R-23",
        "nombre": "Visita Segura",
        "tipo": "Exploracion",
        "valor": "+0",
        "uso": "Movimiento",
        "efecto": "Despues de usar Mover para entrar en una loseta revelada nueva para ti, roba 2 Resonancias y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 24
        }
      },
      {
        "codigo": "R-24",
        "nombre": "Avance Ligero",
        "tipo": "Exploracion",
        "valor": "+0",
        "uso": "Movimiento",
        "efecto": "Muevete 1 loseta revelada adicional. Si terminas en una loseta Nivel 2 o superior, roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 25
        }
      },
      {
        "codigo": "R-25",
        "nombre": "Rastreo de Vael",
        "tipo": "Exploracion",
        "valor": "+2",
        "uso": "Exploracion",
        "efecto": "Si revelas Nivel 2, puedes mirar la primera Bestia antes de combatir. Si combates esa Bestia, gana +2 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 26
        }
      },
      {
        "codigo": "R-26",
        "nombre": "Eco del Bosque",
        "tipo": "Exploracion",
        "valor": "+0",
        "uso": "Exploracion",
        "efecto": "Al explorar Nivel 1, recolecta 2 MN adicionales. Si ya estas en Nivel 2 o superior, puedes ganar 1 EK en vez de esos MN.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 27
        }
      },
      {
        "codigo": "R-27",
        "nombre": "Brujula Espiritual",
        "tipo": "Exploracion",
        "valor": "+0",
        "uso": "Exploracion",
        "efecto": "Antes de Explorar, mira una loseta Nivel 3 oculta adyacente. Si es Santuario, roba 1 Resonancia; si no, roba 1 Resonancia y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 28
        }
      },
      {
        "codigo": "R-28",
        "nombre": "Camino Abierto",
        "tipo": "Exploracion",
        "valor": "+2",
        "uso": "Exploracion",
        "efecto": "Despues de explorar, puedes moverte a una loseta revelada adyacente.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 29
        }
      },
      {
        "codigo": "R-29",
        "nombre": "Pulso de Vinculo",
        "tipo": "Vinculo",
        "valor": "+2",
        "uso": "Combate/Vinculo",
        "efecto": "Si usas esta carta al derrotar un Karmany, paga 1 EK menos para vincularlo.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 30
        }
      },
      {
        "codigo": "R-30",
        "nombre": "Llamado Sereno",
        "tipo": "Vinculo",
        "valor": "+0",
        "uso": "Vinculo",
        "efecto": "Mira 3 Karmany del mazo compatible con tu nivel actual; revela 1 y devuelve los otros abajo. Si no revelas o no puedes revelar un Karmany, gana 1 EK.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 31
        }
      },
      {
        "codigo": "R-31",
        "nombre": "Cambio de Guardia",
        "tipo": "Vinculo",
        "valor": "+0",
        "uso": "Reaccion",
        "efecto": "Antes de combatir, cambia tu Karmany activo por uno en reserva sin gastar accion. El nuevo Karmany gana +1 Poder en este combate.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 32
        }
      },
      {
        "codigo": "R-32",
        "nombre": "Resonancia Compartida",
        "tipo": "Vinculo",
        "valor": "+2",
        "uso": "Combate",
        "efecto": "Si tu Karmany fue vinculado esta ronda, gana +2 Poder adicional.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 33
        }
      },
      {
        "codigo": "R-33",
        "nombre": "Marca de Confianza",
        "tipo": "Vinculo",
        "valor": "+0",
        "uso": "Vinculo",
        "efecto": "Al vincular un Karmany, paga 1 recurso comun menos. No reduce FA. Despues roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 34
        }
      },
      {
        "codigo": "R-34",
        "nombre": "Eco de Compania",
        "tipo": "Vinculo",
        "valor": "+0",
        "uso": "Final de turno",
        "efecto": "Si tienes 2 o mas Karmany, roba 2 Resonancias y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 35
        }
      },
      {
        "codigo": "R-35",
        "nombre": "Contraimpulso",
        "tipo": "Reaccion",
        "valor": "+2",
        "uso": "Reaccion PvP",
        "efecto": "Despues de que el rival juegue Resonancia, juega esta carta y gana +2 Poder adicional.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 36
        }
      },
      {
        "codigo": "R-36",
        "nombre": "Mano Rapida",
        "tipo": "Reaccion",
        "valor": "+0",
        "uso": "Reaccion",
        "efecto": "Cuando un rival intente robar carta de tu mano o asimilar carta, descarta esta carta para cancelar ese efecto. Si cancelas el efecto, roba 1 Resonancia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 37
        }
      },
      {
        "codigo": "R-37",
        "nombre": "Instinto de Caza",
        "tipo": "Reaccion",
        "valor": "+0",
        "uso": "Combate",
        "efecto": "En un combate contra Bestia, gana +2 Poder.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 38
        }
      },
      {
        "codigo": "R-38",
        "nombre": "Reserva Oculta",
        "tipo": "Reaccion",
        "valor": "+0",
        "uso": "Reaccion",
        "efecto": "Despues de descartar recursos basicos por una derrota, roba 1 Resonancia y descarta 1.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 39
        }
      },
      {
        "codigo": "R-39",
        "nombre": "Destino Cambiante",
        "tipo": "Reaccion",
        "valor": "+0",
        "uso": "Reaccion",
        "efecto": "Despues de lanzar Dado de Riesgo 2.0, repite el dado, convierte un resultado 1 en 3, o cancela el descarte de la cara 2. Si repites, debes quedarte con el nuevo resultado. No puede combinarse con Anillo del Eco en el mismo combate.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 40
        }
      },
      {
        "codigo": "R-40",
        "nombre": "Ultimo Aliento",
        "tipo": "Reaccion",
        "valor": "+4",
        "uso": "Reaccion",
        "efecto": "Si estas perdiendo un combate por 4 o menos, juega esta carta para sumar +4 Poder. Alternativamente, puedes lanzar Dado de Riesgo 2.0 aunque tu Karmany no sea Salvaje; ese dado no puede repetirse ni modificarse por otro efecto.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.12 Resonancias - 40 cartas",
          "tabla_docx": 43,
          "fila_tabla": 41
        }
      }
    ],
    "losetas": [
      {
        "codigo": "I-01",
        "nombre": "Refugio del Valle Jade",
        "nivel": "Inicio",
        "grupo_mapa": "base",
        "funcion": "Inicio equilibrado",
        "iconos": "Material Natural",
        "al_explorar": "No otorga recurso automatico al comenzar. El jugador inicia aqui solo con recursos comunes.",
        "bonificacion_entrada": "Obten 1 MN.",
        "uso_posterior": "Recolectar 2 Material Natural.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 MN. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.2 Losetas de Inicio",
          "tabla_docx": 33,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "I-02",
        "nombre": "Campamento del Rio Bruma",
        "nivel": "Inicio",
        "grupo_mapa": "base",
        "funcion": "Inicio tactico",
        "iconos": "Esencia Karmica",
        "al_explorar": "No otorga recurso automatico al comenzar. La manipulacion de Resonancia se obtiene mediante Uso posterior.",
        "bonificacion_entrada": "Obten 1 EK.",
        "uso_posterior": "Recolectar 2 Esencia Karmica.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 EK. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.2 Losetas de Inicio",
          "tabla_docx": 33,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "I-03",
        "nombre": "Puesto Rocoso",
        "nivel": "Inicio",
        "grupo_mapa": "base",
        "funcion": "Inicio de crafteo fisico",
        "iconos": "Mineral Runico",
        "al_explorar": "No otorga recurso automatico al comenzar. La ventaja de crafteo se aplica mediante Uso posterior.",
        "bonificacion_entrada": "Obten 1 MR.",
        "uso_posterior": "Recolectar 2 Mineral Runico.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 MR. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.2 Losetas de Inicio",
          "tabla_docx": 33,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "I-04",
        "nombre": "Sendero del Primer Vinculo",
        "nivel": "Inicio",
        "grupo_mapa": "base",
        "funcion": "Inicio flexible",
        "iconos": "MN / EK",
        "al_explorar": "No otorga recurso automatico al comenzar. Su flexibilidad se aplica en el uso posterior.",
        "bonificacion_entrada": "Obten 1 MN o 1 EK.",
        "uso_posterior": "Recolectar 2 MN o 2 EK.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 MN o 1 EK. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.2 Losetas de Inicio",
          "tabla_docx": 33,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "N1-01",
        "nombre": "Bosque de Raices",
        "nivel": "Nivel 1",
        "grupo_mapa": "base",
        "funcion": "Recoleccion de MN",
        "iconos": "Material Natural",
        "al_explorar": "Elige: recolecta 2 MN; o roba 2 Resonancias y descarta 1.",
        "bonificacion_entrada": "Obten 1 MN.",
        "uso_posterior": "Recolectar 2 MN.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 MN. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.3 Losetas Nivel 1 base",
          "tabla_docx": 34,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "N1-02",
        "nombre": "Mina Pequena",
        "nivel": "Nivel 1",
        "grupo_mapa": "base",
        "funcion": "Recoleccion de MR",
        "iconos": "Mineral Runico",
        "al_explorar": "Elige: recolecta 2 MR; o mira 2 cartas de Equipo, deja 1 visible y devuelve la otra abajo.",
        "bonificacion_entrada": "Obten 1 MR.",
        "uso_posterior": "Recolectar 2 MR.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 MR. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.3 Losetas Nivel 1 base",
          "tabla_docx": 34,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "N1-03",
        "nombre": "Arroyo Karmico",
        "nivel": "Nivel 1",
        "grupo_mapa": "base",
        "funcion": "Recoleccion de EK",
        "iconos": "Esencia Karmica",
        "al_explorar": "Elige: recolecta 2 EK; o roba 2 Resonancias y descarta 1.",
        "bonificacion_entrada": "Obten 1 EK.",
        "uso_posterior": "Recolectar 2 EK.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 EK. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.3 Losetas Nivel 1 base",
          "tabla_docx": 34,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "N1-04",
        "nombre": "Campamento Antiguo",
        "nivel": "Nivel 1",
        "grupo_mapa": "base",
        "funcion": "Interactuar: crafteo basico",
        "iconos": "Taller / MN",
        "al_explorar": "Elige: craftea 1 Equipo basico pagando su costo normal; o recolecta 2 MN.",
        "bonificacion_entrada": "Mira 1 carta de Equipo del mazo; dejala arriba o abajo.",
        "uso_posterior": "Craftear 1 Equipo basico o recolectar 2 MN.",
        "limite": "No permite craftear Equipo avanzado o ancestral.",
        "campo_entrada_y_limite_original": "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo. Limite: No permite craftear Equipo avanzado o ancestral.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.3 Losetas Nivel 1 base",
          "tabla_docx": 34,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "N1-05",
        "nombre": "Sendero Verde",
        "nivel": "Nivel 1",
        "grupo_mapa": "base",
        "funcion": "Bestia Basica / senda",
        "iconos": "Bestia / MN / Movimiento",
        "al_explorar": "Elige: revela 1 Bestia Basica y combatela; o recolecta 2 MN.",
        "bonificacion_entrada": "+1 Poder contra tu proxima Bestia este turno.",
        "uso_posterior": "Enfrentar 1 Bestia Basica o moverte 1 loseta revelada adyacente.",
        "limite": "Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "campo_entrada_y_limite_original": "Entrada: +1 Poder contra tu proxima Bestia este turno. Limite: Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.3 Losetas Nivel 1 base",
          "tabla_docx": 34,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "N1-06",
        "nombre": "Claro de Resonancia",
        "nivel": "Nivel 1",
        "grupo_mapa": "base",
        "funcion": "Cartas de Resonancia",
        "iconos": "Resonancia / EK",
        "al_explorar": "Elige: roba 3 Resonancias y descarta 1; o recolecta 2 EK.",
        "bonificacion_entrada": "Roba 1 Resonancia y descarta 1.",
        "uso_posterior": "Robar 1 Resonancia y descartar 1.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Roba 1 Resonancia y descarta 1. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.3 Losetas Nivel 1 base",
          "tabla_docx": 34,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "N1-07",
        "nombre": "Ruinas del Eco",
        "nivel": "Nivel 1",
        "grupo_mapa": "base",
        "funcion": "Bestia Basica / recurso flexible",
        "iconos": "Bestia / MR / EK",
        "al_explorar": "Elige: revela 1 Bestia Basica y combatela; o recolecta 2 MR o 2 EK.",
        "bonificacion_entrada": "Obten 1 MR o 1 EK.",
        "uso_posterior": "Enfrentar 1 Bestia Basica o recolectar 2 MR o 2 EK.",
        "limite": "Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 MR o 1 EK. Limite: Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.3 Losetas Nivel 1 base",
          "tabla_docx": 34,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "N1-08",
        "nombre": "Puente de Musgo",
        "nivel": "Nivel 1",
        "grupo_mapa": "base",
        "funcion": "Vinculo guiado N1 / conexion",
        "iconos": "Karmany / Movimiento",
        "al_explorar": "Mira 2 Karmany N1, elige 1 y dejalo visible aqui; el otro va al fondo. Alternativamente, mira una loseta N2 adyacente sin revelarla.",
        "bonificacion_entrada": "Mira la primera carta de Karmany N1; dejala arriba o abajo.",
        "uso_posterior": "Vinculo guiado N1: mira 2 Karmany N1, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese en su lugar.",
        "limite": "Vinculo guiado maximo 1 vez por turno.",
        "campo_entrada_y_limite_original": "Entrada: Mira la primera carta de Karmany N1; dejala arriba o abajo. Limite: Vinculo guiado maximo 1 vez por turno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.3 Losetas Nivel 1 base",
          "tabla_docx": 34,
          "fila_tabla": 9
        }
      },
      {
        "codigo": "N1-09",
        "nombre": "Pradera de Luma",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Movimiento / informacion",
        "iconos": "Movimiento / Ojo",
        "al_explorar": "Elige: muevete 1 loseta revelada adyacente; o mira una loseta Nivel 2 adyacente sin revelarla.",
        "bonificacion_entrada": "Mira 1 loseta oculta adyacente.",
        "uso_posterior": "Moverte 1 loseta revelada o mirar una loseta oculta adyacente.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Mira 1 loseta oculta adyacente. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "N1-10",
        "nombre": "Pozo de Bruma",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Resonancia / EK",
        "iconos": "EK / Resonancia",
        "al_explorar": "Elige: recolecta 2 EK; o roba 2 Resonancias y descarta 1.",
        "bonificacion_entrada": "Roba 1 Resonancia y descarta 1.",
        "uso_posterior": "Recolectar 2 EK o robar 1 Resonancia y descartar 1.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Roba 1 Resonancia y descarta 1. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "N1-11",
        "nombre": "Rocas del Alba",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Mineral / conversion",
        "iconos": "MR",
        "al_explorar": "Elige: recolecta 2 MR; o cambia 2 MN por 2 MR.",
        "bonificacion_entrada": "Obten 1 MR.",
        "uso_posterior": "Recolectar 2 MR.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 MR. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "N1-12",
        "nombre": "Sendero Partido",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Movimiento / informacion",
        "iconos": "Movimiento / Ojo",
        "al_explorar": "Elige: muevete a una loseta revelada adyacente; o mira una loseta Nivel 2 adyacente.",
        "bonificacion_entrada": "Mira 1 loseta oculta adyacente.",
        "uso_posterior": "Moverte 1 loseta revelada o mirar una loseta oculta adyacente.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Mira 1 loseta oculta adyacente. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "N1-13",
        "nombre": "Refugio Menor",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Vinculo guiado N1 / refugio",
        "iconos": "Karmany / MN",
        "al_explorar": "Elige: mira 2 Karmany N1, deja 1 visible y devuelve el otro al fondo; o recolecta 2 MN.",
        "bonificacion_entrada": "Mira la primera carta de Karmany N1; dejala arriba o abajo.",
        "uso_posterior": "Vinculo guiado N1: mira 2 Karmany N1, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 MN.",
        "limite": "Vinculo guiado maximo 1 vez por turno.",
        "campo_entrada_y_limite_original": "Entrada: Mira la primera carta de Karmany N1; dejala arriba o abajo. Limite: Vinculo guiado maximo 1 vez por turno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "N1-14",
        "nombre": "Hierbas de Vael",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Bestia Basica / preparacion tactica",
        "iconos": "Bestia / MN / Resonancia",
        "al_explorar": "Elige: revela 1 Bestia Basica y combatela; o recolecta 2 MN.",
        "bonificacion_entrada": "+1 Poder contra tu proxima Bestia este turno.",
        "uso_posterior": "Enfrentar 1 Bestia Basica o robar 2 Resonancias y descartar 1.",
        "limite": "Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "campo_entrada_y_limite_original": "Entrada: +1 Poder contra tu proxima Bestia este turno. Limite: Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "N1-15",
        "nombre": "Taller Improvisado",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Interactuar: crafteo basico",
        "iconos": "Taller / MN",
        "al_explorar": "Elige: craftea 1 Equipo basico pagando costo normal; o recolecta 2 MN.",
        "bonificacion_entrada": "Mira 1 carta de Equipo del mazo; dejala arriba o abajo.",
        "uso_posterior": "Craftear 1 Equipo basico o recolectar 2 MN.",
        "limite": "No permite Equipo avanzado ni ancestral.",
        "campo_entrada_y_limite_original": "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo. Limite: No permite Equipo avanzado ni ancestral.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "N1-16",
        "nombre": "Fuente Serena",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Resonancia / EK",
        "iconos": "EK / Resonancia",
        "al_explorar": "Elige: roba 2 Resonancias y descarta 1; o recolecta 2 EK.",
        "bonificacion_entrada": "Roba 1 Resonancia y descarta 1.",
        "uso_posterior": "Recolectar 2 EK o robar 2 Resonancias y descartar 1.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Roba 1 Resonancia y descarta 1. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 9
        }
      },
      {
        "codigo": "N1-17",
        "nombre": "Colina de Guardia",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Bestia Basica / informacion",
        "iconos": "Bestia / Ojo / MR",
        "al_explorar": "Elige: revela 1 Bestia Basica y combatela; o mira una loseta Nivel 2 adyacente sin revelarla.",
        "bonificacion_entrada": "Mira 1 loseta oculta adyacente.",
        "uso_posterior": "Enfrentar 1 Bestia Basica o recolectar 2 MR.",
        "limite": "Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "campo_entrada_y_limite_original": "Entrada: Mira 1 loseta oculta adyacente. Limite: Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 10
        }
      },
      {
        "codigo": "N1-18",
        "nombre": "Cruce de Raices",
        "nivel": "Nivel 1",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Conexion / recurso",
        "iconos": "MN",
        "al_explorar": "Elige: recolecta 2 MN, 2 MR o 2 EK.",
        "bonificacion_entrada": "Obten 1 recurso comun a eleccion.",
        "uso_posterior": "Recolectar 2 MN.",
        "limite": "Uso posterior solo da MN; Al explorar y Entrada permiten recurso flexible.",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 recurso comun a eleccion. Limite: Uso posterior solo da MN; Al explorar y Entrada permiten recurso flexible.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.4 Losetas Nivel 1 adicionales mapa 41",
          "tabla_docx": 35,
          "fila_tabla": 11
        }
      },
      {
        "codigo": "N2-01",
        "nombre": "Nido de Bruma",
        "nivel": "Nivel 2",
        "grupo_mapa": "base",
        "funcion": "Bestia Media / EK",
        "iconos": "Bestia / EK",
        "al_explorar": "Elige: revela 1 Bestia Media y combatela; o recolecta 2 EK.",
        "bonificacion_entrada": "+1 Poder contra tu proxima Bestia Media o superior este turno.",
        "uso_posterior": "Enfrentar 1 Bestia Media o recolectar 2 EK.",
        "limite": "Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "campo_entrada_y_limite_original": "Entrada: +1 Poder contra tu proxima Bestia Media o superior este turno. Limite: Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.5 Losetas Nivel 2 base",
          "tabla_docx": 36,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "N2-02",
        "nombre": "Bosque de Vinculo",
        "nivel": "Nivel 2",
        "grupo_mapa": "base",
        "funcion": "Vinculo guiado N2",
        "iconos": "Karmany / EK",
        "al_explorar": "Elige: mira 2 Karmany N2, deja 1 visible y devuelve el otro al fondo; o recolecta 2 EK.",
        "bonificacion_entrada": "Mira la primera carta de Karmany N2; dejala arriba o abajo.",
        "uso_posterior": "Vinculo guiado N2: mira 2 Karmany N2, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 EK.",
        "limite": "Vinculo guiado maximo 1 vez por turno.",
        "campo_entrada_y_limite_original": "Entrada: Mira la primera carta de Karmany N2; dejala arriba o abajo. Limite: Vinculo guiado maximo 1 vez por turno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.5 Losetas Nivel 2 base",
          "tabla_docx": 36,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "N2-03",
        "nombre": "Ruinas del Eco",
        "nivel": "Nivel 2",
        "grupo_mapa": "base",
        "funcion": "Bestia Media / Resonancia",
        "iconos": "Bestia / EK / Resonancia",
        "al_explorar": "Elige: revela 1 Bestia Media y combatela; si la derrotas, roba 2 Resonancias y conserva 1; o recolecta 2 EK.",
        "bonificacion_entrada": "Roba 1 Resonancia y descarta 1.",
        "uso_posterior": "Enfrentar 1 Bestia Media o robar 2 Resonancias y conservar 1; descarta la otra.",
        "limite": "Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "campo_entrada_y_limite_original": "Entrada: Roba 1 Resonancia y descarta 1. Limite: Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.5 Losetas Nivel 2 base",
          "tabla_docx": 36,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "N2-04",
        "nombre": "Atalaya Exterior",
        "nivel": "Nivel 2",
        "grupo_mapa": "base",
        "funcion": "Posicion estrategica / PvP inicial",
        "iconos": "Duelo / Legado",
        "al_explorar": "Elige: roba 1 Resonancia y mira una loseta N3 adyacente; o si hay jugador adyacente, puedes iniciar Duelo.",
        "bonificacion_entrada": "+1 Poder en tu proximo PvP este turno; si no hay rival legal, roba 1 y descarta 1 Resonancia.",
        "uso_posterior": "Mirar una loseta oculta adyacente o iniciar Duelo contra jugador en la misma loseta o adyacente.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: +1 Poder en tu proximo PvP este turno; si no hay rival legal, roba 1 y descarta 1 Resonancia. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.5 Losetas Nivel 2 base",
          "tabla_docx": 36,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "N2-05",
        "nombre": "Paso de Cristal",
        "nivel": "Nivel 2",
        "grupo_mapa": "base",
        "funcion": "Crafteo avanzado / mineral",
        "iconos": "MR / Taller",
        "al_explorar": "Elige: recolecta 2 MR y mira 1 carta del mercado de Equipo; o craftea 1 Equipo Basico pagando su costo.",
        "bonificacion_entrada": "Mira 1 carta de Equipo del mazo; dejala arriba o abajo.",
        "uso_posterior": "Recolectar 2 MR o craftear 1 Equipo Basico/Avanzado si puedes pagar.",
        "limite": "Maximo 1 crafteo por turno desde esta loseta.",
        "campo_entrada_y_limite_original": "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo. Limite: Maximo 1 crafteo por turno desde esta loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.5 Losetas Nivel 2 base",
          "tabla_docx": 36,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "N2-06",
        "nombre": "Santuario Quebrado",
        "nivel": "Nivel 2",
        "grupo_mapa": "base",
        "funcion": "Vinculo guiado N2 / EK",
        "iconos": "Karmany / EK",
        "al_explorar": "Elige: mira 2 Karmany N2, deja 1 visible y devuelve el otro al fondo; o recolecta 2 EK.",
        "bonificacion_entrada": "Mira la primera carta de Karmany N2; dejala arriba o abajo.",
        "uso_posterior": "Vinculo guiado N2: mira 2 Karmany N2, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 EK.",
        "limite": "Vinculo guiado maximo 1 vez por turno.",
        "campo_entrada_y_limite_original": "Entrada: Mira la primera carta de Karmany N2; dejala arriba o abajo. Limite: Vinculo guiado maximo 1 vez por turno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.5 Losetas Nivel 2 base",
          "tabla_docx": 36,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "N2-07",
        "nombre": "Garganta del Aullido",
        "nivel": "Nivel 2",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Bestia Media / mano",
        "iconos": "Bestia / Resonancia",
        "al_explorar": "Elige: revela 1 Bestia Media y combatela; o roba 2 Resonancias y descarta 1.",
        "bonificacion_entrada": "+1 Poder contra tu proxima Bestia Media o superior este turno.",
        "uso_posterior": "Enfrentar 1 Bestia Media o robar 2 Resonancias y descartar 1.",
        "limite": "Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "campo_entrada_y_limite_original": "Entrada: +1 Poder contra tu proxima Bestia Media o superior este turno. Limite: Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.6 Losetas Nivel 2 adicionales mapa 41",
          "tabla_docx": 37,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "N2-08",
        "nombre": "Refugio de Karmany",
        "nivel": "Nivel 2",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Vinculo guiado N2",
        "iconos": "Karmany / EK",
        "al_explorar": "Elige: mira 2 Karmany N2, deja 1 visible y devuelve el otro al fondo; o recolecta 2 EK.",
        "bonificacion_entrada": "Mira la primera carta de Karmany N2; dejala arriba o abajo.",
        "uso_posterior": "Vinculo guiado N2: mira 2 Karmany N2, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 EK.",
        "limite": "Vinculo guiado maximo 1 vez por turno; no reduce FA.",
        "campo_entrada_y_limite_original": "Entrada: Mira la primera carta de Karmany N2; dejala arriba o abajo. Limite: Vinculo guiado maximo 1 vez por turno; no reduce FA.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.6 Losetas Nivel 2 adicionales mapa 41",
          "tabla_docx": 37,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "N2-09",
        "nombre": "Mercado de Ruinas",
        "nivel": "Nivel 2",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Interactuar: Equipo / mercado",
        "iconos": "Equipo / Taller",
        "al_explorar": "Elige: mira 2 cartas de Equipo, deja 1 visible; o craftea 1 Equipo basico.",
        "bonificacion_entrada": "Mira 1 carta de Equipo del mazo; dejala arriba o abajo.",
        "uso_posterior": "Craftear 1 Equipo basico o renovar 1 carta del mercado de Equipo.",
        "limite": "Solo 1 crafteo por turno.",
        "campo_entrada_y_limite_original": "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo. Limite: Solo 1 crafteo por turno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.6 Losetas Nivel 2 adicionales mapa 41",
          "tabla_docx": 37,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "N2-10",
        "nombre": "Puente de Atalaya",
        "nivel": "Nivel 2",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Posicion / N3",
        "iconos": "Movimiento / Ojo",
        "al_explorar": "Elige: muevete 1 loseta revelada; o mira una loseta Nivel 3 adyacente.",
        "bonificacion_entrada": "Mira 1 loseta N3 oculta adyacente.",
        "uso_posterior": "Moverte 1 loseta revelada o mirar una loseta oculta adyacente.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Mira 1 loseta N3 oculta adyacente. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.6 Losetas Nivel 2 adicionales mapa 41",
          "tabla_docx": 37,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "N2-11",
        "nombre": "Nido Salvaje",
        "nivel": "Nivel 2",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Bestia Media / Resonancia",
        "iconos": "Bestia / Resonancia",
        "al_explorar": "Elige: revela 1 Bestia Media y combatela; o roba 2 Resonancias y descarta 1.",
        "bonificacion_entrada": "+1 Poder contra tu proxima Bestia Media o superior este turno.",
        "uso_posterior": "Enfrentar 1 Bestia Media o robar 2 Resonancias y descartar 1.",
        "limite": "Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "campo_entrada_y_limite_original": "Entrada: +1 Poder contra tu proxima Bestia Media o superior este turno. Limite: Si la Bestia no es derrotada, permanece bloqueando la loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.6 Losetas Nivel 2 adicionales mapa 41",
          "tabla_docx": 37,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "N2-12",
        "nombre": "Obelisco Menor",
        "nivel": "Nivel 2",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Interactuar: Libro / EK",
        "iconos": "Interactuar: Libro / EK",
        "al_explorar": "Elige: recolecta 2 EK; o mejora tu Libro pagando su costo normal.",
        "bonificacion_entrada": "Obten 1 EK.",
        "uso_posterior": "Recolectar 2 EK o mejorar Libro.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Obten 1 EK. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.6 Losetas Nivel 2 adicionales mapa 41",
          "tabla_docx": 37,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "N3-01",
        "nombre": "Arena de Ruinas",
        "nivel": "Nivel 3 / Centro",
        "grupo_mapa": "base",
        "funcion": "PvP / Resonancia",
        "iconos": "Duelo / Legado / Resonancia",
        "al_explorar": "Elige: inicia Duelo contra un jugador en la misma loseta o adyacente; o roba 3 Resonancias, conserva 2 y descarta 1.",
        "bonificacion_entrada": "Roba 1 Resonancia y descarta 1.",
        "uso_posterior": "Iniciar Duelo contra jugador en la misma loseta o adyacente; o robar 2 Resonancias, conservar 1 y descartar 1.",
        "limite": "Si pierdes un Duelo iniciado desde esta loseta, el ganador puede elegir recompensa PvP normal y ademas hacerte retroceder 1 loseta.",
        "campo_entrada_y_limite_original": "Entrada: Roba 1 Resonancia y descarta 1. Limite: Si pierdes un Duelo iniciado desde esta loseta, el ganador puede elegir recompensa PvP normal y ademas hacerte retroceder 1 loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.7 Losetas Nivel 3 base y Legendaria",
          "tabla_docx": 38,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "N3-02",
        "nombre": "Forja Antigua",
        "nivel": "Nivel 3 / Centro",
        "grupo_mapa": "base",
        "funcion": "Interactuar: Equipo avanzado / mejora de Libro",
        "iconos": "Taller / Mejora / MR",
        "al_explorar": "Elige: craftea 1 Equipo avanzado o ancestral pagando su costo; o roba 3 cartas de Equipo y elige 1 para mercado/crafteo.",
        "bonificacion_entrada": "Mira 1 carta de Equipo del mazo; dejala arriba o abajo.",
        "uso_posterior": "Craftear 1 Equipo avanzado o ancestral; mejorar Libro si tienes recursos; o pagar 2 recursos comunes para obtener 1 FA.",
        "limite": "La conversion 2 recursos comunes -> 1 FA puede hacerse maximo una vez por jugador por partida. Maximo 1 crafteo por turno desde esta loseta.",
        "campo_entrada_y_limite_original": "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo. Limite: La conversion 2 recursos comunes -> 1 FA puede hacerse maximo una vez por jugador por partida. Maximo 1 crafteo por turno desde esta loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.7 Losetas Nivel 3 base y Legendaria",
          "tabla_docx": 38,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "N3-03",
        "nombre": "Cueva de Cristal Ancestral",
        "nivel": "Nivel 3 / Centro",
        "grupo_mapa": "base",
        "funcion": "Bestia Compleja / Fragmento Ancestral",
        "iconos": "Bestia / FA / MR",
        "al_explorar": "Elige: revela 1 Bestia Compleja y combatela; si la derrotas obtienes +1 FA; o recolecta 1 FA; o recolecta 2 MR y roba 2 Resonancias y descarta 1.",
        "bonificacion_entrada": "+1 Poder contra tu proxima Bestia Compleja, Jefe o Legendaria este turno.",
        "uso_posterior": "Enfrentar 1 Bestia Compleja, recolectar 2 MR o recolectar 1 FA.",
        "limite": "Maximo 1 FA por jugador por ronda desde esta loseta.",
        "campo_entrada_y_limite_original": "Entrada: +1 Poder contra tu proxima Bestia Compleja, Jefe o Legendaria este turno. Limite: Maximo 1 FA por jugador por ronda desde esta loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.7 Losetas Nivel 3 base y Legendaria",
          "tabla_docx": 38,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "L-01",
        "nombre": "Santuario de Aeterna",
        "nivel": "Santuario / Centro",
        "grupo_mapa": "base",
        "funcion": "Desafio final / Aeterna Draconis",
        "iconos": "Legendario / Libro / FA / Legado",
        "al_explorar": "Si no cumples requisitos, roba 2 Resonancias y descarta 1. Si cumples, puedes enfrentar a Aeterna Draconis pagando 1 FA o prepararte robando 3 Resonancias y descartando 1.",
        "bonificacion_entrada": "Si ya usaste Sintonia del Santuario, roba 1 Resonancia y descarta 1; si no, Sintonia reemplaza esta bonificacion.",
        "uso_posterior": "Intentar Legendario si cumples requisitos; Sintonizar con Aeterna una vez por partida; o, si el Legendario ya fue derrotado, recolectar 2 EK una vez por ronda.",
        "limite": "Requiere Libro III, 1 FA disponible para intento, ronda 6 o 7 en mapa 22 / 8 o 9 en mapa 41 y Karmany activo. Solo puede derrotarse una vez por partida.",
        "campo_entrada_y_limite_original": "Entrada: Si ya usaste Sintonia del Santuario, roba 1 Resonancia y descarta 1; si no, Sintonia reemplaza esta bonificacion. Limite: Requiere Libro III, 1 FA disponible para intento, ronda 6 o 7 en mapa 22 / 8 o 9 en mapa 41 y Karmany activo. Solo puede derrotarse una vez por partida.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.7 Losetas Nivel 3 base y Legendaria",
          "tabla_docx": 38,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "N3-04",
        "nombre": "Puerta del Santuario",
        "nivel": "Nivel 3",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Resonancia / preparacion final",
        "iconos": "Resonancia",
        "al_explorar": "Roba 3 Resonancias, conserva 2 y descarta 1.",
        "bonificacion_entrada": "Roba 1 Resonancia y descarta 1.",
        "uso_posterior": "Roba 2 Resonancias, conserva 1 y descarta 1.",
        "limite": "-",
        "campo_entrada_y_limite_original": "Entrada: Roba 1 Resonancia y descarta 1. Limite: -",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.8 Losetas Nivel 3 adicionales mapa 41",
          "tabla_docx": 39,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "N3-05",
        "nombre": "Santuario del Eco Ancestral",
        "nivel": "Nivel 3",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Vinculo guiado N3",
        "iconos": "Karmany / Resonancia",
        "al_explorar": "Mira 2 Karmany N3, elige 1 y dejalo visible aqui; el otro va al fondo.",
        "bonificacion_entrada": "Mira la primera carta de Karmany N3; dejala arriba o abajo.",
        "uso_posterior": "Vinculo guiado N3: mira 2 Karmany N3, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese.",
        "limite": "Vinculo guiado maximo 1 vez por turno.",
        "campo_entrada_y_limite_original": "Entrada: Mira la primera carta de Karmany N3; dejala arriba o abajo. Limite: Vinculo guiado maximo 1 vez por turno.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.8 Losetas Nivel 3 adicionales mapa 41",
          "tabla_docx": 39,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "N3-06",
        "nombre": "Fisura Ancestral",
        "nivel": "Nivel 3",
        "grupo_mapa": "mapa_41_adicional",
        "funcion": "Bestia Compleja / FA",
        "iconos": "Bestia / FA",
        "al_explorar": "Elige: revela 1 Bestia Compleja y combatela; o recolecta 1 FA descartando 2 cartas de tu mano.",
        "bonificacion_entrada": "+1 Poder contra tu proxima Bestia Compleja, Jefe o Legendaria este turno.",
        "uso_posterior": "Enfrentar 1 Bestia Compleja o recolectar 1 FA descartando 2 cartas.",
        "limite": "Maximo 1 FA por jugador por ronda desde esta loseta.",
        "campo_entrada_y_limite_original": "Entrada: +1 Poder contra tu proxima Bestia Compleja, Jefe o Legendaria este turno. Limite: Maximo 1 FA por jugador por ronda desde esta loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.8 Losetas Nivel 3 adicionales mapa 41",
          "tabla_docx": 39,
          "fila_tabla": 4
        }
      }
    ],
    "objetivos_publicos": [
      {
        "codigo": "OP-E01",
        "nombre": "Cartografo Experto",
        "familia": "Exploracion",
        "condicion": "Ser el primer jugador en visitar 5 losetas distintas.",
        "recompensa": "3 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "OP-E02",
        "nombre": "Explorador de Ruinas",
        "familia": "Exploracion",
        "condicion": "Ser el primer jugador en revelar 4 losetas durante la partida.",
        "recompensa": "3 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "OP-E03",
        "nombre": "Caminante de Vael",
        "familia": "Exploracion",
        "condicion": "Ser el primer jugador en entrar mediante Mover en 3 losetas reveladas distintas.",
        "recompensa": "3 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "OP-D01",
        "nombre": "Primer Vinculo",
        "familia": "Desarrollo",
        "condicion": "Ser el primer jugador en vincular 1 Karmany no inicial.",
        "recompensa": "3 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "OP-D02",
        "nombre": "Forja Consistente",
        "familia": "Desarrollo",
        "condicion": "Ser el primer jugador con 3 Equipos equipados.",
        "recompensa": "4 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "OP-D03",
        "nombre": "Libro Despierto",
        "familia": "Desarrollo",
        "condicion": "Ser el primer jugador en mejorar a Libro II y tener 1 Karmany en reserva.",
        "recompensa": "4 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "OP-C01",
        "nombre": "Cazador de Bruma",
        "familia": "Confrontacion",
        "condicion": "Ser el primer jugador en derrotar 3 Bestias.",
        "recompensa": "4 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "OP-C02",
        "nombre": "Mano Resonante",
        "familia": "Confrontacion",
        "condicion": "Ser el primer jugador en jugar 3 Resonancias en combates distintos.",
        "recompensa": "4 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 9
        }
      },
      {
        "codigo": "OP-C03",
        "nombre": "Duelista del Eco",
        "familia": "Confrontacion",
        "condicion": "Ser el primer jugador en ganar 1 PvP desde ronda 2 o posterior.",
        "recompensa": "4 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 10
        }
      },
      {
        "codigo": "OP-A01",
        "nombre": "Dominio Territorial",
        "familia": "Ancestral",
        "condicion": "Ser el primer jugador en entrar a 2 losetas Nivel 3 distintas.",
        "recompensa": "5 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 11
        }
      },
      {
        "codigo": "OP-A02",
        "nombre": "Rumbo al Santuario",
        "familia": "Ancestral",
        "condicion": "Ser el primer jugador en llegar al Santuario con Libro II o superior.",
        "recompensa": "4 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 12
        }
      },
      {
        "codigo": "OP-A03",
        "nombre": "Preparacion Final",
        "familia": "Ancestral",
        "condicion": "Ser el primer jugador en terminar su turno con Libro II o superior, 2 Equipos y 1 FA.",
        "recompensa": "5 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.13 Objetivos Publicos - set completo",
          "tabla_docx": 44,
          "fila_tabla": 13
        }
      }
    ],
    "misiones_entrenador": [
      {
        "codigo": "ME-A1",
        "codigo_impreso": "ME-A1*",
        "recomendada_primera_partida": true,
        "entrenador": "Alderion",
        "nombre": "Cartografo del Primer Eco",
        "condicion": "Revela 3 losetas y entra al menos una vez en Nivel 2 o superior.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "ME-A2",
        "codigo_impreso": "ME-A2",
        "recomendada_primera_partida": false,
        "entrenador": "Alderion",
        "nombre": "Mapa de Legado",
        "condicion": "Revela 2 losetas y mejora tu Libro a Nivel II.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "ME-L1",
        "codigo_impreso": "ME-L1*",
        "recomendada_primera_partida": true,
        "entrenador": "Lyra",
        "nombre": "Vinculos del Camino",
        "condicion": "Vincula 2 Karmany no iniciales.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "ME-L2",
        "codigo_impreso": "ME-L2",
        "recomendada_primera_partida": false,
        "entrenador": "Lyra",
        "nombre": "Guardian de Dos Ecos",
        "condicion": "Vincula al menos 1 Karmany Nivel 2 y mejora tu Libro a Nivel II.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "ME-D1",
        "codigo_impreso": "ME-D1*",
        "recomendada_primera_partida": true,
        "entrenador": "Dorian",
        "nombre": "Rival de Vael",
        "condicion": "Gana 1 PvP y derrota 1 Bestia en rondas distintas.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "ME-D2",
        "codigo_impreso": "ME-D2",
        "recomendada_primera_partida": false,
        "entrenador": "Dorian",
        "nombre": "Duelo Preparado",
        "condicion": "Gana 1 PvP y termina un turno con Libro II o superior.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "ME-N1",
        "codigo_impreso": "ME-N1*",
        "recomendada_primera_partida": true,
        "entrenador": "Nara",
        "nombre": "Forja Personal",
        "condicion": "Termina tu turno con 2 Equipos equipados y Libro II o superior.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "ME-N2",
        "codigo_impreso": "ME-N2",
        "recomendada_primera_partida": false,
        "entrenador": "Nara",
        "nombre": "Arsenal Escalonado",
        "condicion": "Crea al menos 1 Equipo Basico y 1 Equipo Avanzado durante la partida.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 9
        }
      },
      {
        "codigo": "ME-M1",
        "codigo_impreso": "ME-M1*",
        "recomendada_primera_partida": true,
        "entrenador": "Maelis",
        "nombre": "Resonancia Decisiva",
        "condicion": "Gana 2 combates en los que hayas jugado una Resonancia.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 10
        }
      },
      {
        "codigo": "ME-M2",
        "codigo_impreso": "ME-M2",
        "recomendada_primera_partida": false,
        "entrenador": "Maelis",
        "nombre": "Eco Transformado",
        "condicion": "Gana 1 combate usando una Resonancia +0 modificada por un efecto y mejora tu Libro a Nivel II.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 11
        }
      },
      {
        "codigo": "ME-K1",
        "codigo_impreso": "ME-K1*",
        "recomendada_primera_partida": true,
        "entrenador": "Kael",
        "nombre": "Cazador del Umbral",
        "condicion": "Derrota 2 Bestias; al menos una debe ser Media o superior.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 12
        }
      },
      {
        "codigo": "ME-K2",
        "codigo_impreso": "ME-K2",
        "recomendada_primera_partida": false,
        "entrenador": "Kael",
        "nombre": "Camino del Cazador",
        "condicion": "Derrota 1 Bestia Media o superior y entra a una loseta Nivel 3.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 13
        }
      },
      {
        "codigo": "ME-S1",
        "codigo_impreso": "ME-S1*",
        "recomendada_primera_partida": true,
        "entrenador": "Saira",
        "nombre": "Cartografia Viva",
        "condicion": "Visita 5 losetas distintas e incluye al menos una N2 y una N3.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 14
        }
      },
      {
        "codigo": "ME-S2",
        "codigo_impreso": "ME-S2",
        "recomendada_primera_partida": false,
        "entrenador": "Saira",
        "nombre": "Ruta al Centro",
        "condicion": "Explora 2 losetas y entra al Santuario de Aeterna.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 15
        }
      },
      {
        "codigo": "ME-O1",
        "codigo_impreso": "ME-O1*",
        "recomendada_primera_partida": true,
        "entrenador": "Oryn",
        "nombre": "Apuesta Victoriosa",
        "condicion": "Gana 2 combates en los que hayas lanzado el Dado de Riesgo.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 16
        }
      },
      {
        "codigo": "ME-O2",
        "codigo_impreso": "ME-O2",
        "recomendada_primera_partida": false,
        "entrenador": "Oryn",
        "nombre": "Riesgo Calculado",
        "condicion": "Lanza el Dado de Riesgo en 3 combates y mejora tu Libro a Nivel II.",
        "recompensa": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "16.14 Misiones de Entrenador - 16 cartas",
          "tabla_docx": 45,
          "fila_tabla": 17
        }
      }
    ]
  },
  "referencias": {
    "componentes_fisicos": [
      {
        "nombre": "Tableros de jugador",
        "cantidad_recomendada_literal": "4",
        "uso": "Gestionar Entrenador, Karmany activo/reserva, Equipos, recursos, Libro, PL y los 5 Hitos de Progresion.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 2
        }
      },
      {
        "nombre": "Cartas de Entrenador",
        "cantidad_recomendada_literal": "8",
        "uso": "Definen estilo de juego, 1 pasiva, 1 activa y una bonificacion inicial simple.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 3
        }
      },
      {
        "nombre": "Cartas de Karmany",
        "cantidad_recomendada_literal": "28",
        "uso": "Incluyen 8 iniciales, Karmany de Nivel 1, 2, 3 y Aeterna como Legendario.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 4
        }
      },
      {
        "nombre": "Cartas de Bestia",
        "cantidad_recomendada_literal": "24",
        "uso": "Rivales PvE: basicas, medias, complejas y jefes.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 5
        }
      },
      {
        "nombre": "Cartas de Equipo",
        "cantidad_recomendada_literal": "36",
        "uso": "Objetos basicos, avanzados y ancestrales que modifican posicionamiento y combate.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 6
        }
      },
      {
        "nombre": "Cartas de Resonancia",
        "cantidad_recomendada_literal": "40",
        "uso": "Cartas tacticas para modificar combate, mano, dado y acciones.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 7
        }
      },
      {
        "nombre": "Objetivos Publicos base",
        "cantidad_recomendada_literal": "9",
        "uso": "Tres familias base: Exploracion, Desarrollo y Confrontacion. En mapa 22 se revela 1 Objetivo aleatorio de cada familia.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 8
        }
      },
      {
        "nombre": "Misiones de Entrenador",
        "cantidad_recomendada_literal": "16",
        "uso": "Dos por cada Entrenador. Cada jugador elige 1 en secreto; la marcada con * es la recomendada para primera partida.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 9
        }
      },
      {
        "nombre": "Objetivos Ancestrales mapa 41",
        "cantidad_recomendada_literal": "3",
        "uso": "Familia avanzada exclusiva del mapa 41; se revela 1 al inicio junto a las tres familias base.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 10
        }
      },
      {
        "nombre": "Losetas de mapa",
        "cantidad_recomendada_literal": "41",
        "uso": "Mapa compacto usa 22; mapa 41 usa el set completo. Cada loseta distingue Al explorar, Bonificacion de entrada y Uso posterior.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 11
        }
      },
      {
        "nombre": "Dado de Riesgo 2.0",
        "cantidad_recomendada_literal": "1",
        "uso": "D6 especial para Karmany Salvajes o efectos que lo permitan.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 12
        }
      },
      {
        "nombre": "Dado de Instinto",
        "cantidad_recomendada_literal": "1",
        "uso": "D6 para Bestias, Jefes, Karmany no vinculados enfrentados y Aeterna. Ajusta Defensa; no se usa en PvP.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 13
        }
      },
      {
        "nombre": "Tokens de recursos",
        "cantidad_recomendada_literal": "MN, MR, EK, FA",
        "uso": "Material Natural, Mineral Runico, Esencia Karmica y Fragmento Ancestral.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 14
        }
      },
      {
        "nombre": "Marcadores de PL",
        "cantidad_recomendada_literal": "Suficientes",
        "uso": "Registrar Puntos de Legado durante la partida.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 15
        }
      },
      {
        "nombre": "Marcadores de Libro",
        "cantidad_recomendada_literal": "4 sets I-II-III",
        "uso": "Indicar el nivel de Libro de cada jugador.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 16
        }
      },
      {
        "nombre": "Meeples/standees",
        "cantidad_recomendada_literal": "4",
        "uso": "Ubicacion de jugadores en el mapa.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 17
        }
      },
      {
        "nombre": "Tablero central de mesa",
        "cantidad_recomendada_literal": "1",
        "uso": "Alberga mazos, descartes, losetas, reserva de recursos, mercado de Equipo, Objetivos Publicos y zona de Misiones de Entrenador. Debe incluir iconos de que colocar en cada zona.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 18
        }
      },
      {
        "nombre": "Cartas de ayuda rapida",
        "cantidad_recomendada_literal": "4",
        "uso": "Resumen de turno, acciones, combate, PvP, limite de mano y estados. Una por jugador.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 19
        }
      },
      {
        "nombre": "Cartas guia de Entrenador",
        "cantidad_recomendada_literal": "8",
        "uso": "Indican plan recomendado, primeras rondas y ruta de victoria de cada Entrenador.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 20
        }
      },
      {
        "nombre": "Tokens de Agotado",
        "cantidad_recomendada_literal": "8",
        "uso": "Marcan Karmany no iniciales derrotados hasta el inicio del siguiente turno de su jugador.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 21
        }
      },
      {
        "nombre": "Tokens de Bestia bloqueando",
        "cantidad_recomendada_literal": "8",
        "uso": "Marcan losetas bloqueadas por Bestias reveladas.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 22
        }
      },
      {
        "nombre": "Tokens de Tregua",
        "cantidad_recomendada_literal": "4",
        "uso": "Recuerdan que el mismo atacante no puede atacar al mismo jugador otra vez en esa ronda.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 23
        }
      },
      {
        "nombre": "Hoja de sugerencias para primera partida",
        "cantidad_recomendada_literal": "1",
        "uso": "Guia no puntuable con hitos recomendados para principiantes. No se coloca como sistema de puntuacion en mesa.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 24
        }
      },
      {
        "nombre": "Marcadores de Karmany visible",
        "cantidad_recomendada_literal": "8",
        "uso": "Opcional para recordar que un Karmany revelado por Llamar o loseta queda disponible hasta el final del proximo turno del revelador.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Componentes - Lista maestra de componentes",
          "tabla_docx": 4,
          "fila_tabla": 25
        }
      }
    ],
    "recursos": [
      {
        "codigo": "MN",
        "nombre": "Material Natural",
        "funcion": "Vinculos basicos, Equipo fisico, posicionamiento de naturaleza.",
        "disponibilidad": "Comun",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Recursos oficiales",
          "tabla_docx": 5,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "MR",
        "nombre": "Mineral Runico",
        "funcion": "Equipo, Libro, construcciones, defensa.",
        "disponibilidad": "Comun",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Recursos oficiales",
          "tabla_docx": 5,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "EK",
        "nombre": "Esencia Karmica",
        "funcion": "Vincular Karmany, Resonancias, Libro, efectos misticos.",
        "disponibilidad": "Comun",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Recursos oficiales",
          "tabla_docx": 5,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "FA",
        "nombre": "Fragmento Ancestral",
        "funcion": "Libro III, Karmany Nivel 3, Equipo ancestral, Aeterna, contenido avanzado.",
        "disponibilidad": "Raro",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "2. Recursos oficiales",
          "tabla_docx": 5,
          "fila_tabla": 5
        }
      }
    ],
    "libro": [
      {
        "nivel": "Libro I",
        "capacidad_efecto": "1 Karmany activo + 1 en reserva.",
        "costo": "Inicial",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "5. Costos y efectos del Libro v0.74",
          "tabla_docx": 12,
          "fila_tabla": 2
        }
      },
      {
        "nivel": "Libro II",
        "capacidad_efecto": "1 Karmany activo + 2 en reserva. Una vez por ronda, en combate, roba 2 Resonancias y elige 1 para usar o descartar.",
        "costo": "2 MR + 3 EK",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "5. Costos y efectos del Libro v0.74",
          "tabla_docx": 12,
          "fila_tabla": 3
        }
      },
      {
        "nivel": "Libro III",
        "capacidad_efecto": "1 Karmany activo + 2 en reserva. Conserva el efecto de Libro II. Permite enfrentar Legendarios, da +2 Poder contra Bestias complejas o legendarias y, al alcanzarlo por primera vez, ganas 3 PL.",
        "costo": "3 MR + 3 EK + 2 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "5. Costos y efectos del Libro v0.74",
          "tabla_docx": 12,
          "fila_tabla": 4
        }
      }
    ],
    "dados": {
      "instinto": [
        {
          "Resultado D6": "1 - Expuesta",
          "Ajuste a Defensa": "-2 Defensa",
          "Lectura rapida": "Ventana clara para atacar.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Instinto",
            "tabla_docx": 16,
            "fila_tabla": 2
          }
        },
        {
          "Resultado D6": "2 - Vacilante",
          "Ajuste a Defensa": "-1 Defensa",
          "Lectura rapida": "Ligera ventaja del jugador.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Instinto",
            "tabla_docx": 16,
            "fila_tabla": 3
          }
        },
        {
          "Resultado D6": "3 - Estable",
          "Ajuste a Defensa": "+0 Defensa",
          "Lectura rapida": "Sin cambio.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Instinto",
            "tabla_docx": 16,
            "fila_tabla": 4
          }
        },
        {
          "Resultado D6": "4 - Estable",
          "Ajuste a Defensa": "+0 Defensa",
          "Lectura rapida": "Sin cambio.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Instinto",
            "tabla_docx": 16,
            "fila_tabla": 5
          }
        },
        {
          "Resultado D6": "5 - En guardia",
          "Ajuste a Defensa": "+1 Defensa",
          "Lectura rapida": "Exige un poco mas de preparacion.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Instinto",
            "tabla_docx": 16,
            "fila_tabla": 6
          }
        },
        {
          "Resultado D6": "6 - Feroz",
          "Ajuste a Defensa": "+2 Defensa",
          "Lectura rapida": "Pico defensivo de la criatura.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Instinto",
            "tabla_docx": 16,
            "fila_tabla": 7
          }
        }
      ],
      "riesgo": [
        {
          "Resultado D6": "1 - Colapso leve",
          "Efecto": "-3 Poder.",
          "Lectura de diseno": "Fallo claro, pero no destruye por completo la jugada. Mantiene tension sin castigo excesivo.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Riesgo 2.0",
            "tabla_docx": 17,
            "fila_tabla": 2
          }
        },
        {
          "Resultado D6": "2 - Fatiga de mano",
          "Efecto": "Descarta 1 carta de tu mano despues del combate.",
          "Lectura de diseno": "Castiga planificacion y mano, no Poder. Puede doler mas en jugadores tacticos.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Riesgo 2.0",
            "tabla_docx": 17,
            "fila_tabla": 3
          }
        },
        {
          "Resultado D6": "3 - Bloqueo",
          "Efecto": "+0 Poder. Sin penalizacion adicional.",
          "Lectura de diseno": "No hay dano, pero tampoco castigo.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Riesgo 2.0",
            "tabla_docx": 17,
            "fila_tabla": 4
          }
        },
        {
          "Resultado D6": "4 - Chispa Inestable",
          "Efecto": "+0 Poder. Roba 1 Resonancia y descarta 1 despues del combate.",
          "Lectura de diseno": "Compensa con filtrado de mano, no con dano.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Riesgo 2.0",
            "tabla_docx": 17,
            "fila_tabla": 5
          }
        },
        {
          "Resultado D6": "5 - Impacto Critico",
          "Efecto": "+7 Poder.",
          "Lectura de diseno": "Pocas probabilidades, dano considerable.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Riesgo 2.0",
            "tabla_docx": 17,
            "fila_tabla": 6
          }
        },
        {
          "Resultado D6": "6 - Ruptura Karmica",
          "Efecto": "+10 Poder. Si ganas, puedes ganar +1 PL o +2 recursos basicos.",
          "Lectura de diseno": "Resultado explosivo, ideal para jugadas memorables.",
          "fuente": {
            "documento": "Libro de Reglas v0.74",
            "seccion": "8. Dado de Riesgo 2.0",
            "tabla_docx": 17,
            "fila_tabla": 7
          }
        }
      ]
    },
    "puntuacion": [
      {
        "fuente_puntos": "Bestia basica",
        "puntuacion": "1 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 2
        }
      },
      {
        "fuente_puntos": "Bestia media",
        "puntuacion": "2 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 3
        }
      },
      {
        "fuente_puntos": "Bestia compleja",
        "puntuacion": "3 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 4
        }
      },
      {
        "fuente_puntos": "Jefe",
        "puntuacion": "5 a 6 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 5
        }
      },
      {
        "fuente_puntos": "Aeterna / Legendaria",
        "puntuacion": "8 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 6
        }
      },
      {
        "fuente_puntos": "PvP ganado",
        "puntuacion": "2 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 7
        }
      },
      {
        "fuente_puntos": "Objetivo Publico",
        "puntuacion": "3 a 5 PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 8
        }
      },
      {
        "fuente_puntos": "Mision de Entrenador",
        "puntuacion": "4 PL + 1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 9
        }
      },
      {
        "fuente_puntos": "Libro III alcanzado",
        "puntuacion": "3 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 10
        }
      },
      {
        "fuente_puntos": "Primer Karmany N2 vinculado",
        "puntuacion": "1 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 11
        }
      },
      {
        "fuente_puntos": "Primer Karmany N3 vinculado",
        "puntuacion": "2 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 12
        }
      },
      {
        "fuente_puntos": "Primer Equipo Avanzado creado",
        "puntuacion": "1 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 13
        }
      },
      {
        "fuente_puntos": "Primer Equipo Ancestral creado",
        "puntuacion": "2 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 14
        }
      }
    ],
    "hitos_progresion": [
      {
        "fuente_puntos": "Libro III alcanzado",
        "puntuacion": "3 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 10
        }
      },
      {
        "fuente_puntos": "Primer Karmany N2 vinculado",
        "puntuacion": "1 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 11
        }
      },
      {
        "fuente_puntos": "Primer Karmany N3 vinculado",
        "puntuacion": "2 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 12
        }
      },
      {
        "fuente_puntos": "Primer Equipo Avanzado creado",
        "puntuacion": "1 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 13
        }
      },
      {
        "fuente_puntos": "Primer Equipo Ancestral creado",
        "puntuacion": "2 PL, una vez por jugador",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "9. Puntuacion recomendada v0.74",
          "tabla_docx": 19,
          "fila_tabla": 14
        }
      }
    ],
    "guia_aprendizaje_no_puntuable": [
      {
        "codigo": "LEG-01",
        "nombre": "Primer Equipo",
        "objetivo": "Intenta: crea tu primer Equipo.",
        "puntuacion": "Sin PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.5 Guia de aprendizaje para primera partida - sin puntuacion",
          "tabla_docx": 29,
          "fila_tabla": 2
        }
      },
      {
        "codigo": "LEG-02",
        "nombre": "Primer Vínculo",
        "objetivo": "Intenta: vincula tu primer Karmany no inicial.",
        "puntuacion": "Sin PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.5 Guia de aprendizaje para primera partida - sin puntuacion",
          "tabla_docx": 29,
          "fila_tabla": 3
        }
      },
      {
        "codigo": "LEG-03",
        "nombre": "Primera Bestia",
        "objetivo": "Intenta: derrota tu primera Bestia.",
        "puntuacion": "Sin PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.5 Guia de aprendizaje para primera partida - sin puntuacion",
          "tabla_docx": 29,
          "fila_tabla": 4
        }
      },
      {
        "codigo": "LEG-04",
        "nombre": "Libro II",
        "objetivo": "Intenta: mejora tu Libro a Nivel II.",
        "puntuacion": "Sin PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.5 Guia de aprendizaje para primera partida - sin puntuacion",
          "tabla_docx": 29,
          "fila_tabla": 5
        }
      },
      {
        "codigo": "LEG-05",
        "nombre": "Primer Llamado",
        "objetivo": "Intenta: usa Llamar Karmany por primera vez.",
        "puntuacion": "Sin PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.5 Guia de aprendizaje para primera partida - sin puntuacion",
          "tabla_docx": 29,
          "fila_tabla": 6
        }
      },
      {
        "codigo": "LEG-06",
        "nombre": "Primera Resonancia",
        "objetivo": "Intenta: juega tu primera Resonancia en combate.",
        "puntuacion": "Sin PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.5 Guia de aprendizaje para primera partida - sin puntuacion",
          "tabla_docx": 29,
          "fila_tabla": 7
        }
      },
      {
        "codigo": "LEG-07",
        "nombre": "Primer FA",
        "objetivo": "Intenta: consigue tu primer FA.",
        "puntuacion": "Sin PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.5 Guia de aprendizaje para primera partida - sin puntuacion",
          "tabla_docx": 29,
          "fila_tabla": 8
        }
      },
      {
        "codigo": "LEG-08",
        "nombre": "Primera N3",
        "objetivo": "Intenta: entra por primera vez a una loseta Nivel 3.",
        "puntuacion": "Sin PL",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.5 Guia de aprendizaje para primera partida - sin puntuacion",
          "tabla_docx": 29,
          "fila_tabla": 9
        }
      }
    ],
    "guias_entrenador": [
      {
        "entrenador": "Alderion",
        "primeras_dos_rondas": "Explora, mira losetas y evita azar.",
        "ruta_victoria": "Objetivos de exploracion, informacion y recursos flexibles.",
        "consejo": "No busques pelear de inmediato; convierte mapa abierto en objetivos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "13. Como jugar tu Entrenador",
          "tabla_docx": 24,
          "fila_tabla": 2
        }
      },
      {
        "entrenador": "Lyra",
        "primeras_dos_rondas": "Prepara EK y usa Llamar. Una vez por ronda puedes buscar y vincular dentro de la misma accion.",
        "ruta_victoria": "Vinculo, N2/N3 y Libro III.",
        "consejo": "Ahorra acciones con tu especialidad; no necesitas depender siempre de una loseta de Vinculo guiado.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "13. Como jugar tu Entrenador",
          "tabla_docx": 24,
          "fila_tabla": 3
        }
      },
      {
        "entrenador": "Dorian",
        "primeras_dos_rondas": "Prepara mano y acercate a rivales con igual o mas PL desde ronda 2.",
        "ruta_victoria": "PvP, presion y Objetivos de confrontacion.",
        "consejo": "Tu primer PvP de la ronda gana +3 Poder; cambia de rival cuando la Tregua cierre un objetivo.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "13. Como jugar tu Entrenador",
          "tabla_docx": 24,
          "fila_tabla": 4
        }
      },
      {
        "entrenador": "Nara",
        "primeras_dos_rondas": "Crea Basicos sin Taller y avanza hacia N2 para abrir Equipos Avanzados.",
        "ruta_victoria": "3 Equipos, Equipo Ancestral y desarrollo.",
        "consejo": "El Ancestral sigue necesitando Forja; reserva FA para el cierre.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "13. Como jugar tu Entrenador",
          "tabla_docx": 24,
          "fila_tabla": 5
        }
      },
      {
        "entrenador": "Maelis",
        "primeras_dos_rondas": "Roba y filtra Resonancias; guarda una +0 para convertirla en +4.",
        "ruta_victoria": "Combate tactico y control de mano.",
        "consejo": "Espera la tirada de Instinto antes de decidir que Resonancia gastar.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "13. Como jugar tu Entrenador",
          "tabla_docx": 24,
          "fila_tabla": 6
        }
      },
      {
        "entrenador": "Kael",
        "primeras_dos_rondas": "Caza Basicas/Medias y convierte recompensas en progreso.",
        "ruta_victoria": "PvE, Jefes y ruta a Aeterna.",
        "consejo": "Tu +2 funciona hasta Legendarias; prepara Libro, N3 y Equipo antes del intento.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "13. Como jugar tu Entrenador",
          "tabla_docx": 24,
          "fila_tabla": 7
        }
      },
      {
        "entrenador": "Saira",
        "primeras_dos_rondas": "Muevete, entra a losetas nuevas y mira niveles superiores.",
        "ruta_victoria": "Posicionamiento, exploracion por niveles y objetivos de mapa.",
        "consejo": "Gana tempo visitando niveles y losetas que otros ignoran.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "13. Como jugar tu Entrenador",
          "tabla_docx": 24,
          "fila_tabla": 8
        }
      },
      {
        "entrenador": "Oryn",
        "primeras_dos_rondas": "Prepara mano antes de arriesgar. Usa tu activa cuando una tirada mala destruiria el plan.",
        "ruta_victoria": "Dado de Riesgo y combates explosivos.",
        "consejo": "Una vez por ronda puedes tratar 1-2 como 3 en el dado habilitado por tu activa.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "13. Como jugar tu Entrenador",
          "tabla_docx": 24,
          "fila_tabla": 9
        }
      }
    ],
    "modos_mapa": [
      {
        "modo": "Compacto 22",
        "losetas": "22",
        "rondas": "7",
        "objetivos_publicos": "3",
        "uso_recomendado": "Recomendado para 2-3 jugadores o partida rapida con 4.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "3. Modos de mapa v0.74",
          "tabla_docx": 7,
          "fila_tabla": 2
        }
      },
      {
        "modo": "Compacto extendido",
        "losetas": "22",
        "rondas": "8",
        "objetivos_publicos": "3",
        "uso_recomendado": "Mas desarrollo sin usar mapa grande.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "3. Modos de mapa v0.74",
          "tabla_docx": 7,
          "fila_tabla": 3
        }
      },
      {
        "modo": "Estandar 41",
        "losetas": "41",
        "rondas": "8",
        "objetivos_publicos": "4",
        "uso_recomendado": "Modo recomendado para 4 jugadores que ya conocen las reglas.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "3. Modos de mapa v0.74",
          "tabla_docx": 7,
          "fila_tabla": 4
        }
      },
      {
        "modo": "Estandar casual 41",
        "losetas": "41",
        "rondas": "9",
        "objetivos_publicos": "4",
        "uso_recomendado": "Modo recomendado para 4 jugadores nuevos o poco experimentados.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "3. Modos de mapa v0.74",
          "tabla_docx": 7,
          "fila_tabla": 5
        }
      }
    ],
    "distribucion_mapa_41": [
      {
        "zona_cantidad": "N1 - 18 losetas",
        "distribucion": "8 economia/recurso; 4 fuentes de Bestia Basica; 2 crafteo basico; 2 Vinculo guiado N1; 2 movimiento/informacion.",
        "seteo": "En mapa 41 reparte las 4 fuentes de Bestia Basica entre los cuatro sectores. Separa los 2 Talleres y los 2 Vinculos para que no queden concentrados en un solo sector. Bonificacion de entrada no cambia la aleatoriedad: premia viajar entre losetas reveladas, no su posicion fija.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.2 Distribucion funcional y garantias del mapa 41",
          "tabla_docx": 26,
          "fila_tabla": 2
        }
      },
      {
        "zona_cantidad": "N2 - 12 losetas",
        "distribucion": "4 fuentes de Bestia Media; 3 Vinculo guiado N2; 2 crafteo/desarrollo; 1 PvP; 1 Libro/recurso; 1 movimiento/informacion.",
        "seteo": "Distribuye las 4 fuentes de Bestia Media alrededor del anillo. Los 2 accesos de crafteo deben quedar separados y los 3 Vinculos no deben quedar todos contiguos.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.2 Distribucion funcional y garantias del mapa 41",
          "tabla_docx": 26,
          "fila_tabla": 3
        }
      },
      {
        "zona_cantidad": "N3 - 6 losetas",
        "distribucion": "2 Bestia Compleja/FA; 1 Vinculo guiado N3; 1 Forja avanzada/FA; 1 PvP; 1 Resonancia/preparacion final.",
        "seteo": "Mantiene las seis funciones alrededor del anillo interior. La Forja convierte 2 recursos comunes en 1 FA una vez por jugador; N3 sigue siendo zona de cierre, no de farmeo comun.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.2 Distribucion funcional y garantias del mapa 41",
          "tabla_docx": 26,
          "fila_tabla": 4
        }
      },
      {
        "zona_cantidad": "Centro - 1 loseta",
        "distribucion": "Santuario de Aeterna.",
        "seteo": "Permanece como climax unico. Aeterna conserva sus requisitos y Defensa.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "14.2 Distribucion funcional y garantias del mapa 41",
          "tabla_docx": 26,
          "fila_tabla": 5
        }
      }
    ],
    "aeterna": [
      {
        "campo": "Requisitos",
        "regla": "Libro III, 1 FA disponible para pagar el intento, ronda 6 o 7 en mapa base / ronda 8 o 9 en mapa 41, estar en Santuario de Aeterna y tener Karmany activo.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "8. Aeterna Draconis v0.74",
          "tabla_docx": 18,
          "fila_tabla": 2
        }
      },
      {
        "campo": "Defensa",
        "regla": "26 base; lanza Dado de Instinto (24 a 28 efectiva).",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "8. Aeterna Draconis v0.74",
          "tabla_docx": 18,
          "fila_tabla": 3
        }
      },
      {
        "campo": "Costo de intento",
        "regla": "1 FA",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "8. Aeterna Draconis v0.74",
          "tabla_docx": 18,
          "fila_tabla": 4
        }
      },
      {
        "campo": "Recompensa",
        "regla": "8 PL + 1 Equipo ancestral o roba 3 Resonancias y conserva 2.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "8. Aeterna Draconis v0.74",
          "tabla_docx": 18,
          "fila_tabla": 5
        }
      },
      {
        "campo": "Derrota",
        "regla": "Pierdes el FA usado, descarta 2 recursos basicos de tu eleccion, descartas 1 Resonancia y retrocedes 1 loseta.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "8. Aeterna Draconis v0.74",
          "tabla_docx": 18,
          "fila_tabla": 6
        }
      },
      {
        "campo": "Limite",
        "regla": "Solo puede ser derrotada una vez por partida. No da victoria automatica.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "8. Aeterna Draconis v0.74",
          "tabla_docx": 18,
          "fila_tabla": 7
        }
      },
      {
        "campo": "Accion especial",
        "regla": "Sintonizar con Aeterna: una vez por partida por jugador, si estas en el Santuario y no enfrentas a Aeterna, puedes usar 1 accion para robar 3 Resonancias, conservar 1 y descartar el resto. No otorga PL ni FA.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "8. Aeterna Draconis v0.74",
          "tabla_docx": 18,
          "fila_tabla": 8
        }
      },
      {
        "campo": "Sintonia del Santuario",
        "regla": "La primera vez que cada jugador llega al Santuario sin poder enfrentar a Aeterna, elige: gana 1 FA; o roba 3 Resonancias y conserva 1. No cuesta accion, no otorga PL y solo puede activarse una vez por jugador por partida.",
        "fuente": {
          "documento": "Libro de Reglas v0.74",
          "seccion": "8. Aeterna Draconis v0.74",
          "tabla_docx": 18,
          "fila_tabla": 9
        }
      }
    ]
  },
  "indice_por_codigo": {
    "E-01": {
      "categoria": "entrenadores",
      "indice_en_lista": 0
    },
    "E-02": {
      "categoria": "entrenadores",
      "indice_en_lista": 1
    },
    "E-03": {
      "categoria": "entrenadores",
      "indice_en_lista": 2
    },
    "E-04": {
      "categoria": "entrenadores",
      "indice_en_lista": 3
    },
    "E-05": {
      "categoria": "entrenadores",
      "indice_en_lista": 4
    },
    "E-06": {
      "categoria": "entrenadores",
      "indice_en_lista": 5
    },
    "E-07": {
      "categoria": "entrenadores",
      "indice_en_lista": 6
    },
    "E-08": {
      "categoria": "entrenadores",
      "indice_en_lista": 7
    },
    "K-01": {
      "categoria": "karmany",
      "indice_en_lista": 0
    },
    "K-02": {
      "categoria": "karmany",
      "indice_en_lista": 1
    },
    "K-03": {
      "categoria": "karmany",
      "indice_en_lista": 2
    },
    "K-04": {
      "categoria": "karmany",
      "indice_en_lista": 3
    },
    "K-05": {
      "categoria": "karmany",
      "indice_en_lista": 4
    },
    "K-06": {
      "categoria": "karmany",
      "indice_en_lista": 5
    },
    "K-07": {
      "categoria": "karmany",
      "indice_en_lista": 6
    },
    "K-08": {
      "categoria": "karmany",
      "indice_en_lista": 7
    },
    "K-09": {
      "categoria": "karmany",
      "indice_en_lista": 8
    },
    "K-10": {
      "categoria": "karmany",
      "indice_en_lista": 9
    },
    "K-11": {
      "categoria": "karmany",
      "indice_en_lista": 10
    },
    "K-12": {
      "categoria": "karmany",
      "indice_en_lista": 11
    },
    "K-13": {
      "categoria": "karmany",
      "indice_en_lista": 12
    },
    "K-14": {
      "categoria": "karmany",
      "indice_en_lista": 13
    },
    "K-15": {
      "categoria": "karmany",
      "indice_en_lista": 14
    },
    "K-16": {
      "categoria": "karmany",
      "indice_en_lista": 15
    },
    "K-17": {
      "categoria": "karmany",
      "indice_en_lista": 16
    },
    "K-18": {
      "categoria": "karmany",
      "indice_en_lista": 17
    },
    "K-19": {
      "categoria": "karmany",
      "indice_en_lista": 18
    },
    "K-20": {
      "categoria": "karmany",
      "indice_en_lista": 19
    },
    "K-21": {
      "categoria": "karmany",
      "indice_en_lista": 20
    },
    "K-22": {
      "categoria": "karmany",
      "indice_en_lista": 21
    },
    "K-23": {
      "categoria": "karmany",
      "indice_en_lista": 22
    },
    "K-24": {
      "categoria": "karmany",
      "indice_en_lista": 23
    },
    "K-25": {
      "categoria": "karmany",
      "indice_en_lista": 24
    },
    "K-26": {
      "categoria": "karmany",
      "indice_en_lista": 25
    },
    "K-27": {
      "categoria": "karmany",
      "indice_en_lista": 26
    },
    "K-28": {
      "categoria": "karmany",
      "indice_en_lista": 27
    },
    "B-01": {
      "categoria": "bestias",
      "indice_en_lista": 0
    },
    "B-02": {
      "categoria": "bestias",
      "indice_en_lista": 1
    },
    "B-03": {
      "categoria": "bestias",
      "indice_en_lista": 2
    },
    "B-04": {
      "categoria": "bestias",
      "indice_en_lista": 3
    },
    "B-05": {
      "categoria": "bestias",
      "indice_en_lista": 4
    },
    "B-06": {
      "categoria": "bestias",
      "indice_en_lista": 5
    },
    "B-07": {
      "categoria": "bestias",
      "indice_en_lista": 6
    },
    "B-08": {
      "categoria": "bestias",
      "indice_en_lista": 7
    },
    "B-09": {
      "categoria": "bestias",
      "indice_en_lista": 8
    },
    "B-10": {
      "categoria": "bestias",
      "indice_en_lista": 9
    },
    "B-11": {
      "categoria": "bestias",
      "indice_en_lista": 10
    },
    "B-12": {
      "categoria": "bestias",
      "indice_en_lista": 11
    },
    "B-13": {
      "categoria": "bestias",
      "indice_en_lista": 12
    },
    "B-14": {
      "categoria": "bestias",
      "indice_en_lista": 13
    },
    "B-15": {
      "categoria": "bestias",
      "indice_en_lista": 14
    },
    "B-16": {
      "categoria": "bestias",
      "indice_en_lista": 15
    },
    "B-17": {
      "categoria": "bestias",
      "indice_en_lista": 16
    },
    "B-18": {
      "categoria": "bestias",
      "indice_en_lista": 17
    },
    "B-19": {
      "categoria": "bestias",
      "indice_en_lista": 18
    },
    "B-20": {
      "categoria": "bestias",
      "indice_en_lista": 19
    },
    "B-21": {
      "categoria": "bestias",
      "indice_en_lista": 20
    },
    "B-22": {
      "categoria": "bestias",
      "indice_en_lista": 21
    },
    "B-23": {
      "categoria": "bestias",
      "indice_en_lista": 22
    },
    "B-24": {
      "categoria": "bestias",
      "indice_en_lista": 23
    },
    "EQ-01": {
      "categoria": "equipos",
      "indice_en_lista": 0
    },
    "EQ-02": {
      "categoria": "equipos",
      "indice_en_lista": 1
    },
    "EQ-03": {
      "categoria": "equipos",
      "indice_en_lista": 2
    },
    "EQ-04": {
      "categoria": "equipos",
      "indice_en_lista": 3
    },
    "EQ-05": {
      "categoria": "equipos",
      "indice_en_lista": 4
    },
    "EQ-06": {
      "categoria": "equipos",
      "indice_en_lista": 5
    },
    "EQ-07": {
      "categoria": "equipos",
      "indice_en_lista": 6
    },
    "EQ-08": {
      "categoria": "equipos",
      "indice_en_lista": 7
    },
    "EQ-09": {
      "categoria": "equipos",
      "indice_en_lista": 8
    },
    "EQ-10": {
      "categoria": "equipos",
      "indice_en_lista": 9
    },
    "EQ-11": {
      "categoria": "equipos",
      "indice_en_lista": 10
    },
    "EQ-12": {
      "categoria": "equipos",
      "indice_en_lista": 11
    },
    "EQ-13": {
      "categoria": "equipos",
      "indice_en_lista": 12
    },
    "EQ-14": {
      "categoria": "equipos",
      "indice_en_lista": 13
    },
    "EQ-15": {
      "categoria": "equipos",
      "indice_en_lista": 14
    },
    "EQ-16": {
      "categoria": "equipos",
      "indice_en_lista": 15
    },
    "EQ-17": {
      "categoria": "equipos",
      "indice_en_lista": 16
    },
    "EQ-18": {
      "categoria": "equipos",
      "indice_en_lista": 17
    },
    "EQ-19": {
      "categoria": "equipos",
      "indice_en_lista": 18
    },
    "EQ-20": {
      "categoria": "equipos",
      "indice_en_lista": 19
    },
    "EQ-21": {
      "categoria": "equipos",
      "indice_en_lista": 20
    },
    "EQ-22": {
      "categoria": "equipos",
      "indice_en_lista": 21
    },
    "EQ-23": {
      "categoria": "equipos",
      "indice_en_lista": 22
    },
    "EQ-24": {
      "categoria": "equipos",
      "indice_en_lista": 23
    },
    "EQ-25": {
      "categoria": "equipos",
      "indice_en_lista": 24
    },
    "EQ-26": {
      "categoria": "equipos",
      "indice_en_lista": 25
    },
    "EQ-27": {
      "categoria": "equipos",
      "indice_en_lista": 26
    },
    "EQ-28": {
      "categoria": "equipos",
      "indice_en_lista": 27
    },
    "EQ-29": {
      "categoria": "equipos",
      "indice_en_lista": 28
    },
    "EQ-30": {
      "categoria": "equipos",
      "indice_en_lista": 29
    },
    "EQ-31": {
      "categoria": "equipos",
      "indice_en_lista": 30
    },
    "EQ-32": {
      "categoria": "equipos",
      "indice_en_lista": 31
    },
    "EQ-33": {
      "categoria": "equipos",
      "indice_en_lista": 32
    },
    "EQ-34": {
      "categoria": "equipos",
      "indice_en_lista": 33
    },
    "EQ-35": {
      "categoria": "equipos",
      "indice_en_lista": 34
    },
    "EQ-36": {
      "categoria": "equipos",
      "indice_en_lista": 35
    },
    "R-01": {
      "categoria": "resonancias",
      "indice_en_lista": 0
    },
    "R-02": {
      "categoria": "resonancias",
      "indice_en_lista": 1
    },
    "R-03": {
      "categoria": "resonancias",
      "indice_en_lista": 2
    },
    "R-04": {
      "categoria": "resonancias",
      "indice_en_lista": 3
    },
    "R-05": {
      "categoria": "resonancias",
      "indice_en_lista": 4
    },
    "R-06": {
      "categoria": "resonancias",
      "indice_en_lista": 5
    },
    "R-07": {
      "categoria": "resonancias",
      "indice_en_lista": 6
    },
    "R-08": {
      "categoria": "resonancias",
      "indice_en_lista": 7
    },
    "R-09": {
      "categoria": "resonancias",
      "indice_en_lista": 8
    },
    "R-10": {
      "categoria": "resonancias",
      "indice_en_lista": 9
    },
    "R-11": {
      "categoria": "resonancias",
      "indice_en_lista": 10
    },
    "R-12": {
      "categoria": "resonancias",
      "indice_en_lista": 11
    },
    "R-13": {
      "categoria": "resonancias",
      "indice_en_lista": 12
    },
    "R-14": {
      "categoria": "resonancias",
      "indice_en_lista": 13
    },
    "R-15": {
      "categoria": "resonancias",
      "indice_en_lista": 14
    },
    "R-16": {
      "categoria": "resonancias",
      "indice_en_lista": 15
    },
    "R-17": {
      "categoria": "resonancias",
      "indice_en_lista": 16
    },
    "R-18": {
      "categoria": "resonancias",
      "indice_en_lista": 17
    },
    "R-19": {
      "categoria": "resonancias",
      "indice_en_lista": 18
    },
    "R-20": {
      "categoria": "resonancias",
      "indice_en_lista": 19
    },
    "R-21": {
      "categoria": "resonancias",
      "indice_en_lista": 20
    },
    "R-22": {
      "categoria": "resonancias",
      "indice_en_lista": 21
    },
    "R-23": {
      "categoria": "resonancias",
      "indice_en_lista": 22
    },
    "R-24": {
      "categoria": "resonancias",
      "indice_en_lista": 23
    },
    "R-25": {
      "categoria": "resonancias",
      "indice_en_lista": 24
    },
    "R-26": {
      "categoria": "resonancias",
      "indice_en_lista": 25
    },
    "R-27": {
      "categoria": "resonancias",
      "indice_en_lista": 26
    },
    "R-28": {
      "categoria": "resonancias",
      "indice_en_lista": 27
    },
    "R-29": {
      "categoria": "resonancias",
      "indice_en_lista": 28
    },
    "R-30": {
      "categoria": "resonancias",
      "indice_en_lista": 29
    },
    "R-31": {
      "categoria": "resonancias",
      "indice_en_lista": 30
    },
    "R-32": {
      "categoria": "resonancias",
      "indice_en_lista": 31
    },
    "R-33": {
      "categoria": "resonancias",
      "indice_en_lista": 32
    },
    "R-34": {
      "categoria": "resonancias",
      "indice_en_lista": 33
    },
    "R-35": {
      "categoria": "resonancias",
      "indice_en_lista": 34
    },
    "R-36": {
      "categoria": "resonancias",
      "indice_en_lista": 35
    },
    "R-37": {
      "categoria": "resonancias",
      "indice_en_lista": 36
    },
    "R-38": {
      "categoria": "resonancias",
      "indice_en_lista": 37
    },
    "R-39": {
      "categoria": "resonancias",
      "indice_en_lista": 38
    },
    "R-40": {
      "categoria": "resonancias",
      "indice_en_lista": 39
    },
    "I-01": {
      "categoria": "losetas",
      "indice_en_lista": 0
    },
    "I-02": {
      "categoria": "losetas",
      "indice_en_lista": 1
    },
    "I-03": {
      "categoria": "losetas",
      "indice_en_lista": 2
    },
    "I-04": {
      "categoria": "losetas",
      "indice_en_lista": 3
    },
    "N1-01": {
      "categoria": "losetas",
      "indice_en_lista": 4
    },
    "N1-02": {
      "categoria": "losetas",
      "indice_en_lista": 5
    },
    "N1-03": {
      "categoria": "losetas",
      "indice_en_lista": 6
    },
    "N1-04": {
      "categoria": "losetas",
      "indice_en_lista": 7
    },
    "N1-05": {
      "categoria": "losetas",
      "indice_en_lista": 8
    },
    "N1-06": {
      "categoria": "losetas",
      "indice_en_lista": 9
    },
    "N1-07": {
      "categoria": "losetas",
      "indice_en_lista": 10
    },
    "N1-08": {
      "categoria": "losetas",
      "indice_en_lista": 11
    },
    "N1-09": {
      "categoria": "losetas",
      "indice_en_lista": 12
    },
    "N1-10": {
      "categoria": "losetas",
      "indice_en_lista": 13
    },
    "N1-11": {
      "categoria": "losetas",
      "indice_en_lista": 14
    },
    "N1-12": {
      "categoria": "losetas",
      "indice_en_lista": 15
    },
    "N1-13": {
      "categoria": "losetas",
      "indice_en_lista": 16
    },
    "N1-14": {
      "categoria": "losetas",
      "indice_en_lista": 17
    },
    "N1-15": {
      "categoria": "losetas",
      "indice_en_lista": 18
    },
    "N1-16": {
      "categoria": "losetas",
      "indice_en_lista": 19
    },
    "N1-17": {
      "categoria": "losetas",
      "indice_en_lista": 20
    },
    "N1-18": {
      "categoria": "losetas",
      "indice_en_lista": 21
    },
    "N2-01": {
      "categoria": "losetas",
      "indice_en_lista": 22
    },
    "N2-02": {
      "categoria": "losetas",
      "indice_en_lista": 23
    },
    "N2-03": {
      "categoria": "losetas",
      "indice_en_lista": 24
    },
    "N2-04": {
      "categoria": "losetas",
      "indice_en_lista": 25
    },
    "N2-05": {
      "categoria": "losetas",
      "indice_en_lista": 26
    },
    "N2-06": {
      "categoria": "losetas",
      "indice_en_lista": 27
    },
    "N2-07": {
      "categoria": "losetas",
      "indice_en_lista": 28
    },
    "N2-08": {
      "categoria": "losetas",
      "indice_en_lista": 29
    },
    "N2-09": {
      "categoria": "losetas",
      "indice_en_lista": 30
    },
    "N2-10": {
      "categoria": "losetas",
      "indice_en_lista": 31
    },
    "N2-11": {
      "categoria": "losetas",
      "indice_en_lista": 32
    },
    "N2-12": {
      "categoria": "losetas",
      "indice_en_lista": 33
    },
    "N3-01": {
      "categoria": "losetas",
      "indice_en_lista": 34
    },
    "N3-02": {
      "categoria": "losetas",
      "indice_en_lista": 35
    },
    "N3-03": {
      "categoria": "losetas",
      "indice_en_lista": 36
    },
    "L-01": {
      "categoria": "losetas",
      "indice_en_lista": 37
    },
    "N3-04": {
      "categoria": "losetas",
      "indice_en_lista": 38
    },
    "N3-05": {
      "categoria": "losetas",
      "indice_en_lista": 39
    },
    "N3-06": {
      "categoria": "losetas",
      "indice_en_lista": 40
    },
    "OP-E01": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 0
    },
    "OP-E02": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 1
    },
    "OP-E03": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 2
    },
    "OP-D01": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 3
    },
    "OP-D02": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 4
    },
    "OP-D03": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 5
    },
    "OP-C01": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 6
    },
    "OP-C02": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 7
    },
    "OP-C03": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 8
    },
    "OP-A01": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 9
    },
    "OP-A02": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 10
    },
    "OP-A03": {
      "categoria": "objetivos_publicos",
      "indice_en_lista": 11
    },
    "ME-A1": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 0
    },
    "ME-A2": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 1
    },
    "ME-L1": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 2
    },
    "ME-L2": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 3
    },
    "ME-D1": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 4
    },
    "ME-D2": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 5
    },
    "ME-N1": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 6
    },
    "ME-N2": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 7
    },
    "ME-M1": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 8
    },
    "ME-M2": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 9
    },
    "ME-K1": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 10
    },
    "ME-K2": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 11
    },
    "ME-S1": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 12
    },
    "ME-S2": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 13
    },
    "ME-O1": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 14
    },
    "ME-O2": {
      "categoria": "misiones_entrenador",
      "indice_en_lista": 15
    }
  },
  "incidencias_a_verificar": [
    {
      "clase": "revision_de_diseno",
      "codigos": [
        "EQ-26"
      ],
      "titulo": "Equipo Ancestral sin FA en su coste",
      "detalle": "Taladro de Cristal esta clasificado Ancestral pero su coste impreso es 3 MR + 1 EK. La regla general dice que los Ancestrales normalmente requieren FA; \"normalmente\" deja margen para excepciones. No se modifica."
    },
    {
      "clase": "revision_de_diseno",
      "codigos": [
        "EQ-34"
      ],
      "titulo": "Equipo Avanzado con FA en su coste",
      "detalle": "Sello del Santuario esta clasificado Avanzado y su coste impreso es 1 FA + 2 EK. Se preserva la tabla."
    },
    {
      "clase": "conflicto_textual",
      "codigos": [
        "N1-05",
        "N1-14",
        "N2-01",
        "N3-03",
        "N3-06"
      ],
      "titulo": "Regla general \"Las losetas no dan Poder\" frente a bonificaciones de entrada",
      "detalle": "En el apartado de formula de combate aparece \"Las losetas no dan Poder\"; varias losetas v0.74 otorgan +1 Poder temporal al entrar. Debe aclararse si la regla general solo se refiere al campo Uso posterior o si es texto obsoleto. No se altera ninguna ficha."
    },
    {
      "clase": "diferencia_de_nombres",
      "codigos": [
        "N1-07",
        "N2-03"
      ],
      "titulo": "Losetas homonimas",
      "detalle": "\"Ruinas del Eco\" aparece en N1-07 y N2-03 con efectos diferentes. Mantener codigo y nivel en toda ilustracion/maquetacion."
    },
    {
      "clase": "aclaracion",
      "codigos": [
        "K-24",
        "L-01"
      ],
      "titulo": "Aeterna figura como carta Karmany y encuentro legendario",
      "detalle": "La ficha K-24 atribuye Poder 18, Defensa de vinculo 26, PL al derrotar y una habilidad; el Santuario define requisitos, combate y recompensa. No deben fusionarse ni completar mecánicas no explicitas sin validar."
    }
  ],
  "guia_de_uso": {
    "seleccion": "Buscar codigo en indice_por_codigo, obtener categoria e indice_en_lista, luego catalogos[categoria][indice_en_lista]. Ej.: K-03, EQ-26, ME-L1.",
    "catalogo_siempre_prioritario": "Libro de Reglas v0.74. No inferir reglas, anatomia o atributos no documentados.",
    "losetas": "Separar estrictamente al_explorar, bonificacion_entrada y uso_posterior. La bonificacion tiene limite propio.",
    "misiones": "codigo conserva ID sin asterisco y codigo_impreso conserva la marca de recomendada.",
    "karmany_salvaje": "Es una etiqueta dentro de los Karmany, NO un mazo independiente.",
    "carta_impresa": "Organizar Nombre, Tipo, Coste si aplica, Estadistica, Habilidad, Ambientacion solo si el canon proporciona el texto.",
    "estado": "Transcripcion, no version corregida ni balanceada."
  }
}
```
