# Tablas del documento maestro · v0.74

Fuente: `Karmany_Monsta_Todas_Las_Tablas_v0_74.json`. Transcripción de consulta. Para discrepancias de reglas, aplicar las [decisiones aprobadas de F43](../phase_43_canonical_decisions.md).

```json
{
  "esquema": "karmany-tablas-originales-1.0",
  "fuente": {
    "titulo": "Karmany Monsta: Forja de Resonancia - Libro de Reglas e Informacion Completa v0.74",
    "nombre_archivo": "Karmany_Monsta_Forja_de_Resonancia_Libro_de_Reglas_v0_74_Movimiento_y_Bonificacion_de_Entrada.docx",
    "sha256_docx": "9eab3f6723525ae4cb59121194252acab18bc58fa247e9428c24d3ccc79f4cf3",
    "version": "0.74",
    "extraccion": "tablas del archivo DOCX; textos conservados sin reescritura creativa",
    "nota": "La fuente de cada registro contiene indice de tabla DOCX (desde 0) y fila (desde 1; encabezado=1)."
  },
  "numero_tablas": 76,
  "tablas": [
    {
      "indice_tabla_docx": 0,
      "seccion_precedente": "Version consolidada para prototipo fisico, test externo y preparacion de componentes PnP.",
      "columnas": [
        "Nota de version\nLa v0.74 parte de la v0.73 y conserva el contenido no afectado. Esta revision reincorpora Bonificacion de entrada como tercer campo funcional de las losetas: Mover y los efectos de movimiento voluntario pueden activarla, con limites simples para evitar bucles. Se mantienen especialidades de Entrenador, Hitos de Progresion, Misiones 4 PL + 1 FA, Dado de Instinto, mapa 41, costes, Defensas, Resonancias y progresion avanzada aprobados en v0.73."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 1,
      "seccion_precedente": "Ficha tecnica del juego",
      "columnas": [
        "Dato",
        "Valor v0.74"
      ],
      "filas": [
        [
          "Jugadores",
          "2 a 4 jugadores. Para 4 jugadores se recomienda el mapa 41; el mapa 22 queda como formato compacto o para 2-3 jugadores."
        ],
        [
          "Duracion estimada",
          "Mapa 22: 35 a 55 min. Mapa 41: 60 a 90 min segun experiencia."
        ],
        [
          "Modo recomendado para primera prueba",
          "2-3 jugadores: mapa 22, 7 rondas. 4 jugadores: mapa 41, 9 rondas si son nuevos o 8 si ya conocen el sistema."
        ],
        [
          "Complejidad",
          "Media-ligera en reglas basicas; media al usar Aeterna y mapa 41. El antiguo subsistema de cartas preparadas permanentes fue eliminado."
        ],
        [
          "Condicion de victoria",
          "Modo principal: gana quien tenga mas PL al final de la ultima ronda. Carrera de Legado: gana quien tenga mas PL al final de la ronda en que al menos un jugador alcanza el PL objetivo."
        ]
      ],
      "numero_filas_datos": 5
    },
    {
      "indice_tabla_docx": 2,
      "seccion_precedente": "Indice funcional",
      "columnas": [
        "Seccion",
        "Contenido"
      ],
      "filas": [
        [
          "1",
          "Idea general del juego"
        ],
        [
          "2",
          "Componentes del juego"
        ],
        [
          "3",
          "Preparacion de la partida"
        ],
        [
          "4",
          "Estructura de ronda y turno"
        ],
        [
          "5",
          "Acciones principales"
        ],
        [
          "6",
          "Reglas que conviene recordar"
        ],
        [
          "7",
          "Combate, PvP y Resonancia Cruzada"
        ],
        [
          "8",
          "Dado de Instinto, Dado de Riesgo y Aeterna Draconis"
        ],
        [
          "9",
          "Puntuacion, Hitos de Progresion y Carrera de Legado"
        ],
        [
          "10",
          "Consejos para primera partida y resumen de mesa"
        ],
        [
          "11",
          "Glosario basico"
        ],
        [
          "12",
          "FAQ obligatoria de reglas"
        ],
        [
          "13",
          "Como jugar tu Entrenador"
        ],
        [
          "14",
          "Encuentros Karmany, Objetivos, Misiones de Entrenador y Guia de aprendizaje"
        ],
        [
          "15",
          "Guia de ilustraciones"
        ],
        [
          "16",
          "Tablas completas de referencia"
        ],
        [
          "17",
          "Protocolo de testeo recomendado"
        ],
        [
          "18",
          "Gancho narrativo introductorio"
        ],
        [
          "16",
          "Ajuste previo integrado: Resonancias y Equipo Significativo"
        ],
        [
          "17",
          "Cartilla de instrucciones basicas para jugadores"
        ]
      ],
      "numero_filas_datos": 20
    },
    {
      "indice_tabla_docx": 3,
      "seccion_precedente": "1. Idea general del juego",
      "columnas": [
        "Imagen sugerida para esta seccion\nIlustracion panoramica del mundo de Vael: cuatro entrenadores al borde de un mapa hexagonal, con cartas, recursos y una silueta lejana de Aeterna sobre el Santuario. Debe comunicar aventura, exploracion y competencia sin mostrar rutas dibujadas entre losetas."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 4,
      "seccion_precedente": "Lista maestra de componentes",
      "columnas": [
        "Componente",
        "Cantidad recomendada",
        "Uso"
      ],
      "filas": [
        [
          "Tableros de jugador",
          "4",
          "Gestionar Entrenador, Karmany activo/reserva, Equipos, recursos, Libro, PL y los 5 Hitos de Progresion."
        ],
        [
          "Cartas de Entrenador",
          "8",
          "Definen estilo de juego, 1 pasiva, 1 activa y una bonificacion inicial simple."
        ],
        [
          "Cartas de Karmany",
          "28",
          "Incluyen 8 iniciales, Karmany de Nivel 1, 2, 3 y Aeterna como Legendario."
        ],
        [
          "Cartas de Bestia",
          "24",
          "Rivales PvE: basicas, medias, complejas y jefes."
        ],
        [
          "Cartas de Equipo",
          "36",
          "Objetos basicos, avanzados y ancestrales que modifican posicionamiento y combate."
        ],
        [
          "Cartas de Resonancia",
          "40",
          "Cartas tacticas para modificar combate, mano, dado y acciones."
        ],
        [
          "Objetivos Publicos base",
          "9",
          "Tres familias base: Exploracion, Desarrollo y Confrontacion. En mapa 22 se revela 1 Objetivo aleatorio de cada familia."
        ],
        [
          "Misiones de Entrenador",
          "16",
          "Dos por cada Entrenador. Cada jugador elige 1 en secreto; la marcada con * es la recomendada para primera partida."
        ],
        [
          "Objetivos Ancestrales mapa 41",
          "3",
          "Familia avanzada exclusiva del mapa 41; se revela 1 al inicio junto a las tres familias base."
        ],
        [
          "Losetas de mapa",
          "41",
          "Mapa compacto usa 22; mapa 41 usa el set completo. Cada loseta distingue Al explorar, Bonificacion de entrada y Uso posterior."
        ],
        [
          "Dado de Riesgo 2.0",
          "1",
          "D6 especial para Karmany Salvajes o efectos que lo permitan."
        ],
        [
          "Dado de Instinto",
          "1",
          "D6 para Bestias, Jefes, Karmany no vinculados enfrentados y Aeterna. Ajusta Defensa; no se usa en PvP."
        ],
        [
          "Tokens de recursos",
          "MN, MR, EK, FA",
          "Material Natural, Mineral Runico, Esencia Karmica y Fragmento Ancestral."
        ],
        [
          "Marcadores de PL",
          "Suficientes",
          "Registrar Puntos de Legado durante la partida."
        ],
        [
          "Marcadores de Libro",
          "4 sets I-II-III",
          "Indicar el nivel de Libro de cada jugador."
        ],
        [
          "Meeples/standees",
          "4",
          "Ubicacion de jugadores en el mapa."
        ],
        [
          "Tablero central de mesa",
          "1",
          "Alberga mazos, descartes, losetas, reserva de recursos, mercado de Equipo, Objetivos Publicos y zona de Misiones de Entrenador. Debe incluir iconos de que colocar en cada zona."
        ],
        [
          "Cartas de ayuda rapida",
          "4",
          "Resumen de turno, acciones, combate, PvP, limite de mano y estados. Una por jugador."
        ],
        [
          "Cartas guia de Entrenador",
          "8",
          "Indican plan recomendado, primeras rondas y ruta de victoria de cada Entrenador."
        ],
        [
          "Tokens de Agotado",
          "8",
          "Marcan Karmany no iniciales derrotados hasta el inicio del siguiente turno de su jugador."
        ],
        [
          "Tokens de Bestia bloqueando",
          "8",
          "Marcan losetas bloqueadas por Bestias reveladas."
        ],
        [
          "Tokens de Tregua",
          "4",
          "Recuerdan que el mismo atacante no puede atacar al mismo jugador otra vez en esa ronda."
        ],
        [
          "Hoja de sugerencias para primera partida",
          "1",
          "Guia no puntuable con hitos recomendados para principiantes. No se coloca como sistema de puntuacion en mesa."
        ],
        [
          "Marcadores de Karmany visible",
          "8",
          "Opcional para recordar que un Karmany revelado por Llamar o loseta queda disponible hasta el final del proximo turno del revelador."
        ]
      ],
      "numero_filas_datos": 24
    },
    {
      "indice_tabla_docx": 5,
      "seccion_precedente": "Recursos oficiales",
      "columnas": [
        "Recurso",
        "Nombre",
        "Funcion principal",
        "Disponibilidad"
      ],
      "filas": [
        [
          "MN",
          "Material Natural",
          "Vinculos basicos, Equipo fisico, posicionamiento de naturaleza.",
          "Comun"
        ],
        [
          "MR",
          "Mineral Runico",
          "Equipo, Libro, construcciones, defensa.",
          "Comun"
        ],
        [
          "EK",
          "Esencia Karmica",
          "Vincular Karmany, Resonancias, Libro, efectos misticos.",
          "Comun"
        ],
        [
          "FA",
          "Fragmento Ancestral",
          "Libro III, Karmany Nivel 3, Equipo ancestral, Aeterna, contenido avanzado.",
          "Raro"
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 6,
      "seccion_precedente": "Recursos oficiales",
      "columnas": [
        "Grafico representativo recomendado\nDiagrama de mesa con zonas: mazo de Equipo, mercado de 4 Equipos, descarte de Equipo, mazo de Resonancias, descarte de Resonancias, mazos de Bestias por categoria, mazos de Karmany por nivel, Objetivos Publicos visibles por familia, Misiones de Entrenador boca abajo y reserva general de recursos."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 7,
      "seccion_precedente": "Modos de mapa v0.74",
      "columnas": [
        "Modo",
        "Losetas",
        "Rondas",
        "Objetivos publicos",
        "Uso recomendado"
      ],
      "filas": [
        [
          "Compacto 22",
          "22",
          "7",
          "3",
          "Recomendado para 2-3 jugadores o partida rapida con 4."
        ],
        [
          "Compacto extendido",
          "22",
          "8",
          "3",
          "Mas desarrollo sin usar mapa grande."
        ],
        [
          "Estandar 41",
          "41",
          "8",
          "4",
          "Modo recomendado para 4 jugadores que ya conocen las reglas."
        ],
        [
          "Estandar casual 41",
          "41",
          "9",
          "4",
          "Modo recomendado para 4 jugadores nuevos o poco experimentados."
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 8,
      "seccion_precedente": "Adyacencia: cualquier lado completo de un hexagono que toque el lado completo de otra loseta cuenta como adyacencia.",
      "columnas": [
        "Imagen obligatoria recomendada\nDiagrama simple de 7 hexagonos: una loseta central revelada rodeada por seis espacios. Marcar con lineas o flechas suaves que cualquier lado completo compartido es adyacente. No dibujar caminos ni rutas internas."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 9,
      "seccion_precedente": "Secuencia de turno",
      "columnas": [
        "Fase",
        "Que ocurre"
      ],
      "filas": [
        [
          "1. Inicio de turno",
          "Revisa efectos de una vez por ronda y limites de mano."
        ],
        [
          "2. Accion 1",
          "Elige una accion disponible y resuelvela completamente."
        ],
        [
          "3. Accion 2",
          "Elige otra accion. Puede ser la misma salvo Explorar."
        ],
        [
          "4. Fin de turno",
          "Aplica efectos de fin de turno, descarta si superas limite de mano y actualiza objetivos."
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 10,
      "seccion_precedente": "Secuencia operativa de ronda",
      "columnas": [
        "Momento",
        "Paso",
        "Que hace el jugador o la mesa",
        "Notas de claridad"
      ],
      "filas": [
        [
          "Inicio de ronda",
          "1",
          "Reiniciar efectos de una vez por ronda.",
          "Terrakor, Entrenadores, Equipos y Resonancias con limite por ronda vuelven a estar disponibles."
        ],
        [
          "Turno de jugador",
          "2",
          "Realizar Accion 1.",
          "Resolver completamente antes de pasar a la segunda accion."
        ],
        [
          "Turno de jugador",
          "3",
          "Realizar Accion 2.",
          "Puede repetirse una accion salvo Explorar."
        ],
        [
          "Fin de turno",
          "4",
          "Aplicar efectos de fin de turno.",
          "Descartar exceso de mano, limpiar bonos temporales de turno y revisar objetivos."
        ],
        [
          "Fin de ronda",
          "5",
          "Cuando todos jugaron, limpiar efectos de ronda.",
          "En Carrera de Legado, revisar aqui si alguien alcanzo la meta de PL."
        ]
      ],
      "numero_filas_datos": 5
    },
    {
      "indice_tabla_docx": 11,
      "seccion_precedente": "Lista rapida de acciones",
      "columnas": [
        "Accion principal",
        "Costo",
        "Cuando usarla",
        "Regla clave"
      ],
      "filas": [
        [
          "Explorar",
          "1 accion",
          "Para revelar una loseta oculta adyacente, entrar y resolver Al explorar.",
          "Resuelve solo Al explorar. No activa Bonificacion de entrada. "
        ],
        [
          "Mover",
          "1 accion",
          "Para desplazarte a una loseta revelada adyacente.",
          "Entra en una loseta revelada adyacente y puede activar Bonificacion de entrada. Maximo 2 por turno; una loseta solo la otorga en tu primera entrada del turno y no al volver a tu loseta inicial."
        ],
        [
          "Interactuar con loseta",
          "1 accion",
          "Para usar el Uso posterior de la loseta donde estas.",
          "Aqui se agrupan recolectar, craftear, renovar mercado, mirar cartas u otros efectos indicados. Elige solo una opcion del Uso posterior."
        ],
        [
          "Combatir",
          "1 accion",
          "Para enfrentar una Bestia, Karmany, rival o Aeterna si el combate es legal.",
          "Si el objetivo usa Instinto, fija primero su Defensa efectiva. Poder total igual o mayor = victoria. PvP no usa Instinto."
        ],
        [
          "Llamar / Vincular Karmany",
          "1 accion",
          "Para buscar una oportunidad de Karmany o para obtener un Karmany visible.",
          "Llamar mira 2 Karmany del mismo nivel de la zona y deja 1 visible; maximo 1 vez por ronda. Vincular requiere pagar costo, derrotar Defensa o cumplir condicion."
        ],
        [
          "Mejorar Libro",
          "1 accion",
          "Cuando tengas los recursos del siguiente nivel.",
          "No se puede saltar de Libro I a III."
        ],
        [
          "Acciones especiales",
          "Segun carta/loseta",
          "Sintonizar con Aeterna o activar un efecto especial.",
          "No forman parte de la lista principal; solo existen cuando una carta, loseta o regla especifica lo permite."
        ]
      ],
      "numero_filas_datos": 7
    },
    {
      "indice_tabla_docx": 12,
      "seccion_precedente": "Costos y efectos del Libro v0.74",
      "columnas": [
        "Nivel",
        "Capacidad / efecto",
        "Costo v0.74"
      ],
      "filas": [
        [
          "Libro I",
          "1 Karmany activo + 1 en reserva.",
          "Inicial"
        ],
        [
          "Libro II",
          "1 Karmany activo + 2 en reserva. Una vez por ronda, en combate, roba 2 Resonancias y elige 1 para usar o descartar.",
          "2 MR + 3 EK"
        ],
        [
          "Libro III",
          "1 Karmany activo + 2 en reserva. Conserva el efecto de Libro II. Permite enfrentar Legendarios, da +2 Poder contra Bestias complejas o legendarias y, al alcanzarlo por primera vez, ganas 3 PL.",
          "3 MR + 3 EK + 2 FA"
        ]
      ],
      "numero_filas_datos": 3
    },
    {
      "indice_tabla_docx": 13,
      "seccion_precedente": "Usa esta secuencia para Bestias, PvP y Legendarios, salvo que una carta indique un procedimiento especial.",
      "columnas": [
        "Paso",
        "Accion de resolucion"
      ],
      "filas": [
        [
          "1",
          "Declara el objetivo y verifica que el combate sea legal."
        ],
        [
          "2",
          "Identifica la carta y su Defensa base."
        ],
        [
          "3",
          "Si es Bestia, Jefe, Aeterna o Karmany no vinculado enfrentado para vinculo, lanza Dado de Instinto y fija su Defensa efectiva."
        ],
        [
          "4",
          "Calcula el Poder base de tu Karmany activo."
        ],
        [
          "5",
          "Aplica Equipo y bonos permanentes."
        ],
        [
          "6",
          "Juega hasta 1 Resonancia si quieres, salvo excepcion."
        ],
        [
          "7",
          "Activa Entrenador y habilidades permitidas."
        ],
        [
          "8",
          "Lanza Dado de Riesgo si corresponde. Solo puede modificarse o repetirse una vez."
        ],
        [
          "9",
          "Aplica otros modificadores legales de Libro, tablero o cartas."
        ],
        [
          "10",
          "Compara Poder total contra Defensa efectiva. Igualar o superar = victoria."
        ],
        [
          "11",
          "Aplica recompensa o derrota."
        ],
        [
          "12",
          "Descarta Resonancias usadas y marca Agotado/Tregua si corresponde."
        ]
      ],
      "numero_filas_datos": 12
    },
    {
      "indice_tabla_docx": 14,
      "seccion_precedente": "Escala oficial de Poder y Defensa v0.74",
      "columnas": [
        "Elemento",
        "Rango base v0.74",
        "Observacion"
      ],
      "filas": [
        [
          "Karmany Inicial / Nivel 1",
          "5 a 6 Poder",
          "Puede derrotar Bestias basicas con Resonancia o Equipo."
        ],
        [
          "Karmany Nivel 2",
          "7 a 9 Poder",
          "Base para Bestias medias y duelos de mitad de partida."
        ],
        [
          "Karmany Nivel 3",
          "11 a 13 Poder",
          "Preparacion para complejas, jefes y centro."
        ],
        [
          "Karmany Legendario",
          "18 Poder",
          "Muy fuerte, pero de acceso tardio."
        ],
        [
          "Bestia Basica",
          "8 a 10 Defensa",
          "Exige una carta o bonificador. Dado de Instinto ajusta esta Defensa en -2 a +2."
        ],
        [
          "Bestia Media",
          "12 a 14 Defensa",
          "Exige Poder base + Resonancia o Equipo. Dado de Instinto ajusta esta Defensa en -2 a +2."
        ],
        [
          "Bestia Compleja",
          "16 a 20 Defensa",
          "Exige preparacion real. Dado de Instinto ajusta esta Defensa en -2 a +2."
        ],
        [
          "Jefe / Legendaria",
          "22 a 26 Defensa",
          "Objetivo final, no obligatorio. Dado de Instinto ajusta esta Defensa en -2 a +2."
        ],
        [
          "Dado de Instinto",
          "-2 / -1 / 0 / 0 / +1 / +2 Defensa",
          "Modifica Defensa enemiga, no Poder. Su promedio es 0."
        ]
      ],
      "numero_filas_datos": 9
    },
    {
      "indice_tabla_docx": 15,
      "seccion_precedente": "No se puede robar FA, Equipo ni Karmany por recompensa PvP salvo carta especifica.",
      "columnas": [
        "Imagen sugerida para combate\nSecuencia visual: 1) declarar objetivo, 2) lanzar Instinto y fijar Defensa efectiva, 3) mostrar Karmany/Equipo y elegir Resonancia, 4) lanzar Riesgo si aplica y comparar Poder contra Defensa."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 16,
      "seccion_precedente": "Dado de Instinto",
      "columnas": [
        "Resultado D6",
        "Ajuste a Defensa",
        "Lectura rapida"
      ],
      "filas": [
        [
          "1 - Expuesta",
          "-2 Defensa",
          "Ventana clara para atacar."
        ],
        [
          "2 - Vacilante",
          "-1 Defensa",
          "Ligera ventaja del jugador."
        ],
        [
          "3 - Estable",
          "+0 Defensa",
          "Sin cambio."
        ],
        [
          "4 - Estable",
          "+0 Defensa",
          "Sin cambio."
        ],
        [
          "5 - En guardia",
          "+1 Defensa",
          "Exige un poco mas de preparacion."
        ],
        [
          "6 - Feroz",
          "+2 Defensa",
          "Pico defensivo de la criatura."
        ]
      ],
      "numero_filas_datos": 6
    },
    {
      "indice_tabla_docx": 17,
      "seccion_precedente": "Dado de Riesgo 2.0",
      "columnas": [
        "Resultado D6",
        "Efecto",
        "Lectura de diseno"
      ],
      "filas": [
        [
          "1 - Colapso leve",
          "-3 Poder.",
          "Fallo claro, pero no destruye por completo la jugada. Mantiene tension sin castigo excesivo."
        ],
        [
          "2 - Fatiga de mano",
          "Descarta 1 carta de tu mano despues del combate.",
          "Castiga planificacion y mano, no Poder. Puede doler mas en jugadores tacticos."
        ],
        [
          "3 - Bloqueo",
          "+0 Poder. Sin penalizacion adicional.",
          "No hay dano, pero tampoco castigo."
        ],
        [
          "4 - Chispa Inestable",
          "+0 Poder. Roba 1 Resonancia y descarta 1 despues del combate.",
          "Compensa con filtrado de mano, no con dano."
        ],
        [
          "5 - Impacto Critico",
          "+7 Poder.",
          "Pocas probabilidades, dano considerable."
        ],
        [
          "6 - Ruptura Karmica",
          "+10 Poder. Si ganas, puedes ganar +1 PL o +2 recursos basicos.",
          "Resultado explosivo, ideal para jugadas memorables."
        ]
      ],
      "numero_filas_datos": 6
    },
    {
      "indice_tabla_docx": 18,
      "seccion_precedente": "Aeterna Draconis v0.74",
      "columnas": [
        "Campo",
        "Valor actualizado"
      ],
      "filas": [
        [
          "Requisitos",
          "Libro III, 1 FA disponible para pagar el intento, ronda 6 o 7 en mapa base / ronda 8 o 9 en mapa 41, estar en Santuario de Aeterna y tener Karmany activo."
        ],
        [
          "Defensa",
          "26 base; lanza Dado de Instinto (24 a 28 efectiva)."
        ],
        [
          "Costo de intento",
          "1 FA"
        ],
        [
          "Recompensa",
          "8 PL + 1 Equipo ancestral o roba 3 Resonancias y conserva 2."
        ],
        [
          "Derrota",
          "Pierdes el FA usado, descarta 2 recursos basicos de tu eleccion, descartas 1 Resonancia y retrocedes 1 loseta."
        ],
        [
          "Limite",
          "Solo puede ser derrotada una vez por partida. No da victoria automatica."
        ],
        [
          "Accion especial",
          "Sintonizar con Aeterna: una vez por partida por jugador, si estas en el Santuario y no enfrentas a Aeterna, puedes usar 1 accion para robar 3 Resonancias, conservar 1 y descartar el resto. No otorga PL ni FA."
        ],
        [
          "Sintonia del Santuario",
          "La primera vez que cada jugador llega al Santuario sin poder enfrentar a Aeterna, elige: gana 1 FA; o roba 3 Resonancias y conserva 1. No cuesta accion, no otorga PL y solo puede activarse una vez por jugador por partida."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 19,
      "seccion_precedente": "Puntuacion recomendada v0.74",
      "columnas": [
        "Fuente",
        "Puntos recomendados"
      ],
      "filas": [
        [
          "Bestia basica",
          "1 PL"
        ],
        [
          "Bestia media",
          "2 PL"
        ],
        [
          "Bestia compleja",
          "3 PL"
        ],
        [
          "Jefe",
          "5 a 6 PL"
        ],
        [
          "Aeterna / Legendaria",
          "8 PL"
        ],
        [
          "PvP ganado",
          "2 PL"
        ],
        [
          "Objetivo Publico",
          "3 a 5 PL"
        ],
        [
          "Mision de Entrenador",
          "4 PL + 1 FA"
        ],
        [
          "Libro III alcanzado",
          "3 PL, una vez por jugador"
        ],
        [
          "Primer Karmany N2 vinculado",
          "1 PL, una vez por jugador"
        ],
        [
          "Primer Karmany N3 vinculado",
          "2 PL, una vez por jugador"
        ],
        [
          "Primer Equipo Avanzado creado",
          "1 PL, una vez por jugador"
        ],
        [
          "Primer Equipo Ancestral creado",
          "2 PL, una vez por jugador"
        ]
      ],
      "numero_filas_datos": 13
    },
    {
      "indice_tabla_docx": 20,
      "seccion_precedente": "Metas de Carrera de Legado",
      "columnas": [
        "Mapa / Variante",
        "Meta de PL",
        "Uso recomendado",
        "Lectura de balance"
      ],
      "filas": [
        [
          "Mapa 22 - Demo rapida",
          "16-18 PL",
          "Presentaciones, ferias o primera explicacion. Con Hoja de sugerencias no puntuable si hay principiantes.",
          "Corta, clara y con menor carga mental. Puede cortar Libro III."
        ],
        [
          "Mapa 22 - Carrera oficial",
          "22 PL",
          "Modo recomendado para mapa base sin rondas fijas en v0.74.",
          "Compensa Llamar Karmany, cartas mas utiles y progreso general sin alargar demasiado."
        ],
        [
          "Mapa 22 - Epica opcional",
          "25 PL",
          "Solo con jugadores que ya conocen el juego.",
          "Mas larga; Aeterna y Libro III aparecen con mas frecuencia."
        ],
        [
          "Mapa 41 - Rapida avanzada",
          "22 PL",
          "Mapa grande con menor duracion.",
          "Buena si se quiere exploracion amplia sin extender demasiado."
        ],
        [
          "Mapa 41 - Carrera oficial",
          "25 PL",
          "Modo recomendado para mapa avanzado en v0.74.",
          "Equilibra desarrollo, Karmany, Equipo, objetivos y Aeterna."
        ],
        [
          "Mapa 41 - Epica avanzada",
          "28 PL",
          "Jugadores experimentados.",
          "Finales mas grandes; mayor protagonismo de Libro III, Karmany N3 y Aeterna."
        ],
        [
          "Mapa 41 - Campaña / largo",
          "30 PL maximo",
          "Modo especial, narrativo o campaña.",
          "Puede favorecer motores economicos y bola de nieve. Usar con cautela."
        ]
      ],
      "numero_filas_datos": 7
    },
    {
      "indice_tabla_docx": 21,
      "seccion_precedente": "Resumen rapido para mesa",
      "columnas": [
        "Pregunta del jugador",
        "Respuesta corta para mesa"
      ],
      "filas": [
        [
          "Que hago en mi turno?",
          "Tienes 2 acciones. Elige entre Explorar, Mover, Interactuar con loseta, Combatir, Buscar/Vincular Karmany o Mejorar Libro."
        ],
        [
          "Como gano?",
          "Suma mas PL al final. No basta con pelear: tambien importan objetivos, misiones, Libro, Karmany y decisiones de mapa."
        ],
        [
          "Como consigo recursos o Equipo?",
          "Usa Interactuar con loseta si tu loseta permite Interactuar con loseta, renovar mercado o resolver otro Uso posterior."
        ],
        [
          "Cuando uso Resonancias?",
          "Principalmente en combate, para subir Poder o activar efectos tacticos."
        ],
        [
          "Cuando uso cada dado?",
          "Instinto: lo lanza la criatura enemiga antes de elegir Resonancia. Riesgo: solo Karmany Salvaje o efectos que lo permitan."
        ],
        [
          "Debo ir a Aeterna?",
          "No es obligatorio. Si llegas al Santuario antes de estar listo, usa Sintonia del Santuario para prepararte: gana 1 FA o roba 3 Resonancias y conserva 1, una vez por jugador."
        ],
        [
          "Que entrada recomiendas a principiantes?",
          "Explorar, Interactuar para obtener recursos, crear 1 Equipo basico si aparece Taller, mejorar Libro II y derrotar Bestias basicas/medias."
        ],
        [
          "Explorar activa Uso posterior?",
          "No. Explorar solo resuelve Al explorar. Uso posterior requiere Interactuar con loseta."
        ],
        [
          "Mover activa efectos de loseta?",
          "Si, puede activar Bonificacion de entrada. No activa Al explorar ni Uso posterior."
        ]
      ],
      "numero_filas_datos": 9
    },
    {
      "indice_tabla_docx": 22,
      "seccion_precedente": "Glosario basico",
      "columnas": [
        "Termino",
        "Definicion"
      ],
      "filas": [
        [
          "Adyacencia",
          "Dos losetas son adyacentes si comparten un lado completo."
        ],
        [
          "Al explorar",
          "Efecto que se resuelve inmediatamente cuando revelas y entras a una loseta oculta."
        ],
        [
          "Uso posterior",
          "Campo reutilizable de una loseta. Solo se resuelve gastando una accion Interactuar con loseta y eligiendo una opcion si tiene varias."
        ],
        [
          "Interactuar con loseta",
          "Accion principal que usa el Uso posterior de la loseta actual. Agrupa Interactuar con loseta, renovar mercado, mirar cartas u otros efectos indicados."
        ],
        [
          "Llamar Karmany",
          "Opcion de accion para encontrar una oportunidad de Karmany. Revela un Karmany visible, pero no lo obtienes automaticamente."
        ],
        [
          "Vincular Karmany",
          "Obtener un Karmany visible pagando costo, derrotando Defensa de vinculo o cumpliendo condicion."
        ],
        [
          "Karmany activo",
          "Criatura principal del jugador. Combate y usa su habilidad principal."
        ],
        [
          "Karmany en reserva",
          "Karmany guardado en el Libro. No usa habilidades salvo que una carta diga lo contrario."
        ],
        [
          "MN",
          "Material Natural. Recurso comun."
        ],
        [
          "MR",
          "Mineral Runico. Recurso comun."
        ],
        [
          "EK",
          "Esencia Karmica. Recurso comun."
        ],
        [
          "FA",
          "Fragmento Ancestral. Recurso raro; no cuenta como recurso basico."
        ],
        [
          "Craftear / Crear Equipo",
          "Ya no es accion principal. Se hace mediante Interactuar con loseta si la loseta o una carta lo permite."
        ],
        [
          "Defensa base",
          "Valor impreso de una Bestia, Jefe, Aeterna o Karmany antes de Instinto."
        ],
        [
          "Defensa efectiva",
          "Defensa base ajustada por Dado de Instinto. Es la cifra que debes igualar o superar."
        ],
        [
          "Dado de Instinto",
          "D6 enemigo: -2/-1/0/0/+1/+2 a Defensa. Se lanza antes de elegir Resonancia. No se usa en PvP."
        ],
        [
          "Hito de Progresion",
          "Proeza personal que da PL la primera vez que alcanzas N2, N3, Equipo Avanzado, Equipo Ancestral o Libro III."
        ],
        [
          "Mision de Entrenador",
          "Objetivo personal secreto. Al completarlo durante tu turno ganas 4 PL + 1 FA."
        ],
        [
          "Bonificacion de entrada",
          "Efecto breve de viaje al entrar voluntariamente en una loseta revelada. Maximo 2 por turno; primera entrada a cada loseta. Volver a la loseta inicial del turno no la activa."
        ]
      ],
      "numero_filas_datos": 19
    },
    {
      "indice_tabla_docx": 23,
      "seccion_precedente": "Estas respuestas deben aparecer en el libro y en la carta de ayuda rapida para evitar dudas durante una partida externa.",
      "columnas": [
        "Pregunta",
        "Respuesta oficial v0.74"
      ],
      "filas": [
        [
          "Puedo moverme a una loseta oculta?",
          "No. Para entrar a una loseta oculta debes Explorar."
        ],
        [
          "Explorar cuenta como moverse?",
          "Si. Revelas y entras, pero solo resuelves Al explorar. Explorar no activa Bonificacion de entrada ni Uso posterior."
        ],
        [
          "Puedo Explorar dos veces en mi turno?",
          "No. Explorar no puede repetirse en el mismo turno."
        ],
        [
          "Puedo Mover dos veces?",
          "Si, si ambas losetas estan reveladas y adyacentes. Cada movimiento puede activar Bonificacion de entrada, respetando el maximo de 2 por turno y una vez por loseta."
        ],
        [
          "Que hago si quiero recursos o Equipo?",
          "Usa Interactuar con loseta. La loseta dira si puedes Interactuar con loseta, renovar mercado o resolver otro Uso posterior."
        ],
        [
          "Craftear sigue siendo accion?",
          "No como accion principal visible. Crear Equipo se resuelve mediante Interactuar con loseta o por carta/habilidad que lo permita."
        ],
        [
          "Puedo pasar por una loseta con Bestia?",
          "Solo si declaras combate contra esa Bestia. No puede usarse como paso intermedio libre."
        ],
        [
          "Que pasa si pierdo contra una Bestia con mi Karmany inicial?",
          "Retrocedes a tu loseta previa, pero el Karmany inicial no se agota."
        ],
        [
          "Que pasa si pierdo con un Karmany no inicial?",
          "Retrocedes y ese Karmany queda agotado hasta el inicio de tu siguiente turno."
        ],
        [
          "Puedo seguir jugando si tengo un Karmany agotado?",
          "Si. No puedes combatir con ese Karmany hasta el inicio de tu siguiente turno, pero puedes usar otro Karmany disponible y realizar las demas acciones legales."
        ],
        [
          "Puedo Interactuar en una loseta con Bestia?",
          "No hasta derrotar la Bestia que bloquea la loseta."
        ],
        [
          "Que es el Dado de Instinto?",
          "Un D6 que ajusta Defensa enemiga en -2/-1/0/0/+1/+2. Se lanza despues de declarar combate y antes de elegir Resonancia."
        ],
        [
          "Se usa Instinto en PvP?",
          "No. PvP mantiene Defensa/Poder de los jugadores sin Dado de Instinto."
        ],
        [
          "Que gano al completar mi Mision?",
          "4 PL + 1 FA. Taladro de Cristal no duplica ese FA."
        ],
        [
          "Puntuan todos mis Karmany y Equipos?",
          "No. Solo los Hitos de Progresion: primer N2, primer N3, primer Avanzado, primer Ancestral y Libro III."
        ],
        [
          "Cuando se activa Bonificacion de entrada?",
          "Al entrar voluntariamente en una loseta ya revelada mediante Mover o movimiento voluntario. No al Explorar, empezar turno, retroceder o ser desplazado."
        ]
      ],
      "numero_filas_datos": 16
    },
    {
      "indice_tabla_docx": 24,
      "seccion_precedente": "Guia rapida para que un jugador nuevo entienda que plan seguir sin depender del creador del juego.",
      "columnas": [
        "Entrenador",
        "Primeras 2 rondas",
        "Ruta natural de victoria",
        "Consejo clave"
      ],
      "filas": [
        [
          "Alderion",
          "Explora, mira losetas y evita azar.",
          "Objetivos de exploracion, informacion y recursos flexibles.",
          "No busques pelear de inmediato; convierte mapa abierto en objetivos."
        ],
        [
          "Lyra",
          "Prepara EK y usa Llamar. Una vez por ronda puedes buscar y vincular dentro de la misma accion.",
          "Vinculo, N2/N3 y Libro III.",
          "Ahorra acciones con tu especialidad; no necesitas depender siempre de una loseta de Vinculo guiado."
        ],
        [
          "Dorian",
          "Prepara mano y acercate a rivales con igual o mas PL desde ronda 2.",
          "PvP, presion y Objetivos de confrontacion.",
          "Tu primer PvP de la ronda gana +3 Poder; cambia de rival cuando la Tregua cierre un objetivo."
        ],
        [
          "Nara",
          "Crea Basicos sin Taller y avanza hacia N2 para abrir Equipos Avanzados.",
          "3 Equipos, Equipo Ancestral y desarrollo.",
          "El Ancestral sigue necesitando Forja; reserva FA para el cierre."
        ],
        [
          "Maelis",
          "Roba y filtra Resonancias; guarda una +0 para convertirla en +4.",
          "Combate tactico y control de mano.",
          "Espera la tirada de Instinto antes de decidir que Resonancia gastar."
        ],
        [
          "Kael",
          "Caza Basicas/Medias y convierte recompensas en progreso.",
          "PvE, Jefes y ruta a Aeterna.",
          "Tu +2 funciona hasta Legendarias; prepara Libro, N3 y Equipo antes del intento."
        ],
        [
          "Saira",
          "Muevete, entra a losetas nuevas y mira niveles superiores.",
          "Posicionamiento, exploracion por niveles y objetivos de mapa.",
          "Gana tempo visitando niveles y losetas que otros ignoran."
        ],
        [
          "Oryn",
          "Prepara mano antes de arriesgar. Usa tu activa cuando una tirada mala destruiria el plan.",
          "Dado de Riesgo y combates explosivos.",
          "Una vez por ronda puedes tratar 1-2 como 3 en el dado habilitado por tu activa."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 25,
      "seccion_precedente": "14.1 Accion oficial: Llamar / Vincular Karmany",
      "columnas": [
        "Campo",
        "Regla v0.74"
      ],
      "filas": [
        [
          "Nombre visible recomendado",
          "Llamar / Vincular Karmany."
        ],
        [
          "Costo",
          "1 accion."
        ],
        [
          "Opcion A: Llamar",
          "En una loseta revelada de Nivel 1 o superior que no este bloqueada por Bestia, mira 2 Karmany del mismo nivel que la loseta. Elige 1 y colocalo visible en tu loseta; el otro va al fondo del mazo."
        ],
        [
          "Limite de Llamar",
          "Maximo 1 vez por ronda por jugador."
        ],
        [
          "Duracion",
          "El Karmany visible permanece hasta el final del proximo turno del jugador que lo revelo."
        ],
        [
          "Compensacion",
          "No hay recompensa por rechazar voluntariamente un Karmany. Llamar existe para generar una oportunidad de vinculo, no como accion de recursos."
        ],
        [
          "Opcion B: Vincular",
          "Si hay un Karmany visible, paga su costo o cumple su requisito. Si eliges derrotar su Defensa de vinculo, el Karmany no vinculado lanza Dado de Instinto antes de que elijas tu Resonancia."
        ],
        [
          "Aclaracion",
          "Llamar no revela losetas, no cuenta como Explorar y no activa Al explorar ni Uso posterior. Una loseta de Vinculo guiado puede buscar y vincular dentro de una sola accion Interactuar."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 26,
      "seccion_precedente": "14.2 Distribucion funcional y garantias del mapa 41",
      "columnas": [
        "Zona / cantidad",
        "Distribucion funcional v0.74",
        "Regla de seteo"
      ],
      "filas": [
        [
          "N1 - 18 losetas",
          "8 economia/recurso; 4 fuentes de Bestia Basica; 2 crafteo basico; 2 Vinculo guiado N1; 2 movimiento/informacion.",
          "En mapa 41 reparte las 4 fuentes de Bestia Basica entre los cuatro sectores. Separa los 2 Talleres y los 2 Vinculos para que no queden concentrados en un solo sector. Bonificacion de entrada no cambia la aleatoriedad: premia viajar entre losetas reveladas, no su posicion fija."
        ],
        [
          "N2 - 12 losetas",
          "4 fuentes de Bestia Media; 3 Vinculo guiado N2; 2 crafteo/desarrollo; 1 PvP; 1 Libro/recurso; 1 movimiento/informacion.",
          "Distribuye las 4 fuentes de Bestia Media alrededor del anillo. Los 2 accesos de crafteo deben quedar separados y los 3 Vinculos no deben quedar todos contiguos."
        ],
        [
          "N3 - 6 losetas",
          "2 Bestia Compleja/FA; 1 Vinculo guiado N3; 1 Forja avanzada/FA; 1 PvP; 1 Resonancia/preparacion final.",
          "Mantiene las seis funciones alrededor del anillo interior. La Forja convierte 2 recursos comunes en 1 FA una vez por jugador; N3 sigue siendo zona de cierre, no de farmeo comun."
        ],
        [
          "Centro - 1 loseta",
          "Santuario de Aeterna.",
          "Permanece como climax unico. Aeterna conserva sus requisitos y Defensa."
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 27,
      "seccion_precedente": "14.3 Objetivos Publicos v0.74",
      "columnas": [
        "Codigo",
        "Nombre",
        "Condicion",
        "Recompensa"
      ],
      "filas": [
        [
          "OP-E01",
          "Cartografo Experto",
          "Ser el primer jugador en visitar 5 losetas distintas.",
          "3 PL"
        ],
        [
          "OP-E02",
          "Explorador de Ruinas",
          "Ser el primer jugador en revelar 4 losetas durante la partida.",
          "3 PL"
        ],
        [
          "OP-E03",
          "Caminante de Vael",
          "Ser el primer jugador en entrar mediante Mover en 3 losetas reveladas distintas.",
          "3 PL"
        ],
        [
          "OP-D01",
          "Primer Vinculo",
          "Ser el primer jugador en vincular 1 Karmany no inicial.",
          "3 PL"
        ],
        [
          "OP-D02",
          "Forja Consistente",
          "Ser el primer jugador con 3 Equipos equipados.",
          "4 PL"
        ],
        [
          "OP-D03",
          "Libro Despierto",
          "Ser el primer jugador en mejorar a Libro II y tener 1 Karmany en reserva.",
          "4 PL"
        ],
        [
          "OP-C01",
          "Cazador de Bruma",
          "Ser el primer jugador en derrotar 3 Bestias.",
          "4 PL"
        ],
        [
          "OP-C02",
          "Mano Resonante",
          "Ser el primer jugador en jugar 3 Resonancias en combates distintos.",
          "4 PL"
        ],
        [
          "OP-C03",
          "Duelista del Eco",
          "Ser el primer jugador en ganar 1 PvP desde ronda 2 o posterior.",
          "4 PL"
        ],
        [
          "OP-A01",
          "Dominio Territorial",
          "Ser el primer jugador en entrar a 2 losetas Nivel 3 distintas.",
          "5 PL"
        ],
        [
          "OP-A02",
          "Rumbo al Santuario",
          "Ser el primer jugador en llegar al Santuario con Libro II o superior.",
          "4 PL"
        ],
        [
          "OP-A03",
          "Preparacion Final",
          "Ser el primer jugador en terminar su turno con Libro II o superior, 2 Equipos y 1 FA.",
          "5 PL"
        ]
      ],
      "numero_filas_datos": 12
    },
    {
      "indice_tabla_docx": 28,
      "seccion_precedente": "14.4 Misiones de Entrenador v0.74",
      "columnas": [
        "Codigo",
        "Entrenador / Mision",
        "Condicion",
        "Recompensa"
      ],
      "filas": [
        [
          "ME-A1*",
          "Alderion - Cartografo del Primer Eco",
          "Revela 3 losetas y entra al menos una vez en Nivel 2 o superior.",
          "4 PL + 1 FA"
        ],
        [
          "ME-A2",
          "Alderion - Mapa de Legado",
          "Revela 2 losetas y mejora tu Libro a Nivel II.",
          "4 PL + 1 FA"
        ],
        [
          "ME-L1*",
          "Lyra - Vinculos del Camino",
          "Vincula 2 Karmany no iniciales.",
          "4 PL + 1 FA"
        ],
        [
          "ME-L2",
          "Lyra - Guardian de Dos Ecos",
          "Vincula al menos 1 Karmany Nivel 2 y mejora tu Libro a Nivel II.",
          "4 PL + 1 FA"
        ],
        [
          "ME-D1*",
          "Dorian - Rival de Vael",
          "Gana 1 PvP y derrota 1 Bestia en rondas distintas.",
          "4 PL + 1 FA"
        ],
        [
          "ME-D2",
          "Dorian - Duelo Preparado",
          "Gana 1 PvP y termina un turno con Libro II o superior.",
          "4 PL + 1 FA"
        ],
        [
          "ME-N1*",
          "Nara - Forja Personal",
          "Termina tu turno con 2 Equipos equipados y Libro II o superior.",
          "4 PL + 1 FA"
        ],
        [
          "ME-N2",
          "Nara - Arsenal Escalonado",
          "Crea al menos 1 Equipo Basico y 1 Equipo Avanzado durante la partida.",
          "4 PL + 1 FA"
        ],
        [
          "ME-M1*",
          "Maelis - Resonancia Decisiva",
          "Gana 2 combates en los que hayas jugado una Resonancia.",
          "4 PL + 1 FA"
        ],
        [
          "ME-M2",
          "Maelis - Eco Transformado",
          "Gana 1 combate usando una Resonancia +0 modificada por un efecto y mejora tu Libro a Nivel II.",
          "4 PL + 1 FA"
        ],
        [
          "ME-K1*",
          "Kael - Cazador del Umbral",
          "Derrota 2 Bestias; al menos una debe ser Media o superior.",
          "4 PL + 1 FA"
        ],
        [
          "ME-K2",
          "Kael - Camino del Cazador",
          "Derrota 1 Bestia Media o superior y entra a una loseta Nivel 3.",
          "4 PL + 1 FA"
        ],
        [
          "ME-S1*",
          "Saira - Cartografia Viva",
          "Visita 5 losetas distintas e incluye al menos una N2 y una N3.",
          "4 PL + 1 FA"
        ],
        [
          "ME-S2",
          "Saira - Ruta al Centro",
          "Explora 2 losetas y entra al Santuario de Aeterna.",
          "4 PL + 1 FA"
        ],
        [
          "ME-O1*",
          "Oryn - Apuesta Victoriosa",
          "Gana 2 combates en los que hayas lanzado el Dado de Riesgo.",
          "4 PL + 1 FA"
        ],
        [
          "ME-O2",
          "Oryn - Riesgo Calculado",
          "Lanza el Dado de Riesgo en 3 combates y mejora tu Libro a Nivel II.",
          "4 PL + 1 FA"
        ]
      ],
      "numero_filas_datos": 16
    },
    {
      "indice_tabla_docx": 29,
      "seccion_precedente": "14.5 Guia de aprendizaje para primera partida - sin puntuacion",
      "columnas": [
        "Codigo",
        "Sugerencia para principiantes",
        "Objetivo de aprendizaje",
        "Puntuacion"
      ],
      "filas": [
        [
          "LEG-01",
          "Primer Equipo",
          "Intenta: crea tu primer Equipo.",
          "Sin PL"
        ],
        [
          "LEG-02",
          "Primer Vínculo",
          "Intenta: vincula tu primer Karmany no inicial.",
          "Sin PL"
        ],
        [
          "LEG-03",
          "Primera Bestia",
          "Intenta: derrota tu primera Bestia.",
          "Sin PL"
        ],
        [
          "LEG-04",
          "Libro II",
          "Intenta: mejora tu Libro a Nivel II.",
          "Sin PL"
        ],
        [
          "LEG-05",
          "Primer Llamado",
          "Intenta: usa Llamar Karmany por primera vez.",
          "Sin PL"
        ],
        [
          "LEG-06",
          "Primera Resonancia",
          "Intenta: juega tu primera Resonancia en combate.",
          "Sin PL"
        ],
        [
          "LEG-07",
          "Primer FA",
          "Intenta: consigue tu primer FA.",
          "Sin PL"
        ],
        [
          "LEG-08",
          "Primera N3",
          "Intenta: entra por primera vez a una loseta Nivel 3.",
          "Sin PL"
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 30,
      "seccion_precedente": "Estas erratas deben usarse para resolver discusiones de mesa y prevenir abusos de palabras poco definidas.",
      "columnas": [
        "Texto ambiguo",
        "Texto oficial v0.74"
      ],
      "filas": [
        [
          "Mover",
          "Mover cambia tu posicion entre losetas reveladas adyacentes y puede activar Bonificacion de entrada. No activa Al explorar ni Uso posterior."
        ],
        [
          "Al explorar",
          "Solo se resuelve cuando la loseta se revela por primera vez mediante la accion Explorar."
        ],
        [
          "Entrar",
          "Entrar significa colocar tu meeple en una loseta por Explorar, Mover o un efecto. Explorar activa solo Al explorar; Mover o movimiento voluntario puede activar Bonificacion de entrada; Uso posterior siempre requiere Interactuar."
        ],
        [
          "Interactuar con loseta",
          "Reemplaza a Recolectar, Craftear, Renovar mercado y otros usos de loseta como acciones separadas. Se usa el campo Uso posterior de la loseta."
        ],
        [
          "Craftear / Crear Equipo",
          "No es accion principal. Debe decir: Interactuar — craftea/crea 1 Equipo pagando su costo, si la loseta o carta lo permite."
        ],
        [
          "PvP",
          "No es accion separada. Se declara usando Combatir cuando una carta, loseta o efecto lo habilite."
        ],
        [
          "Llamar Karmany",
          "Usar nombre visible Llamar / Vincular Karmany. Llamar no es Explorar, no revela loseta y solo muestra Karmany del mismo nivel que la loseta actual."
        ],
        [
          "Loseta amenazada",
          "Si una loseta tiene Bestia revelada, no se puede Interactuar con ella ni usarla como paso libre hasta derrotar esa Bestia."
        ],
        [
          "Cartas con texto de ruta",
          "Cualquier texto antiguo que mencione ruta se reemplaza por adyacencia, movimiento o exploracion segun corresponda. Solo los efectos de entrada definidos en v0.74 usan Bonificacion de entrada; no se activa Uso posterior automaticamente."
        ],
        [
          "Bonificacion de entrada",
          "Maximo 2 por turno. Cada loseta solo la otorga en tu primera entrada del turno; volver a la loseta inicial no la activa. Movimientos voluntarios gratuitos cuentan; Explorar y movimientos forzados no."
        ]
      ],
      "numero_filas_datos": 10
    },
    {
      "indice_tabla_docx": 31,
      "seccion_precedente": "Guia de ilustraciones",
      "columnas": [
        "Lugar del documento",
        "Imagen o grafico recomendado",
        "Objetivo UX"
      ],
      "filas": [
        [
          "Idea general",
          "Arte panoramico de 4 entrenadores y mapa hexagonal sin rutas.",
          "Comunicar aventura y competencia."
        ],
        [
          "Componentes",
          "Foto/diagrama de todos los componentes separados por tipo.",
          "Que el jugador identifique piezas rapidamente."
        ],
        [
          "Preparacion",
          "Vista cenital de mesa con mazos, descartes, mercado y recursos.",
          "Reducir dudas de setup."
        ],
        [
          "Losetas",
          "Anatomia de una loseta: nombre, nivel, iconos, Al explorar, Bonificacion de entrada, Uso posterior y limite.",
          "Explicar la lectura de los tres campos funcionales sin confundirlos."
        ],
        [
          "Movimiento",
          "Diagrama de hexagonos mostrando adyacencia por lado completo.",
          "Eliminar confusion de rutas."
        ],
        [
          "Turno",
          "Flujo visual: inicio de turno, accion 1, accion 2, fin de turno.",
          "Facilitar primera partida."
        ],
        [
          "Combate",
          "Ejemplo numerico: Defensa base -> Instinto -> Defensa efectiva; luego Poder total del jugador.",
          "Aclarar el orden y diferenciar Instinto de Riesgo."
        ],
        [
          "PvP",
          "Diagrama de dos jugadores comparando Poder y luego Resonancia Cruzada.",
          "Mostrar interaccion sin frustracion."
        ],
        [
          "Aeterna",
          "Escena del Santuario con checklist de requisitos.",
          "Mostrar clímax legendario."
        ],
        [
          "Carrera de Legado",
          "Marcador de PL con cierre al final de ronda.",
          "Explicar que no termina inmediatamente."
        ],
        [
          "FAQ",
          "Bloques visuales con pregunta/respuesta y iconos de accion.",
          "Resolver dudas recurrentes sin revisar todo el manual."
        ],
        [
          "Como jugar tu Entrenador",
          "8 mini tarjetas, una por Entrenador, con plan de primeras rondas y sus 2 Misiones de Entrenador.",
          "Ayudar a nuevos jugadores a entender su ruta sin imponer una estrategia unica."
        ],
        [
          "Bestia bloqueando",
          "Ejemplo de loseta con Bestia, entrada obligada a combate y liberacion de la loseta.",
          "Evitar malentendidos con bloqueo y paso intermedio."
        ],
        [
          "Karmany agotado",
          "Token de Agotado sobre un Karmany no inicial y ejemplo: se retira al inicio del siguiente turno.",
          "Aclarar que el estado es breve y no requiere contar rondas."
        ],
        [
          "Tablero central",
          "Vista superior con todos los mazos, descartes, mercado, objetivos por familia y recursos.",
          "Reducir errores de preparacion."
        ],
        [
          "Explorar / Mover / Interactuar",
          "Diagrama de tres columnas: Explorar = revelar + Al explorar; Mover = entrar + Bonificacion de entrada; Interactuar = Uso posterior.",
          "Mostrar por que moverse sigue aportando progreso cuando el mapa ya esta revelado."
        ],
        [
          "Llamar / Vincular Karmany",
          "Loseta revelada con 2 Karmany del mismo nivel, 1 visible y 1 al fondo; al lado, ejemplo de Vinculo guiado.",
          "Mostrar la diferencia entre accion universal y loseta especializada."
        ],
        [
          "Formato de cartas",
          "Plantilla comun: Nombre, Tipo, Coste si aplica, estadistica, Habilidad y texto de ambientacion.",
          "Estandarizar lectura y reducir busqueda visual entre tipos de carta."
        ]
      ],
      "numero_filas_datos": 18
    },
    {
      "indice_tabla_docx": 32,
      "seccion_precedente": "16.1 Entrenadores",
      "columnas": [
        "Codigo",
        "Entrenador",
        "Estilo",
        "Pasiva v0.74",
        "Activa v0.74",
        "Bonificacion inicial v0.74",
        "Funcion / balance"
      ],
      "filas": [
        [
          "E-01",
          "Alderion, Explorador Errante",
          "Exploracion / posicionamiento | Dificultad: media",
          "La primera vez que explores en cada ronda, mira 1 loseta oculta adyacente adicional del mismo nivel antes de elegir. Si revelas una loseta que miraste, despues de resolverla obten 1 recurso basico a eleccion. La primera vez que reveles una loseta Nivel 2 o superior en cada ronda, elige: obten 1 recurso basico adicional o roba 1 Resonancia.",
          "Una vez por ronda, despues de explorar una loseta oculta, roba 2 Resonancias y descarta 1.",
          "Mira 1 loseta Nivel 1 adyacente antes de tu primera exploracion.",
          "Reduce azar y convierte exploracion en progreso. Mejora su cierre sin dar PL directo."
        ],
        [
          "E-02",
          "Lyra, Guardiana de Vinculo",
          "Karmany / vinculo | Dificultad: media-alta",
          "La primera vez en cada ronda que intentes vincular, mira 1 Karmany adicional o reduce el costo en 1 recurso comun. No reduce FA. Tu primer vinculo de la partida: roba 2 Resonancias y descarta 1.",
          "Una vez por ronda, cuando uses Llamar Karmany, puedes intentar Vincular inmediatamente al elegido dentro de esa misma accion.",
          "Mira la primera carta del mazo de Karmany; puedes dejarla arriba o ponerla al fondo.",
          "Especialista de tempo: ahorra una accion al buscar y vincular. La loseta de Vinculo guiado sigue siendo util, pero Lyra depende menos de ella."
        ],
        [
          "E-03",
          "Dorian, Duelista de Vael",
          "PvP / presion | Dificultad: media",
          "Cuando ganas un PvP, roba 2 Resonancias y descarta 1.",
          "Una vez por ronda desde ronda 2, puedes iniciar PvP contra un rival en tu loseta o adyacente con igual o mas PL, aunque la loseta no lo habilite. En tu primer PvP de la ronda ganas +3 Poder. Tregua se aplica normalmente.",
          "Roba 1 Resonancia adicional durante la preparacion.",
          "Duelista de catch-up: encuentra enfrentamientos relevantes sin perseguir al jugador mas debil."
        ],
        [
          "E-04",
          "Nara, Forjadora Karmica",
          "Crafteo / Equipo | Dificultad: baja-media",
          "La primera vez que craftees en cada ronda, reduce el costo en 1 recurso comun. Nunca reduce FA.",
          "Una vez por ronda, puedes crear 1 Equipo Basico visible del mercado desde cualquier loseta revelada. Si estas en N2 o N3, puedes crear 1 Equipo Avanzado visible. Equipo Ancestral requiere Forja o efecto especifico.",
          "Mira la primera carta del mazo de Equipo; puedes dejarla arriba o ponerla al fondo.",
          "Especialista de Equipo: 3 Equipos y un Ancestral son metas reales si invierte bien; no ignora la progresion hacia N3."
        ],
        [
          "E-05",
          "Maelis, Tejedora de Resonancia",
          "Resonancia / control de mano | Dificultad: media",
          "La primera vez en cada ronda que juegues una Resonancia +0, roba 1 Resonancia.",
          "Una vez por ronda, una Resonancia +0 que juegues en combate obtiene +4 Poder.",
          "Roba 1 Resonancia adicional y luego descarta 1 Resonancia.",
          "Convierte cartas +0 en breakpoints reales de combate sin mantener estados permanentes."
        ],
        [
          "E-06",
          "Kael, Cazador del Umbral",
          "Bestias / PvE | Dificultad: baja-media",
          "La primera vez que combatas contra una Bestia media, compleja, jefe o legendaria en cada ronda, gana +2 Poder si no has iniciado PvP esta ronda. Contra Bestias basicas gana +1.",
          "Una vez por ronda, despues de derrotar una Bestia, elige: obten +2 recursos basicos del tipo de la recompensa, o mira la primera carta de Bestia del mazo correspondiente.",
          "Mira la primera carta del mazo de Bestias basicas y dejala arriba o ponla al fondo.",
          "Especialista PvE: conserva control temprano y obtiene ventaja real contra Aeterna sin asegurar la victoria."
        ],
        [
          "E-07",
          "Saira, Cartografa de Terrenos",
          "Posicionamiento / exploracion | Dificultad: media-alta",
          "La primera vez que entres en una loseta revelada nueva para ti en cada ronda, elige: obten 1 recurso basico o gana +1 Poder en tu proximo combate esta ronda. La primera vez que entres en una loseta de un nivel que no habias visitado esta partida, roba 1 Resonancia u obten 1 recurso basico.",
          "Una vez por ronda, despues de moverte, puedes mirar una loseta oculta N2/N3 adyacente o moverte 1 loseta revelada adicional.",
          "Mira 1 loseta Nivel 1 adyacente antes de tu primera exploracion.",
          "Gran movilidad y lectura del mapa sin rutas. Convierte visitar niveles nuevos en tempo real."
        ],
        [
          "E-08",
          "Oryn, Apostador del Eco",
          "Riesgo / dado | Dificultad: alta",
          "La primera vez que lances Dado de Riesgo en cada ronda: con 3-4 roba 1 Resonancia; con 5-6, si ganas, gana +1 PL. Maximo 2 PL por partida por esta pasiva.",
          "Una vez por ronda, permite que un Karmany no Salvaje lance Dado de Riesgo. Si ese lanzamiento sale 1 o 2, puedes tratarlo como 3.",
          "Roba 1 Resonancia adicional durante la preparacion.",
          "Especialista de riesgo: mantiene picos altos, pero puede neutralizar un fallo por ronda."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 33,
      "seccion_precedente": "16.2 Losetas de Inicio",
      "columnas": [
        "Codigo",
        "Nombre",
        "Funcion",
        "Iconos",
        "Al explorar",
        "Uso posterior",
        "Bonif. entrada / Limite"
      ],
      "filas": [
        [
          "I-01",
          "Refugio del Valle Jade",
          "Inicio equilibrado",
          "Material Natural",
          "No otorga recurso automatico al comenzar. El jugador inicia aqui solo con recursos comunes.",
          "Recolectar 2 Material Natural.",
          "Entrada: Obten 1 MN.\nLimite: -"
        ],
        [
          "I-02",
          "Campamento del Rio Bruma",
          "Inicio tactico",
          "Esencia Karmica",
          "No otorga recurso automatico al comenzar. La manipulacion de Resonancia se obtiene mediante Uso posterior.",
          "Recolectar 2 Esencia Karmica.",
          "Entrada: Obten 1 EK.\nLimite: -"
        ],
        [
          "I-03",
          "Puesto Rocoso",
          "Inicio de crafteo fisico",
          "Mineral Runico",
          "No otorga recurso automatico al comenzar. La ventaja de crafteo se aplica mediante Uso posterior.",
          "Recolectar 2 Mineral Runico.",
          "Entrada: Obten 1 MR.\nLimite: -"
        ],
        [
          "I-04",
          "Sendero del Primer Vinculo",
          "Inicio flexible",
          "MN / EK",
          "No otorga recurso automatico al comenzar. Su flexibilidad se aplica en el uso posterior.",
          "Recolectar 2 MN o 2 EK.",
          "Entrada: Obten 1 MN o 1 EK.\nLimite: -"
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 34,
      "seccion_precedente": "16.3 Losetas Nivel 1 base",
      "columnas": [
        "Codigo",
        "Nombre",
        "Funcion",
        "Iconos",
        "Al explorar",
        "Uso posterior",
        "Bonif. entrada / Limite"
      ],
      "filas": [
        [
          "N1-01",
          "Bosque de Raices",
          "Recoleccion de MN",
          "Material Natural",
          "Elige: recolecta 2 MN; o roba 2 Resonancias y descarta 1.",
          "Recolectar 2 MN.",
          "Entrada: Obten 1 MN.\nLimite: -"
        ],
        [
          "N1-02",
          "Mina Pequena",
          "Recoleccion de MR",
          "Mineral Runico",
          "Elige: recolecta 2 MR; o mira 2 cartas de Equipo, deja 1 visible y devuelve la otra abajo.",
          "Recolectar 2 MR.",
          "Entrada: Obten 1 MR.\nLimite: -"
        ],
        [
          "N1-03",
          "Arroyo Karmico",
          "Recoleccion de EK",
          "Esencia Karmica",
          "Elige: recolecta 2 EK; o roba 2 Resonancias y descarta 1.",
          "Recolectar 2 EK.",
          "Entrada: Obten 1 EK.\nLimite: -"
        ],
        [
          "N1-04",
          "Campamento Antiguo",
          "Interactuar: crafteo basico",
          "Taller / MN",
          "Elige: craftea 1 Equipo basico pagando su costo normal; o recolecta 2 MN.",
          "Craftear 1 Equipo basico o recolectar 2 MN.",
          "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo.\nLimite: No permite craftear Equipo avanzado o ancestral."
        ],
        [
          "N1-05",
          "Sendero Verde",
          "Bestia Basica / senda",
          "Bestia / MN / Movimiento",
          "Elige: revela 1 Bestia Basica y combatela; o recolecta 2 MN.",
          "Enfrentar 1 Bestia Basica o moverte 1 loseta revelada adyacente.",
          "Entrada: +1 Poder contra tu proxima Bestia este turno.\nLimite: Si la Bestia no es derrotada, permanece bloqueando la loseta."
        ],
        [
          "N1-06",
          "Claro de Resonancia",
          "Cartas de Resonancia",
          "Resonancia / EK",
          "Elige: roba 3 Resonancias y descarta 1; o recolecta 2 EK.",
          "Robar 1 Resonancia y descartar 1.",
          "Entrada: Roba 1 Resonancia y descarta 1.\nLimite: -"
        ],
        [
          "N1-07",
          "Ruinas del Eco",
          "Bestia Basica / recurso flexible",
          "Bestia / MR / EK",
          "Elige: revela 1 Bestia Basica y combatela; o recolecta 2 MR o 2 EK.",
          "Enfrentar 1 Bestia Basica o recolectar 2 MR o 2 EK.",
          "Entrada: Obten 1 MR o 1 EK.\nLimite: Si la Bestia no es derrotada, permanece bloqueando la loseta."
        ],
        [
          "N1-08",
          "Puente de Musgo",
          "Vinculo guiado N1 / conexion",
          "Karmany / Movimiento",
          "Mira 2 Karmany N1, elige 1 y dejalo visible aqui; el otro va al fondo. Alternativamente, mira una loseta N2 adyacente sin revelarla.",
          "Vinculo guiado N1: mira 2 Karmany N1, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese en su lugar.",
          "Entrada: Mira la primera carta de Karmany N1; dejala arriba o abajo.\nLimite: Vinculo guiado maximo 1 vez por turno."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 35,
      "seccion_precedente": "16.4 Losetas Nivel 1 adicionales mapa 41",
      "columnas": [
        "Codigo",
        "Nombre",
        "Funcion",
        "Iconos",
        "Al explorar",
        "Uso posterior",
        "Bonif. entrada / Limite"
      ],
      "filas": [
        [
          "N1-09",
          "Pradera de Luma",
          "Movimiento / informacion",
          "Movimiento / Ojo",
          "Elige: muevete 1 loseta revelada adyacente; o mira una loseta Nivel 2 adyacente sin revelarla.",
          "Moverte 1 loseta revelada o mirar una loseta oculta adyacente.",
          "Entrada: Mira 1 loseta oculta adyacente.\nLimite: -"
        ],
        [
          "N1-10",
          "Pozo de Bruma",
          "Resonancia / EK",
          "EK / Resonancia",
          "Elige: recolecta 2 EK; o roba 2 Resonancias y descarta 1.",
          "Recolectar 2 EK o robar 1 Resonancia y descartar 1.",
          "Entrada: Roba 1 Resonancia y descarta 1.\nLimite: -"
        ],
        [
          "N1-11",
          "Rocas del Alba",
          "Mineral / conversion",
          "MR",
          "Elige: recolecta 2 MR; o cambia 2 MN por 2 MR.",
          "Recolectar 2 MR.",
          "Entrada: Obten 1 MR.\nLimite: -"
        ],
        [
          "N1-12",
          "Sendero Partido",
          "Movimiento / informacion",
          "Movimiento / Ojo",
          "Elige: muevete a una loseta revelada adyacente; o mira una loseta Nivel 2 adyacente.",
          "Moverte 1 loseta revelada o mirar una loseta oculta adyacente.",
          "Entrada: Mira 1 loseta oculta adyacente.\nLimite: -"
        ],
        [
          "N1-13",
          "Refugio Menor",
          "Vinculo guiado N1 / refugio",
          "Karmany / MN",
          "Elige: mira 2 Karmany N1, deja 1 visible y devuelve el otro al fondo; o recolecta 2 MN.",
          "Vinculo guiado N1: mira 2 Karmany N1, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 MN.",
          "Entrada: Mira la primera carta de Karmany N1; dejala arriba o abajo.\nLimite: Vinculo guiado maximo 1 vez por turno."
        ],
        [
          "N1-14",
          "Hierbas de Vael",
          "Bestia Basica / preparacion tactica",
          "Bestia / MN / Resonancia",
          "Elige: revela 1 Bestia Basica y combatela; o recolecta 2 MN.",
          "Enfrentar 1 Bestia Basica o robar 2 Resonancias y descartar 1.",
          "Entrada: +1 Poder contra tu proxima Bestia este turno.\nLimite: Si la Bestia no es derrotada, permanece bloqueando la loseta."
        ],
        [
          "N1-15",
          "Taller Improvisado",
          "Interactuar: crafteo basico",
          "Taller / MN",
          "Elige: craftea 1 Equipo basico pagando costo normal; o recolecta 2 MN.",
          "Craftear 1 Equipo basico o recolectar 2 MN.",
          "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo.\nLimite: No permite Equipo avanzado ni ancestral."
        ],
        [
          "N1-16",
          "Fuente Serena",
          "Resonancia / EK",
          "EK / Resonancia",
          "Elige: roba 2 Resonancias y descarta 1; o recolecta 2 EK.",
          "Recolectar 2 EK o robar 2 Resonancias y descartar 1.",
          "Entrada: Roba 1 Resonancia y descarta 1.\nLimite: -"
        ],
        [
          "N1-17",
          "Colina de Guardia",
          "Bestia Basica / informacion",
          "Bestia / Ojo / MR",
          "Elige: revela 1 Bestia Basica y combatela; o mira una loseta Nivel 2 adyacente sin revelarla.",
          "Enfrentar 1 Bestia Basica o recolectar 2 MR.",
          "Entrada: Mira 1 loseta oculta adyacente.\nLimite: Si la Bestia no es derrotada, permanece bloqueando la loseta."
        ],
        [
          "N1-18",
          "Cruce de Raices",
          "Conexion / recurso",
          "MN",
          "Elige: recolecta 2 MN, 2 MR o 2 EK.",
          "Recolectar 2 MN.",
          "Entrada: Obten 1 recurso comun a eleccion.\nLimite: Uso posterior solo da MN; Al explorar y Entrada permiten recurso flexible."
        ]
      ],
      "numero_filas_datos": 10
    },
    {
      "indice_tabla_docx": 36,
      "seccion_precedente": "16.5 Losetas Nivel 2 base",
      "columnas": [
        "Codigo",
        "Nombre",
        "Funcion",
        "Iconos",
        "Al explorar",
        "Uso posterior",
        "Bonif. entrada / Limite"
      ],
      "filas": [
        [
          "N2-01",
          "Nido de Bruma",
          "Bestia Media / EK",
          "Bestia / EK",
          "Elige: revela 1 Bestia Media y combatela; o recolecta 2 EK.",
          "Enfrentar 1 Bestia Media o recolectar 2 EK.",
          "Entrada: +1 Poder contra tu proxima Bestia Media o superior este turno.\nLimite: Si la Bestia no es derrotada, permanece bloqueando la loseta."
        ],
        [
          "N2-02",
          "Bosque de Vinculo",
          "Vinculo guiado N2",
          "Karmany / EK",
          "Elige: mira 2 Karmany N2, deja 1 visible y devuelve el otro al fondo; o recolecta 2 EK.",
          "Vinculo guiado N2: mira 2 Karmany N2, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 EK.",
          "Entrada: Mira la primera carta de Karmany N2; dejala arriba o abajo.\nLimite: Vinculo guiado maximo 1 vez por turno."
        ],
        [
          "N2-03",
          "Ruinas del Eco",
          "Bestia Media / Resonancia",
          "Bestia / EK / Resonancia",
          "Elige: revela 1 Bestia Media y combatela; si la derrotas, roba 2 Resonancias y conserva 1; o recolecta 2 EK.",
          "Enfrentar 1 Bestia Media o robar 2 Resonancias y conservar 1; descarta la otra.",
          "Entrada: Roba 1 Resonancia y descarta 1.\nLimite: Si la Bestia no es derrotada, permanece bloqueando la loseta."
        ],
        [
          "N2-04",
          "Atalaya Exterior",
          "Posicion estrategica / PvP inicial",
          "Duelo / Legado",
          "Elige: roba 1 Resonancia y mira una loseta N3 adyacente; o si hay jugador adyacente, puedes iniciar Duelo.",
          "Mirar una loseta oculta adyacente o iniciar Duelo contra jugador en la misma loseta o adyacente.",
          "Entrada: +1 Poder en tu proximo PvP este turno; si no hay rival legal, roba 1 y descarta 1 Resonancia.\nLimite: -"
        ],
        [
          "N2-05",
          "Paso de Cristal",
          "Crafteo avanzado / mineral",
          "MR / Taller",
          "Elige: recolecta 2 MR y mira 1 carta del mercado de Equipo; o craftea 1 Equipo Basico pagando su costo.",
          "Recolectar 2 MR o craftear 1 Equipo Basico/Avanzado si puedes pagar.",
          "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo.\nLimite: Maximo 1 crafteo por turno desde esta loseta."
        ],
        [
          "N2-06",
          "Santuario Quebrado",
          "Vinculo guiado N2 / EK",
          "Karmany / EK",
          "Elige: mira 2 Karmany N2, deja 1 visible y devuelve el otro al fondo; o recolecta 2 EK.",
          "Vinculo guiado N2: mira 2 Karmany N2, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 EK.",
          "Entrada: Mira la primera carta de Karmany N2; dejala arriba o abajo.\nLimite: Vinculo guiado maximo 1 vez por turno."
        ]
      ],
      "numero_filas_datos": 6
    },
    {
      "indice_tabla_docx": 37,
      "seccion_precedente": "16.6 Losetas Nivel 2 adicionales mapa 41",
      "columnas": [
        "Codigo",
        "Nombre",
        "Funcion",
        "Iconos",
        "Al explorar",
        "Uso posterior",
        "Bonif. entrada / Limite"
      ],
      "filas": [
        [
          "N2-07",
          "Garganta del Aullido",
          "Bestia Media / mano",
          "Bestia / Resonancia",
          "Elige: revela 1 Bestia Media y combatela; o roba 2 Resonancias y descarta 1.",
          "Enfrentar 1 Bestia Media o robar 2 Resonancias y descartar 1.",
          "Entrada: +1 Poder contra tu proxima Bestia Media o superior este turno.\nLimite: Si la Bestia no es derrotada, permanece bloqueando la loseta."
        ],
        [
          "N2-08",
          "Refugio de Karmany",
          "Vinculo guiado N2",
          "Karmany / EK",
          "Elige: mira 2 Karmany N2, deja 1 visible y devuelve el otro al fondo; o recolecta 2 EK.",
          "Vinculo guiado N2: mira 2 Karmany N2, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 EK.",
          "Entrada: Mira la primera carta de Karmany N2; dejala arriba o abajo.\nLimite: Vinculo guiado maximo 1 vez por turno; no reduce FA."
        ],
        [
          "N2-09",
          "Mercado de Ruinas",
          "Interactuar: Equipo / mercado",
          "Equipo / Taller",
          "Elige: mira 2 cartas de Equipo, deja 1 visible; o craftea 1 Equipo basico.",
          "Craftear 1 Equipo basico o renovar 1 carta del mercado de Equipo.",
          "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo.\nLimite: Solo 1 crafteo por turno."
        ],
        [
          "N2-10",
          "Puente de Atalaya",
          "Posicion / N3",
          "Movimiento / Ojo",
          "Elige: muevete 1 loseta revelada; o mira una loseta Nivel 3 adyacente.",
          "Moverte 1 loseta revelada o mirar una loseta oculta adyacente.",
          "Entrada: Mira 1 loseta N3 oculta adyacente.\nLimite: -"
        ],
        [
          "N2-11",
          "Nido Salvaje",
          "Bestia Media / Resonancia",
          "Bestia / Resonancia",
          "Elige: revela 1 Bestia Media y combatela; o roba 2 Resonancias y descarta 1.",
          "Enfrentar 1 Bestia Media o robar 2 Resonancias y descartar 1.",
          "Entrada: +1 Poder contra tu proxima Bestia Media o superior este turno.\nLimite: Si la Bestia no es derrotada, permanece bloqueando la loseta."
        ],
        [
          "N2-12",
          "Obelisco Menor",
          "Interactuar: Libro / EK",
          "Interactuar: Libro / EK",
          "Elige: recolecta 2 EK; o mejora tu Libro pagando su costo normal.",
          "Recolectar 2 EK o mejorar Libro.",
          "Entrada: Obten 1 EK.\nLimite: -"
        ]
      ],
      "numero_filas_datos": 6
    },
    {
      "indice_tabla_docx": 38,
      "seccion_precedente": "16.7 Losetas Nivel 3 base y Legendaria",
      "columnas": [
        "Codigo",
        "Nombre",
        "Funcion",
        "Iconos",
        "Al explorar",
        "Uso posterior",
        "Bonif. entrada / Limite"
      ],
      "filas": [
        [
          "N3-01",
          "Arena de Ruinas",
          "PvP / Resonancia",
          "Duelo / Legado / Resonancia",
          "Elige: inicia Duelo contra un jugador en la misma loseta o adyacente; o roba 3 Resonancias, conserva 2 y descarta 1.",
          "Iniciar Duelo contra jugador en la misma loseta o adyacente; o robar 2 Resonancias, conservar 1 y descartar 1.",
          "Entrada: Roba 1 Resonancia y descarta 1.\nLimite: Si pierdes un Duelo iniciado desde esta loseta, el ganador puede elegir recompensa PvP normal y ademas hacerte retroceder 1 loseta."
        ],
        [
          "N3-02",
          "Forja Antigua",
          "Interactuar: Equipo avanzado / mejora de Libro",
          "Taller / Mejora / MR",
          "Elige: craftea 1 Equipo avanzado o ancestral pagando su costo; o roba 3 cartas de Equipo y elige 1 para mercado/crafteo.",
          "Craftear 1 Equipo avanzado o ancestral; mejorar Libro si tienes recursos; o pagar 2 recursos comunes para obtener 1 FA.",
          "Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo.\nLimite: La conversion 2 recursos comunes -> 1 FA puede hacerse maximo una vez por jugador por partida. Maximo 1 crafteo por turno desde esta loseta."
        ],
        [
          "N3-03",
          "Cueva de Cristal Ancestral",
          "Bestia Compleja / Fragmento Ancestral",
          "Bestia / FA / MR",
          "Elige: revela 1 Bestia Compleja y combatela; si la derrotas obtienes +1 FA; o recolecta 1 FA; o recolecta 2 MR y roba 2 Resonancias y descarta 1.",
          "Enfrentar 1 Bestia Compleja, recolectar 2 MR o recolectar 1 FA.",
          "Entrada: +1 Poder contra tu proxima Bestia Compleja, Jefe o Legendaria este turno.\nLimite: Maximo 1 FA por jugador por ronda desde esta loseta."
        ],
        [
          "L-01",
          "Santuario de Aeterna",
          "Desafio final / Aeterna Draconis",
          "Legendario / Libro / FA / Legado",
          "Si no cumples requisitos, roba 2 Resonancias y descarta 1. Si cumples, puedes enfrentar a Aeterna Draconis pagando 1 FA o prepararte robando 3 Resonancias y descartando 1.",
          "Intentar Legendario si cumples requisitos; Sintonizar con Aeterna una vez por partida; o, si el Legendario ya fue derrotado, recolectar 2 EK una vez por ronda.",
          "Entrada: Si ya usaste Sintonia del Santuario, roba 1 Resonancia y descarta 1; si no, Sintonia reemplaza esta bonificacion.\nLimite: Requiere Libro III, 1 FA disponible para intento, ronda 6 o 7 en mapa 22 / 8 o 9 en mapa 41 y Karmany activo. Solo puede derrotarse una vez por partida."
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 39,
      "seccion_precedente": "16.8 Losetas Nivel 3 adicionales mapa 41",
      "columnas": [
        "Codigo",
        "Nombre",
        "Funcion",
        "Iconos",
        "Al explorar",
        "Uso posterior",
        "Bonif. entrada / Limite"
      ],
      "filas": [
        [
          "N3-04",
          "Puerta del Santuario",
          "Resonancia / preparacion final",
          "Resonancia",
          "Roba 3 Resonancias, conserva 2 y descarta 1.",
          "Roba 2 Resonancias, conserva 1 y descarta 1.",
          "Entrada: Roba 1 Resonancia y descarta 1.\nLimite: -"
        ],
        [
          "N3-05",
          "Santuario del Eco Ancestral",
          "Vinculo guiado N3",
          "Karmany / Resonancia",
          "Mira 2 Karmany N3, elige 1 y dejalo visible aqui; el otro va al fondo.",
          "Vinculo guiado N3: mira 2 Karmany N3, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese.",
          "Entrada: Mira la primera carta de Karmany N3; dejala arriba o abajo.\nLimite: Vinculo guiado maximo 1 vez por turno."
        ],
        [
          "N3-06",
          "Fisura Ancestral",
          "Bestia Compleja / FA",
          "Bestia / FA",
          "Elige: revela 1 Bestia Compleja y combatela; o recolecta 1 FA descartando 2 cartas de tu mano.",
          "Enfrentar 1 Bestia Compleja o recolectar 1 FA descartando 2 cartas.",
          "Entrada: +1 Poder contra tu proxima Bestia Compleja, Jefe o Legendaria este turno.\nLimite: Maximo 1 FA por jugador por ronda desde esta loseta."
        ]
      ],
      "numero_filas_datos": 3
    },
    {
      "indice_tabla_docx": 40,
      "seccion_precedente": "16.9 Karmany - 28 cartas",
      "columnas": [
        "Codigo",
        "Nombre",
        "Subtitulo",
        "Nivel",
        "Tipo",
        "Poder",
        "Def. vinculo base v0.74",
        "PL directo",
        "Obtencion v0.74",
        "Habilidad v0.74"
      ],
      "filas": [
        [
          "K-01",
          "Terrakor",
          "Coloso de Raices",
          "Inicial / Nivel 1",
          "Estable",
          "6",
          "-",
          "0 al vincular",
          "Karmany inicial",
          "Una vez por ronda, cuando combate contra una Bestia, gana +2 Poder. Este bono no puede aplicarse mas de una vez por ronda, aunque combata varias Bestias."
        ],
        [
          "K-02",
          "Aquaris",
          "Guardian de Bruma",
          "Inicial / Nivel 1",
          "Defensivo",
          "5",
          "-",
          "0 al vincular",
          "Karmany inicial",
          "Si pierdes contra una Bestia, evita el retroceso o reduce en 2 recursos basicos la perdida de derrota."
        ],
        [
          "K-03",
          "Pyrox",
          "Salamandra Ignea",
          "Inicial / Nivel 1",
          "Salvaje",
          "5",
          "-",
          "0 al vincular",
          "Karmany inicial",
          "Puedes lanzar el Dado de Riesgo 2.0 al combatir. Solo las caras 5-6 agregan Poder, pero el impacto es alto."
        ],
        [
          "K-04",
          "Lumirra",
          "Cria de Luz",
          "Inicial / Nivel 1",
          "Tactico",
          "5",
          "-",
          "0 al vincular",
          "Karmany inicial",
          "Una vez por combate, puedes descartar 1 Resonancia para robar 2 Resonancias y elegir 1 para ese combate; descarta la otra."
        ],
        [
          "K-05",
          "Floravia",
          "Custodia Verde",
          "Nivel 1",
          "Recolector",
          "5",
          "8",
          "0 al vincular",
          "Paga 2 MN + 1 EK o derrota Defensa 8",
          "Una vez por ronda, cuando recolectes MN, obten +2 MN adicionales."
        ],
        [
          "K-06",
          "Brisu",
          "Pequeno Veloz",
          "Nivel 1",
          "Tactico",
          "5",
          "8",
          "0 al vincular",
          "Paga 2 EK o derrota Defensa 8",
          "Despues de explorar una loseta Nivel 1, mira 1 loseta oculta adyacente."
        ],
        [
          "K-07",
          "Rocerno",
          "Cria de Piedra",
          "Nivel 1",
          "Defensivo",
          "5",
          "9",
          "0 al vincular",
          "Paga 2 MR + 1 MN o derrota Defensa 9",
          "La primera vez por ronda que una derrota te haga perder recursos basicos, pierde 2 recursos menos."
        ],
        [
          "K-08",
          "Mistolin",
          "Eco de Niebla",
          "Nivel 1",
          "Tactico",
          "5",
          "8",
          "0 al vincular",
          "Paga 2 EK",
          "Una vez por ronda, cuando robes Resonancias, roba 1 adicional y descarta 1."
        ],
        [
          "K-09",
          "Verdan",
          "Brote de Vael",
          "Nivel 1",
          "Estable",
          "6",
          "9",
          "0 al vincular",
          "Derrota Defensa 9",
          "No tiene efecto adicional. Su valor esta en su Poder estable superior para Nivel 1."
        ],
        [
          "K-10",
          "Brumak",
          "Rastreador de Niebla",
          "Nivel 2",
          "Tactico",
          "8",
          "12",
          "0 al vincular",
          "Paga 3 EK o derrota Defensa 12",
          "Contra Bestias en losetas Nivel 2, gana +2 Poder."
        ],
        [
          "K-11",
          "Rauk Colmillo",
          "Depredador Salvaje",
          "Nivel 2",
          "Salvaje",
          "8",
          "14",
          "0 al vincular",
          "Derrota Defensa 14",
          "Puede lanzar el Dado de Riesgo 2.0. Si obtiene 6 y gana, gana +1 PL adicional. Maximo una vez por partida."
        ],
        [
          "K-12",
          "Nimbara",
          "Guardiana de Lluvia",
          "Nivel 2",
          "Defensivo",
          "7",
          "12",
          "0 al vincular",
          "Paga 1 EK + 2 MR o derrota Defensa 12",
          "Cuando pierdas contra una Bestia media o compleja, pierde 2 recursos basicos menos."
        ],
        [
          "K-13",
          "Ferrak",
          "Mandibula Runica",
          "Nivel 2",
          "Estable",
          "9",
          "14",
          "0 al vincular",
          "Paga 2 MR + 2 MN o derrota Defensa 14",
          "Cuando combate contra Bestias medias, gana +2 Poder."
        ],
        [
          "K-14",
          "Selenix",
          "Zorro de Resonancia",
          "Nivel 2",
          "Tactico",
          "7",
          "12",
          "0 al vincular",
          "Paga 1 MN + 2 EK",
          "Una vez por ronda, despues de ganar un combate, roba 1 Resonancia."
        ],
        [
          "K-15",
          "Lignar",
          "Guardabosque Viejo",
          "Nivel 2",
          "Recolector",
          "7",
          "12",
          "0 al vincular",
          "Paga 2 MN + 1 EK o derrota Defensa 12",
          "Cuando recolectes mediante Interactuar con loseta, puedes convertir 1 recurso basico obtenido en otro recurso basico."
        ],
        [
          "K-16",
          "Volcrin",
          "Ala de Ceniza",
          "Nivel 2",
          "Salvaje",
          "8",
          "14",
          "0 al vincular",
          "Derrota Defensa 14",
          "Puedes lanzar el Dado de Riesgo 2.0. Si sale 1, ademas de la penalizacion del dado, descarta 1 Resonancia."
        ],
        [
          "K-17",
          "Orial",
          "Ciervo Luminico",
          "Nivel 2",
          "Defensivo",
          "8",
          "12",
          "0 al vincular",
          "Paga 3 EK o derrota Defensa 12",
          "Cuando defiendes en PvP, gana +2 Poder."
        ],
        [
          "K-18",
          "Torkal",
          "Tortuga de Ruinas",
          "Nivel 2",
          "Defensivo",
          "7",
          "14",
          "0 al vincular",
          "Paga 3 MR o derrota Defensa 14",
          "Si pierdes contra Bestia, puedes descartar 1 Resonancia en lugar de perder recursos basicos."
        ],
        [
          "K-19",
          "Velkar",
          "Acechador de Ruinas",
          "Nivel 3",
          "Tactico",
          "11",
          "16",
          "0 al vincular",
          "Derrota Defensa 16",
          "En PvP, el rival debe jugar o declarar su Resonancia antes que tu. Tu decides despues de verla."
        ],
        [
          "K-20",
          "Dravok",
          "Colmillo de Obsidiana",
          "Nivel 3",
          "Salvaje",
          "12",
          "18",
          "0 al vincular",
          "Derrota Defensa 18",
          "Puede lanzar el Dado de Riesgo 2.0. Si gana con resultado 6, obten 2 recursos basicos."
        ],
        [
          "K-21",
          "Celestia",
          "Guardiana del Santuario",
          "Nivel 3",
          "Defensivo",
          "11",
          "16",
          "0 al vincular",
          "Paga 1 FA + 2 EK o derrota Defensa 16",
          "La primera vez en cada ronda que pierdas un combate, no pierdes recursos basicos por esa derrota."
        ],
        [
          "K-22",
          "Runakar",
          "Titan de Cristal",
          "Nivel 3",
          "Estable",
          "13",
          "20",
          "0 al vincular",
          "Derrota Defensa 20 o paga 1 FA + 3 MR",
          "Gana +2 Poder contra Bestias complejas, Jefes o Legendarias."
        ],
        [
          "K-23",
          "Eryndra",
          "Ave de Resonancia",
          "Nivel 3",
          "Tactico",
          "11",
          "16",
          "0 al vincular",
          "Derrota Defensa 16 o paga 1 FA + 2 EK",
          "Una Resonancia +0 que uses en combate puede valer +4 Poder. Maximo una vez por combate."
        ],
        [
          "K-24",
          "Aeterna Draconis",
          "Guardian de Memoria",
          "Legendaria",
          "Ancestral / Legendario",
          "18",
          "26",
          "8 al derrotar",
          "Solo en Santuario de Aeterna. Requiere Libro III, 1 FA disponible para intento, ronda 6 o 7 en mapa base / 8 o 9 en mapa 41 y Karmany activo.",
          "Una vez por partida, puedes repetir una carta de Resonancia usada en combate. No entra al mercado normal. Cuenta como Karmany Legendario."
        ],
        [
          "K-25",
          "Zephyr",
          "Cria de Viento Bruma",
          "Inicial / Nivel 1",
          "Tactico / movilidad",
          "5",
          "-",
          "0 al vincular",
          "Karmany inicial",
          "Despues de explorar una loseta oculta, gana +2 Poder en tu proximo combate esta ronda. Si no combates este turno, roba 1 Resonancia al final del turno."
        ],
        [
          "K-26",
          "Umbrio",
          "Sombra del Primer Eco",
          "Inicial / Nivel 1",
          "Control / defensivo",
          "5",
          "-",
          "0 al vincular",
          "Karmany inicial",
          "Una vez por ronda, cuando una Bestia o rival te obligue a descartar una carta, puedes gastar 1 recurso basico para evitar ese descarte."
        ],
        [
          "K-27",
          "Gemmir",
          "Topo de Cristal Tierno",
          "Inicial / Nivel 1",
          "Recolector / forja",
          "5",
          "-",
          "0 al vincular",
          "Karmany inicial",
          "La primera vez por ronda que recolectes MN o MR, puedes convertir 1 recurso basico obtenido en otro recurso basico."
        ],
        [
          "K-28",
          "Vulkai",
          "Chispa Salvaje Menor",
          "Inicial / Nivel 1",
          "Salvaje controlado",
          "5",
          "-",
          "0 al vincular",
          "Karmany inicial",
          "Puede lanzar el Dado de Riesgo solo contra Bestias. Si gana con resultado 5 o 6, obten +1 recurso basico."
        ]
      ],
      "numero_filas_datos": 28
    },
    {
      "indice_tabla_docx": 41,
      "seccion_precedente": "16.10 Bestias - 24 cartas",
      "columnas": [
        "Codigo",
        "Nombre",
        "Clasificacion",
        "Nivel",
        "Def. base v0.74",
        "Recompensa v0.74",
        "Derrota v0.74",
        "Efecto v0.74"
      ],
      "filas": [
        [
          "B-01",
          "Garravol",
          "Depredador de Valle",
          "Basica",
          "8",
          "1 PL + 2 MN",
          "Descarta 2 recursos basicos de tu eleccion.",
          "Ninguno."
        ],
        [
          "B-02",
          "Picorroca",
          "Ave de Penasco",
          "Basica",
          "8",
          "1 PL + 2 MR",
          "Retrocede 1 loseta.",
          "Si usaste Dado de Riesgo 2.0, gana +2 Poder."
        ],
        [
          "B-03",
          "Raicillo Feral",
          "Brote Salvaje",
          "Basica",
          "9",
          "1 PL + 2 MN",
          "Pierdes 2 MN si tienes; si no, 2 recursos basicos de tu eleccion.",
          "Si tu Karmany es Recolector, gana +2 Poder en este combate."
        ],
        [
          "B-04",
          "Murcielago Bruma",
          "Criatura de Niebla",
          "Basica",
          "8",
          "1 PL + roba 3 Resonancias y descarta 1",
          "Descarta 1 Resonancia.",
          "Ninguno."
        ],
        [
          "B-05",
          "Cuernillo Verde",
          "Herbivoro Agresivo",
          "Basica",
          "9",
          "1 PL + 2 MN o 2 EK",
          "Descarta 2 recursos basicos de tu eleccion.",
          "No puede ser evitada con cartas de movimiento."
        ],
        [
          "B-06",
          "Limo de Runa",
          "Masa Karmica Menor",
          "Basica",
          "9",
          "1 PL + 2 EK",
          "Retrocede 1 loseta.",
          "Las Resonancias +0 no suman efectos contra esta Bestia."
        ],
        [
          "B-07",
          "Terranuk",
          "Bestia de Roca",
          "Media",
          "12",
          "2 PL + 2 MR",
          "Descarta 2 recursos basicos de tu eleccion y retrocedes 1 loseta.",
          "Si lo derrotas con Karmany Estable, obtienes +2 MN."
        ],
        [
          "B-08",
          "Brumacerno",
          "Bestia de Niebla",
          "Media",
          "14",
          "2 PL + 2 EK",
          "Retrocede 1 loseta y descarta 1 Resonancia.",
          "Las Resonancias +0 no pueden usarse contra esta Bestia."
        ],
        [
          "B-09",
          "Garraespina",
          "Depredador de Bosque",
          "Media",
          "12",
          "2 PL + 2 MN + roba 3 Resonancias y descarta 1",
          "Descarta 2 recursos basicos de tu eleccion.",
          "Si pierdes, no puedes recolectar en tu siguiente accion."
        ],
        [
          "B-10",
          "Vigia de Atalaya",
          "Guardian Salvaje",
          "Media",
          "14",
          "2 PL + mira una loseta oculta adyacente",
          "Retrocede 1 loseta.",
          "-"
        ],
        [
          "B-11",
          "Escarabajo Runico",
          "Insecto Mineral",
          "Media",
          "12",
          "2 PL + 2 MR",
          "Pierdes 2 MR si tienes; si no, 2 recursos basicos de tu eleccion.",
          "Si ganas con Catalizador equipado, gana +1 PL."
        ],
        [
          "B-12",
          "Aullador de Bruma",
          "Cazador Sonoro",
          "Media",
          "14",
          "2 PL + 2 EK",
          "Descarta 1 carta de tu mano.",
          "Antes del combate, debes jugar tu Resonancia boca abajo."
        ],
        [
          "B-13",
          "Raptor de Ruinas",
          "Depredador Antiguo",
          "Media",
          "14",
          "2 PL + puedes renovar 1 carta de Equipo del mercado",
          "Pierdes 2 recursos basicos y retrocedes.",
          "Si usas Herramienta equipada, gana +2 Poder contra esta Bestia."
        ],
        [
          "B-14",
          "Feraluz",
          "Criatura de Resonancia",
          "Media",
          "12",
          "2 PL + roba 3 Resonancias y descarta 1",
          "Descarta 1 Resonancia si tienes.",
          "Si no jugaste Resonancia en este combate, esta Bestia gana +1 Defensa."
        ],
        [
          "B-15",
          "Vermis de Cristal",
          "Criatura Subterranea",
          "Compleja",
          "18",
          "3 PL + 1 FA",
          "Descarta 2 recursos basicos de tu eleccion y 1 carta de la mano.",
          "Permanece si no es derrotada."
        ],
        [
          "B-16",
          "Colmillo de Ceniza",
          "Bestia Ignea",
          "Compleja",
          "16",
          "3 PL + 2 MR + 2 EK",
          "Descarta 3 recursos basicos de tu eleccion.",
          "Si usas Dado de Riesgo 2.0 y sacas 1, descarta tambien 1 Resonancia."
        ],
        [
          "B-17",
          "Guardian del Umbral",
          "Protector de Santuario",
          "Compleja",
          "20",
          "3 PL + 1 FA",
          "Retrocede 1 loseta y descarta 1 Resonancia.",
          "Solo puede enfrentarse si tienes Libro II o superior."
        ],
        [
          "B-18",
          "Cervix de Obsidiana",
          "Bestia de Cristal Negro",
          "Compleja",
          "18",
          "3 PL + roba 2 Equipo y conserva 1 del mazo; puedes dejarlo en mercado",
          "Pierdes 2 MR y retrocedes.",
          "Los efectos de Proteccion no evitan el retroceso contra esta Bestia."
        ],
        [
          "B-19",
          "Brumagor",
          "Titan de Niebla",
          "Compleja",
          "16",
          "3 PL + 2 EK + roba 3 Resonancias y descarta 1",
          "Descarta 2 Resonancias.",
          "Si ganas usando carta +3 o mayor, gana +1 PL."
        ],
        [
          "B-20",
          "Raiz Devora",
          "Planta Karmica Salvaje",
          "Compleja",
          "18",
          "3 PL + 2 MN + 1 FA",
          "Pierdes 1 recurso y no puedes moverte en tu siguiente accion.",
          "Si tu Karmany es Recolector, esta Bestia gana +1 Defensa."
        ],
        [
          "B-21",
          "Centinela Runico",
          "Armadura Viva",
          "Compleja",
          "20",
          "3 PL + 2 MR + roba 1 Resonancia",
          "Descarta 1 Equipo equipado de tu eleccion si tienes; si no, descarta 1 recurso basico de tu eleccion.",
          "Permanece si no es derrotada."
        ],
        [
          "B-22",
          "Custodio del Santuario",
          "Guardian Ancestral",
          "Jefe",
          "22",
          "5 PL + 1 FA",
          "Descarta 3 recursos basicos de tu eleccion y retrocedes 1 loseta.",
          "Solo puede enfrentarse con Libro II o superior."
        ],
        [
          "B-23",
          "Drakmaw",
          "Falso Dragon de Ruinas",
          "Jefe",
          "24",
          "6 PL + 2 FA + roba 2 Equipo y conserva 1 ancestral si esta disponible",
          "Pierdes 2 recursos basicos, 1 Resonancia y retrocedes 1 loseta.",
          "Durante este combate no puedes repetir ni modificar el Dado de Riesgo."
        ],
        [
          "B-24",
          "Eco de Aeterna",
          "Sombra de Memoria",
          "Jefe",
          "23",
          "5 PL + roba 2 Resonancias y conserva 1",
          "Descarta 1 Resonancia y pierde 2 EK.",
          "Si tienes Libro III, gana +2 Poder contra esta Bestia."
        ]
      ],
      "numero_filas_datos": 24
    },
    {
      "indice_tabla_docx": 42,
      "seccion_precedente": "16.11 Equipo - 36 cartas",
      "columnas": [
        "Codigo",
        "Nombre",
        "Rareza",
        "Costo v0.74",
        "Efecto v0.74"
      ],
      "filas": [
        [
          "EQ-01",
          "Cristal de Crecimiento",
          "Basico",
          "2 MN + 1 EK",
          "Tu Karmany gana +2 Poder contra Bestias."
        ],
        [
          "EQ-02",
          "Guante Runico",
          "Basico",
          "2 MR + 1 EK",
          "La primera Resonancia +0 que juegues en cada ronda gana +2 Poder."
        ],
        [
          "EQ-03",
          "Baculo de Bruma",
          "Basico",
          "2 MN + 1 MR",
          "Despues de Explorar, gana +2 Poder en tu proximo combate de ese turno."
        ],
        [
          "EQ-04",
          "Daga de Resonancia",
          "Basico",
          "2 MR",
          "Despues de un PvP, roba 1 Resonancia."
        ],
        [
          "EQ-05",
          "Nucleo Luminico",
          "Avanzado",
          "2 EK + 2 MR",
          "Una vez por ronda, antes de combatir, roba 2 Resonancias y conserva 1; descarta la otra."
        ],
        [
          "EQ-06",
          "Sello de Impacto",
          "Avanzado",
          "2 MR + 2 EK",
          "La primera vez por ronda que derrotes una Bestia media o compleja, gana +1 PL."
        ],
        [
          "EQ-07",
          "Anillo del Eco",
          "Avanzado",
          "2 MR + 2 EK",
          "Una vez por ronda, repite un Dado de Riesgo. Debes conservar el nuevo resultado."
        ],
        [
          "EQ-08",
          "Prisma Ancestral",
          "Ancestral",
          "1 FA + 2 EK",
          "La Resonancia que juegues en combate gana +2 Poder."
        ],
        [
          "EQ-09",
          "Catalizador de Aeterna",
          "Ancestral",
          "1 FA + 2 MR + 1 EK",
          "Contra Jefes o Legendarios, gana +4 Poder."
        ],
        [
          "EQ-10",
          "Armadura de Terracota",
          "Basico",
          "2 MR + 1 MN",
          "La primera vez por ronda que pierdas contra una Bestia, pierde 2 recursos basicos menos."
        ],
        [
          "EQ-11",
          "Capa de Bruma",
          "Basico",
          "2 MN + 1 EK",
          "La primera vez por ronda que pierdas contra una Bestia, no retrocedes."
        ],
        [
          "EQ-12",
          "Escudo de Raiz",
          "Basico",
          "3 MN",
          "Cuando defiendes en PvP, gana +2 Poder."
        ],
        [
          "EQ-13",
          "Brazal de Piedra",
          "Basico",
          "2 MR",
          "La primera vez por ronda que perderias MN o MR, evita hasta 2 de esos recursos."
        ],
        [
          "EQ-14",
          "Manto de Serenidad",
          "Avanzado",
          "2 EK + 1 MN",
          "La primera vez por ronda que una Bestia te obligue a descartar una Resonancia, ignora ese descarte."
        ],
        [
          "EQ-15",
          "Coraza Runica",
          "Avanzado",
          "2 MR + 2 EK",
          "Una vez por ronda, ignora el efecto negativo de una cara 1 o 2 del Dado de Riesgo."
        ],
        [
          "EQ-16",
          "Guardia del Libro",
          "Avanzado",
          "2 MR + 2 EK",
          "Una vez por ronda, despues de perder un combate, roba 2 Resonancias y conserva 1; descarta la otra."
        ],
        [
          "EQ-17",
          "Placa Ancestral",
          "Ancestral",
          "1 FA + 2 MR",
          "La primera vez por ronda que pierdas contra una Bestia compleja o jefe, no pierdes recursos."
        ],
        [
          "EQ-18",
          "Velo de Aeterna",
          "Ancestral",
          "1 FA + 2 EK",
          "Contra Jefes o Legendarios, puedes jugar hasta 2 Resonancias en ese combate. Este efecto es una excepcion al limite normal de 1 Resonancia por jugador por combate."
        ],
        [
          "EQ-19",
          "Pico Runico",
          "Basico",
          "2 MN + 1 MR",
          "Cuando recolectes MR, obten +2 MR adicionales. Maximo una vez por ronda."
        ],
        [
          "EQ-20",
          "Botas Ligeras",
          "Basico",
          "3 MN",
          "Una vez por ronda, si llegas a una loseta Nivel 2 o superior, puedes moverte 1 loseta revelada adyacente adicional sin gastar accion."
        ],
        [
          "EQ-21",
          "Brujula de Vael",
          "Basico",
          "2 MN + 1 EK",
          "Antes de Explorar, mira 1 loseta oculta adyacente."
        ],
        [
          "EQ-22",
          "Mochila Reforzada",
          "Basico",
          "2 MN",
          "Tu limite de mano aumenta a 7."
        ],
        [
          "EQ-23",
          "Lampara de Ruinas",
          "Avanzado",
          "2 MR + 1 MN",
          "La primera vez por ronda que explores una loseta Nivel 2, mira la primera carta del mazo de Bestias y puedes dejarla arriba o ponerla al fondo."
        ],
        [
          "EQ-24",
          "Cuerda de Atalaya",
          "Avanzado",
          "2 MN + 1 EK",
          "Una vez por ronda, despues de resolver una loseta, puedes moverte 1 loseta revelada adyacente."
        ],
        [
          "EQ-25",
          "Kit de Artesano",
          "Avanzado",
          "2 MN + 1 MR",
          "Tu primer Equipo basico que craftees cada ronda cuesta 1 recurso comun menos."
        ],
        [
          "EQ-26",
          "Taladro de Cristal",
          "Ancestral",
          "3 MR + 1 EK",
          "Una vez por partida, la primera vez que obtengas FA mediante una loseta o al derrotar una Bestia despues de crear este Equipo, obten +1 FA adicional. No se activa con Mision ni Sintonia."
        ],
        [
          "EQ-27",
          "Mapa de las Derivas",
          "Ancestral",
          "1 FA + 2 MN",
          "Antes de Explorar una loseta Nivel 3, mira hasta 2 losetas Nivel 3 ocultas adyacentes y elige cual explorar."
        ],
        [
          "EQ-28",
          "Colgante de Armonia",
          "Basico",
          "2 EK + 1 MR",
          "Tu primer vinculo de cada ronda cuesta 1 recurso comun menos. No reduce FA."
        ],
        [
          "EQ-29",
          "Piedra de Calma",
          "Basico",
          "2 EK",
          "Despues de perder un PvP, roba 1 Resonancia."
        ],
        [
          "EQ-30",
          "Amuleto de Raiz",
          "Basico",
          "2 MN + 1 EK",
          "Al final de tu turno, si no combatiste, roba 1 Resonancia."
        ],
        [
          "EQ-31",
          "Medallon del Eco",
          "Basico",
          "2 MR",
          "La primera vez por ronda que juegues una Resonancia +0, roba 1 Resonancia y descarta 1."
        ],
        [
          "EQ-32",
          "Reliquia de Vinculo",
          "Avanzado",
          "2 EK + 1 MN",
          "Tu primer Karmany Nivel 2 vinculado cada ronda cuesta 1 recurso comun menos. No reduce FA."
        ],
        [
          "EQ-33",
          "Totem del Guardian",
          "Avanzado",
          "2 EK + 2 MR",
          "Si tienes un Karmany Defensivo activo, gana +2 Poder contra Bestias."
        ],
        [
          "EQ-34",
          "Sello del Santuario",
          "Avanzado",
          "1 FA + 2 EK",
          "Contra Legendarios, gana +4 Poder."
        ],
        [
          "EQ-35",
          "Fragmento del Libro",
          "Ancestral",
          "1 FA + 2 EK",
          "Una vez por partida, despues de usar una Resonancia, devuelvela a tu mano en vez de descartarla."
        ],
        [
          "EQ-36",
          "Corona de Resonancia",
          "Ancestral",
          "1 FA + 2 EK + 1 MR",
          "Al final de la partida, si tienes Libro III, gana +3 PL."
        ]
      ],
      "numero_filas_datos": 36
    },
    {
      "indice_tabla_docx": 43,
      "seccion_precedente": "16.12 Resonancias - 40 cartas",
      "columnas": [
        "Codigo",
        "Nombre",
        "Tipo",
        "Valor v0.74",
        "Uso",
        "Efecto v0.74"
      ],
      "filas": [
        [
          "R-01",
          "Impulso Luminico",
          "Ataque",
          "+4",
          "Combate",
          "Si ganas, recupera 2 EK."
        ],
        [
          "R-02",
          "Golpe Salvaje",
          "Ataque",
          "+6",
          "Combate",
          "Despues del combate, descarta 1 carta de tu mano. Si tu Karmany no usa Dado de Riesgo, puedes lanzar el Dado de Riesgo 2.0; aplica resultados 1-6 completos. Ese dado no puede repetirse ni modificarse por otro efecto."
        ],
        [
          "R-03",
          "Corte de Bruma",
          "Ataque",
          "+4",
          "Combate",
          "Si estas en una loseta revelada o explorada este turno, roba 2 Resonancias y descarta 1."
        ],
        [
          "R-04",
          "Embate de Raiz",
          "Ataque",
          "+3",
          "Combate",
          "Si combates contra Bestia, gana +2 Poder adicional."
        ],
        [
          "R-05",
          "Furia Controlada",
          "Ataque",
          "+6",
          "PvP",
          "Solo PvP legal. Si pierdes, descarta 1 Resonancia adicional de tu mano si tienes. Puedes lanzar Dado de Riesgo 2.0 aunque tu Karmany no sea Salvaje; aplica resultados 1-6 completos. No puede combinarse con otro efecto que permita Dado en este PvP."
        ],
        [
          "R-06",
          "Chispa del Libro",
          "Ataque",
          "+3",
          "Combate",
          "Si tienes Libro II o III, roba 2 Resonancias y descarta 1."
        ],
        [
          "R-07",
          "Golpe Certero",
          "Ataque",
          "+4",
          "Combate",
          "Carta segura de buen valor. Si esta carta te hace igualar exactamente la Defensa, roba 1 Resonancia."
        ],
        [
          "R-08",
          "Resonancia Creciente",
          "Ataque",
          "+3",
          "Combate",
          "Si usas Karmany Estable, gana +2 Poder adicional."
        ],
        [
          "R-09",
          "Ruptura Runica",
          "Ataque",
          "+4",
          "Combate",
          "Si ganas contra Bestia, obten +2 MR."
        ],
        [
          "R-10",
          "Pulso de Batalla",
          "Ataque",
          "+4",
          "Combate",
          "En PvP, si el rival jugo una Resonancia en este combate, gana +2 Poder adicional; si no jugo Resonancia, gana +1 Poder adicional."
        ],
        [
          "R-11",
          "Destello Final",
          "Ataque",
          "+8",
          "Combate",
          "Solo puedes usarla en ronda 6 o 7. No puede usarse contra Aeterna. Despues descarta 2 recursos basicos."
        ],
        [
          "R-12",
          "Ira del Santuario",
          "Ataque",
          "+5",
          "Combate",
          "Contra Jefes o Legendario, gana +3 Poder adicional."
        ],
        [
          "R-13",
          "Defensa Instintiva",
          "Defensa",
          "+3",
          "Combate",
          "Si pierdes, no retrocedes."
        ],
        [
          "R-14",
          "Guardia de Raiz",
          "Defensa",
          "+0",
          "Reaccion",
          "Si pierdes contra Bestia, no pierdes recursos basicos. Si evita al menos 1 recurso perdido, roba 1 Resonancia."
        ],
        [
          "R-15",
          "Reflejo Karmico",
          "Defensa",
          "+3",
          "Combate",
          "Si pierdes PvP, el rival no puede robar carta ni asimilar carta. Si pierdes el PvP, roba 1 Resonancia."
        ],
        [
          "R-16",
          "Escudo Breve",
          "Defensa",
          "+4",
          "Combate",
          "Si pierdes, reduce la penalizacion en hasta 2 recursos basicos."
        ],
        [
          "R-17",
          "Paso Cubierto",
          "Defensa",
          "+0",
          "Reaccion",
          "Juega al sufrir un retroceso: evita ese retroceso y despues puedes moverte 1 loseta revelada adyacente."
        ],
        [
          "R-18",
          "Calma Interior",
          "Defensa",
          "+0",
          "Reaccion",
          "Cancela el descarte de 1 Resonancia provocado por derrota. Si cancelas ese descarte, roba 1 Resonancia y descarta 1."
        ],
        [
          "R-19",
          "Piel de Bruma",
          "Defensa",
          "+0",
          "Reaccion",
          "Juega cuando pierdas un combate: no retrocedes."
        ],
        [
          "R-20",
          "Ultima Defensa",
          "Defensa",
          "+5",
          "Combate",
          "Si pierdes de todos modos, roba 2 Resonancias y descarta 1."
        ],
        [
          "R-21",
          "Paso Silencioso",
          "Exploracion",
          "+0",
          "Reaccion",
          "Juega antes de un combate obligatorio contra Bestia para evitarlo. No funciona contra Jefes ni Legendarios."
        ],
        [
          "R-22",
          "Mirada del Sendero",
          "Exploracion",
          "+0",
          "Exploracion",
          "Mira 1 loseta oculta adyacente antes de explorar. Si es Nivel 1, puedes mirar otra Nivel 1 adyacente. Despues roba 1 Resonancia y descarta 1."
        ],
        [
          "R-23",
          "Visita Segura",
          "Exploracion",
          "+0",
          "Movimiento",
          "Despues de usar Mover para entrar en una loseta revelada nueva para ti, roba 2 Resonancias y descarta 1."
        ],
        [
          "R-24",
          "Avance Ligero",
          "Exploracion",
          "+0",
          "Movimiento",
          "Muevete 1 loseta revelada adicional. Si terminas en una loseta Nivel 2 o superior, roba 1 Resonancia."
        ],
        [
          "R-25",
          "Rastreo de Vael",
          "Exploracion",
          "+2",
          "Exploracion",
          "Si revelas Nivel 2, puedes mirar la primera Bestia antes de combatir. Si combates esa Bestia, gana +2 Poder."
        ],
        [
          "R-26",
          "Eco del Bosque",
          "Exploracion",
          "+0",
          "Exploracion",
          "Al explorar Nivel 1, recolecta 2 MN adicionales. Si ya estas en Nivel 2 o superior, puedes ganar 1 EK en vez de esos MN."
        ],
        [
          "R-27",
          "Brujula Espiritual",
          "Exploracion",
          "+0",
          "Exploracion",
          "Antes de Explorar, mira una loseta Nivel 3 oculta adyacente. Si es Santuario, roba 1 Resonancia; si no, roba 1 Resonancia y descarta 1."
        ],
        [
          "R-28",
          "Camino Abierto",
          "Exploracion",
          "+2",
          "Exploracion",
          "Despues de explorar, puedes moverte a una loseta revelada adyacente."
        ],
        [
          "R-29",
          "Pulso de Vinculo",
          "Vinculo",
          "+2",
          "Combate/Vinculo",
          "Si usas esta carta al derrotar un Karmany, paga 1 EK menos para vincularlo."
        ],
        [
          "R-30",
          "Llamado Sereno",
          "Vinculo",
          "+0",
          "Vinculo",
          "Mira 3 Karmany del mazo compatible con tu nivel actual; revela 1 y devuelve los otros abajo. Si no revelas o no puedes revelar un Karmany, gana 1 EK."
        ],
        [
          "R-31",
          "Cambio de Guardia",
          "Vinculo",
          "+0",
          "Reaccion",
          "Antes de combatir, cambia tu Karmany activo por uno en reserva sin gastar accion. El nuevo Karmany gana +1 Poder en este combate."
        ],
        [
          "R-32",
          "Resonancia Compartida",
          "Vinculo",
          "+2",
          "Combate",
          "Si tu Karmany fue vinculado esta ronda, gana +2 Poder adicional."
        ],
        [
          "R-33",
          "Marca de Confianza",
          "Vinculo",
          "+0",
          "Vinculo",
          "Al vincular un Karmany, paga 1 recurso comun menos. No reduce FA. Despues roba 1 Resonancia."
        ],
        [
          "R-34",
          "Eco de Compania",
          "Vinculo",
          "+0",
          "Final de turno",
          "Si tienes 2 o mas Karmany, roba 2 Resonancias y descarta 1."
        ],
        [
          "R-35",
          "Contraimpulso",
          "Reaccion",
          "+2",
          "Reaccion PvP",
          "Despues de que el rival juegue Resonancia, juega esta carta y gana +2 Poder adicional."
        ],
        [
          "R-36",
          "Mano Rapida",
          "Reaccion",
          "+0",
          "Reaccion",
          "Cuando un rival intente robar carta de tu mano o asimilar carta, descarta esta carta para cancelar ese efecto. Si cancelas el efecto, roba 1 Resonancia."
        ],
        [
          "R-37",
          "Instinto de Caza",
          "Reaccion",
          "+0",
          "Combate",
          "En un combate contra Bestia, gana +2 Poder."
        ],
        [
          "R-38",
          "Reserva Oculta",
          "Reaccion",
          "+0",
          "Reaccion",
          "Despues de descartar recursos basicos por una derrota, roba 1 Resonancia y descarta 1."
        ],
        [
          "R-39",
          "Destino Cambiante",
          "Reaccion",
          "+0",
          "Reaccion",
          "Despues de lanzar Dado de Riesgo 2.0, repite el dado, convierte un resultado 1 en 3, o cancela el descarte de la cara 2. Si repites, debes quedarte con el nuevo resultado. No puede combinarse con Anillo del Eco en el mismo combate."
        ],
        [
          "R-40",
          "Ultimo Aliento",
          "Reaccion",
          "+4",
          "Reaccion",
          "Si estas perdiendo un combate por 4 o menos, juega esta carta para sumar +4 Poder. Alternativamente, puedes lanzar Dado de Riesgo 2.0 aunque tu Karmany no sea Salvaje; ese dado no puede repetirse ni modificarse por otro efecto."
        ]
      ],
      "numero_filas_datos": 40
    },
    {
      "indice_tabla_docx": 44,
      "seccion_precedente": "16.13 Objetivos Publicos - set completo",
      "columnas": [
        "Codigo",
        "Nombre",
        "Condicion",
        "Recompensa"
      ],
      "filas": [
        [
          "OP-E01",
          "Cartografo Experto",
          "Ser el primer jugador en visitar 5 losetas distintas.",
          "3 PL"
        ],
        [
          "OP-E02",
          "Explorador de Ruinas",
          "Ser el primer jugador en revelar 4 losetas durante la partida.",
          "3 PL"
        ],
        [
          "OP-E03",
          "Caminante de Vael",
          "Ser el primer jugador en entrar mediante Mover en 3 losetas reveladas distintas.",
          "3 PL"
        ],
        [
          "OP-D01",
          "Primer Vinculo",
          "Ser el primer jugador en vincular 1 Karmany no inicial.",
          "3 PL"
        ],
        [
          "OP-D02",
          "Forja Consistente",
          "Ser el primer jugador con 3 Equipos equipados.",
          "4 PL"
        ],
        [
          "OP-D03",
          "Libro Despierto",
          "Ser el primer jugador en mejorar a Libro II y tener 1 Karmany en reserva.",
          "4 PL"
        ],
        [
          "OP-C01",
          "Cazador de Bruma",
          "Ser el primer jugador en derrotar 3 Bestias.",
          "4 PL"
        ],
        [
          "OP-C02",
          "Mano Resonante",
          "Ser el primer jugador en jugar 3 Resonancias en combates distintos.",
          "4 PL"
        ],
        [
          "OP-C03",
          "Duelista del Eco",
          "Ser el primer jugador en ganar 1 PvP desde ronda 2 o posterior.",
          "4 PL"
        ],
        [
          "OP-A01",
          "Dominio Territorial",
          "Ser el primer jugador en entrar a 2 losetas Nivel 3 distintas.",
          "5 PL"
        ],
        [
          "OP-A02",
          "Rumbo al Santuario",
          "Ser el primer jugador en llegar al Santuario con Libro II o superior.",
          "4 PL"
        ],
        [
          "OP-A03",
          "Preparacion Final",
          "Ser el primer jugador en terminar su turno con Libro II o superior, 2 Equipos y 1 FA.",
          "5 PL"
        ]
      ],
      "numero_filas_datos": 12
    },
    {
      "indice_tabla_docx": 45,
      "seccion_precedente": "16.14 Misiones de Entrenador - 16 cartas",
      "columnas": [
        "Codigo",
        "Entrenador / Mision",
        "Condicion",
        "Recompensa"
      ],
      "filas": [
        [
          "ME-A1*",
          "Alderion - Cartografo del Primer Eco",
          "Revela 3 losetas y entra al menos una vez en Nivel 2 o superior.",
          "4 PL + 1 FA"
        ],
        [
          "ME-A2",
          "Alderion - Mapa de Legado",
          "Revela 2 losetas y mejora tu Libro a Nivel II.",
          "4 PL + 1 FA"
        ],
        [
          "ME-L1*",
          "Lyra - Vinculos del Camino",
          "Vincula 2 Karmany no iniciales.",
          "4 PL + 1 FA"
        ],
        [
          "ME-L2",
          "Lyra - Guardian de Dos Ecos",
          "Vincula al menos 1 Karmany Nivel 2 y mejora tu Libro a Nivel II.",
          "4 PL + 1 FA"
        ],
        [
          "ME-D1*",
          "Dorian - Rival de Vael",
          "Gana 1 PvP y derrota 1 Bestia en rondas distintas.",
          "4 PL + 1 FA"
        ],
        [
          "ME-D2",
          "Dorian - Duelo Preparado",
          "Gana 1 PvP y termina un turno con Libro II o superior.",
          "4 PL + 1 FA"
        ],
        [
          "ME-N1*",
          "Nara - Forja Personal",
          "Termina tu turno con 2 Equipos equipados y Libro II o superior.",
          "4 PL + 1 FA"
        ],
        [
          "ME-N2",
          "Nara - Arsenal Escalonado",
          "Crea al menos 1 Equipo Basico y 1 Equipo Avanzado durante la partida.",
          "4 PL + 1 FA"
        ],
        [
          "ME-M1*",
          "Maelis - Resonancia Decisiva",
          "Gana 2 combates en los que hayas jugado una Resonancia.",
          "4 PL + 1 FA"
        ],
        [
          "ME-M2",
          "Maelis - Eco Transformado",
          "Gana 1 combate usando una Resonancia +0 modificada por un efecto y mejora tu Libro a Nivel II.",
          "4 PL + 1 FA"
        ],
        [
          "ME-K1*",
          "Kael - Cazador del Umbral",
          "Derrota 2 Bestias; al menos una debe ser Media o superior.",
          "4 PL + 1 FA"
        ],
        [
          "ME-K2",
          "Kael - Camino del Cazador",
          "Derrota 1 Bestia Media o superior y entra a una loseta Nivel 3.",
          "4 PL + 1 FA"
        ],
        [
          "ME-S1*",
          "Saira - Cartografia Viva",
          "Visita 5 losetas distintas e incluye al menos una N2 y una N3.",
          "4 PL + 1 FA"
        ],
        [
          "ME-S2",
          "Saira - Ruta al Centro",
          "Explora 2 losetas y entra al Santuario de Aeterna.",
          "4 PL + 1 FA"
        ],
        [
          "ME-O1*",
          "Oryn - Apuesta Victoriosa",
          "Gana 2 combates en los que hayas lanzado el Dado de Riesgo.",
          "4 PL + 1 FA"
        ],
        [
          "ME-O2",
          "Oryn - Riesgo Calculado",
          "Lanza el Dado de Riesgo en 3 combates y mejora tu Libro a Nivel II.",
          "4 PL + 1 FA"
        ]
      ],
      "numero_filas_datos": 16
    },
    {
      "indice_tabla_docx": 46,
      "seccion_precedente": "16.15 Familia Ancestral de Objetivos - mapa 41",
      "columnas": [
        "Codigo",
        "Nombre",
        "Condicion",
        "Recompensa"
      ],
      "filas": [
        [
          "OP-A01",
          "Dominio Territorial",
          "Ser el primer jugador en entrar a 2 losetas Nivel 3 distintas.",
          "5 PL"
        ],
        [
          "OP-A02",
          "Rumbo al Santuario",
          "Ser el primer jugador en llegar al Santuario con Libro II o superior.",
          "4 PL"
        ],
        [
          "OP-A03",
          "Preparacion Final",
          "Ser el primer jugador en terminar su turno con Libro II o superior, 2 Equipos y 1 FA.",
          "5 PL"
        ]
      ],
      "numero_filas_datos": 3
    },
    {
      "indice_tabla_docx": 47,
      "seccion_precedente": "16.16 Regla de Misiones de Entrenador - mapa 41",
      "columnas": [
        "Elemento",
        "Regla en mapa 41",
        "Impacto",
        "Nota"
      ],
      "filas": [
        [
          "Mision de Entrenador",
          "Se usan las mismas 2 Misiones propias; el jugador elige 1.",
          "Refuerza identidad y abre el juego avanzado con 1 FA.",
          "No existen Misiones extendidas exclusivas del mapa 41."
        ],
        [
          "Primera partida",
          "Usa la Mision marcada con *.",
          "Reduce decisiones iniciales y ensena la ruta natural del Entrenador.",
          "Otorga 4 PL + 1 FA al completarse."
        ],
        [
          "Partida normal",
          "Elige en secreto 1 de las 2 Misiones despues de ver Entrenador, Karmany inicial y Objetivos Publicos.",
          "Permite adaptar la ruta sin convertir la mision en premio automatico.",
          "La otra carta se retira boca abajo."
        ]
      ],
      "numero_filas_datos": 3
    },
    {
      "indice_tabla_docx": 48,
      "seccion_precedente": "16.17 Combinaciones fuertes y control de balance",
      "columnas": [
        "Combo",
        "Potencial",
        "Por que no rompe el juego",
        "Vigilar en playtest"
      ],
      "filas": [
        [
          "Karmany Salvaje + Anillo del Eco + Destino Cambiante",
          "Alto dano por Dado de Riesgo con control de fallo.",
          "Requiere Karmany correcto, Equipo avanzado y carta especifica.",
          "Si gana combates sin tension, limitar a 1 reroll total por ronda."
        ],
        [
          "Nara + Kit de Artesano + Forja Antigua",
          "Motor de Equipo con acceso ancestral mas real.",
          "Nara ahorra tempo y 1 recurso, pero el Ancestral sigue exigiendo FA y Forja.",
          "Si logra 3 Equipos + Ancestral demasiado pronto, revisar primero su activa o Kit; no subir costos globales."
        ],
        [
          "Kael + Terrakor + Cristal de Crecimiento + Instinto de Caza",
          "Motor anti-Bestias muy estable, ahora moderado por el limite de Terrakor y el ajuste de Kael contra Bestias basicas.",
          "Requiere orientarse a PvE y no domina automaticamente PvP, posicionamiento ni misiones de mano.",
          "Si aun farmea demasiado, limitar +PL adicional de Sello de Impacto a una vez por partida."
        ],
        [
          "Lyra + Reliquia de Vinculo + Pulso de Vinculo",
          "Vinculo muy eficiente por ahorro de acciones y pequenos descuentos.",
          "Lyra puede Llamar + Vincular 1/ronda, pero solo un descuento de costo debe aplicarse por vinculo.",
          "Vigilar N2/N3 demasiado tempranos y acumulacion de descuentos."
        ],
        [
          "Dorian + Furia Controlada + Daga de Resonancia",
          "PvP consistente con +3 en el primer duelo y recuperacion de mano.",
          "Solo habilita 1 duelo especial por ronda y solo contra rival adyacente con igual o mas PL.",
          "Vigilar tasa de victoria; objetivo 60-65% cuando Dorian inicia bien preparado."
        ],
        [
          "Umbrio + cartas defensivas + Mano Rapida / Reserva Oculta",
          "Control defensivo que evita descarte a cambio de recursos.",
          "No genera PL ni cartas por si mismo; convierte recursos en proteccion de mano.",
          "Si la proteccion resulta demasiado eficiente, limitarla estrictamente a una vez por ronda, como indica su habilidad."
        ],
        [
          "Maelis + Resonancias +0 + Guante Runico / Medallon del Eco",
          "Alto techo tactico: una +0 puede convertirse en +4 y otros efectos pueden potenciarla.",
          "Depende de mano, timing y limite normal de 1 Resonancia.",
          "Si domina demasiados combates, reducir sinergias externas antes de bajar su identidad +4."
        ],
        [
          "Kael + Libro III + Catalizador/Velo + Aeterna",
          "Build legendaria de caza con gran Poder final.",
          "Exige N3, Libro III, FA, Equipo ancestral, mano y posicion.",
          "Si derrota Aeterna con demasiada frecuencia, revisar Velo/Catalizador antes que Kael."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 49,
      "seccion_precedente": "16.18 Lectura de balance por Entrenador",
      "columnas": [
        "Entrenador",
        "Complejidad",
        "Consistencia",
        "Techo de poder",
        "Riesgo de balance",
        "Lectura profesional"
      ],
      "filas": [
        [
          "Alderion",
          "Media",
          "Alta",
          "Medio",
          "Bajo",
          "Muy sano para abrir mapa; debe ganar por objetivos, no por PL directo."
        ],
        [
          "Lyra",
          "Media-alta",
          "Alta",
          "Alto",
          "Medio-alto",
          "Especialista de vinculo. Debe alcanzar N2 con frecuencia y tener ruta real a N3/Libro III."
        ],
        [
          "Dorian",
          "Media",
          "Media-alta",
          "Alto",
          "Medio",
          "Mas consistente en PvP; la regla catch-up reduce partidas muertas sin habilitar bullying hacia el ultimo."
        ],
        [
          "Nara",
          "Baja-media",
          "Muy alta",
          "Alto",
          "Medio-alto",
          "Debe poder llegar a 3 Equipos y competir por Ancestral; vigilar combos de descuento, no sus costos base."
        ],
        [
          "Maelis",
          "Media",
          "Alta",
          "Alto",
          "Medio",
          "La +0 a +4 cambia breakpoints; sigue dependiendo de mano y timing."
        ],
        [
          "Kael",
          "Baja-media",
          "Alta",
          "Alto",
          "Medio-alto",
          "Especialista PvE con mejor acceso al clímax. Vigilar economía por Bestias + FA de Mision."
        ],
        [
          "Saira",
          "Media-alta",
          "Media",
          "Alto",
          "Medio-alto",
          "La Bonificacion de entrada refuerza su movilidad. Vigilar que Saira + movimientos gratuitos no genere mas economia que las rutas de otros Entrenadores."
        ],
        [
          "Oryn",
          "Alta",
          "Media",
          "Muy alto",
          "Medio-alto",
          "Mitigar 1-2 a 3 una vez/ronda reduce frustracion sin quitar picos del dado."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 50,
      "seccion_precedente": "16.19 Ajuste de Aeterna",
      "columnas": [
        "Problema detectado",
        "Causa probable",
        "Ajuste v0.74",
        "Resultado esperado"
      ],
      "filas": [
        [
          "Pocos encuentros con Aeterna",
          "La cadena Libro III + FA + posicion era demasiado restrictiva.",
          "Mision da 1 FA, Forja convierte 2 comunes -> 1 FA y Sintonia puede dar el FA del intento.",
          "La ruta a Aeterna es planificable, pero exige especializacion y buen tempo."
        ],
        [
          "Derrotas muy castigadoras",
          "Perder 2 FA generaba rechazo a intentar.",
          "Se pierde solo el FA usado.",
          "El jugador se anima a vivir el clímax."
        ],
        [
          "Llegar al Santuario sin requisitos se sentia inutil",
          "El jugador no podia convertir la llegada en progreso.",
          "Nueva regla Sintonia del Santuario: al llegar por primera vez sin requisitos, el jugador gana 1 FA o roba 3 Resonancias y conserva 1.",
          "El Santuario se siente util antes del intento sin regalar PL ni reducir Defensa."
        ],
        [
          "Riesgo de trivializar el jefe",
          "Bajar Defensa haria que Aeterna pierda identidad.",
          "Defensa base 26 se mantiene y Aeterna usa Dado de Instinto.",
          "Defensa efectiva 24-28: puede abrir una ventana o exigir preparacion extra."
        ],
        [
          "Aeterna sigue poco visible en modo normal",
          "El cuello de botella es llegar con Libro III, FA, mano y posicion, no el Poder final.",
          "Recompensa baja de 10 a 8 PL al aumentar su accesibilidad.",
          "Sigue siendo el mayor hito individual sin equivaler por si solo a victoria automatica."
        ],
        [
          "Mover se sentia accion muerta al agotarse la exploracion",
          "En mapa 41, desplazarse consumia tempo sin aportar progreso y favorecia quedarse en una zona rentable.",
          "Bonificacion de entrada en cada loseta. Maximo 2 por turno; primera entrada a cada loseta y sin bonificacion al volver al origen del turno. Valor menor que Uso posterior y sin PL/FA.",
          "Mover conserva valor durante toda la partida sin convertir el recorrido entre dos losetas en la mejor fuente de recursos."
        ]
      ],
      "numero_filas_datos": 6
    },
    {
      "indice_tabla_docx": 51,
      "seccion_precedente": "16.20 Microbalance aplicado",
      "columnas": [
        "Elemento",
        "Problema detectado",
        "Cambio v0.74",
        "Resultado esperado"
      ],
      "filas": [
        [
          "Kael",
          "Su especialidad no daba ventaja directa contra el Legendario.",
          "+1 contra Basicas; +2 contra Medias, Complejas, Jefes y Legendarias.",
          "Mejor ruta PvE y Aeterna sin asegurar victoria."
        ],
        [
          "Terrakor",
          "Muy estable al encadenar varios combates contra Bestias.",
          "+2 Poder contra Bestias solo una vez por ronda.",
          "Inicial fuerte pero menos dominante."
        ],
        [
          "Umbrio",
          "Su habilidad anterior acumulaba demasiadas condiciones para un Karmany inicial defensivo.",
          "Una vez por ronda, puede gastar 1 recurso basico para evitar un descarte forzado por Bestia o rival.",
          "Defensa clara y predecible sin generar robo adicional ni seguimiento de recompensas rivales."
        ],
        [
          "Maelis",
          "La antigua identidad basada en cartas preparadas generaba reglas y estados permanentes poco claros.",
          "Activa: una Resonancia +0 obtiene +4 Poder una vez por ronda.",
          "Su especialidad cambia resultados reales sin estados persistentes."
        ],
        [
          "Lyra",
          "Llamar y Vincular seguian consumiendo demasiado tempo incluso para la especialista.",
          "1/ronda, Llamar puede incluir el intento de Vinculo.",
          "Ahorra una accion sin reducir FA ni ignorar costos."
        ],
        [
          "Dorian",
          "Dependia demasiado de encontrar zona PvP y podia perder su identidad.",
          "1/ronda puede retar adyacente con igual/mas PL; primer PvP de ronda +3 Poder.",
          "Mas duelos relevantes y menor riesgo de bullying."
        ],
        [
          "Nara",
          "La Forjadora seguia demasiado atada a Talleres para completar su fantasia.",
          "Basico en cualquier loseta; Avanzado desde N2+; Ancestral requiere Forja.",
          "3 Equipos son alcanzables y el Ancestral sigue siendo proeza."
        ],
        [
          "Oryn",
          "Su especialidad podia castigarlo mas que ayudarlo.",
          "Al usar su activa, un resultado 1-2 puede tratarse como 3 una vez/ronda.",
          "Reduce frustracion y conserva varianza alta."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 52,
      "seccion_precedente": "16.21 Registro de revision v0.74",
      "columnas": [
        "Elemento revisado",
        "Estado en v0.74",
        "Motivo"
      ],
      "filas": [
        [
          "Balance central v0.61",
          "Poder/Defensa base conservados; progresion y especialidades actualizadas en v0.74.",
          "No se inflan Defensas impresas. Instinto agrega variacion simetrica de promedio 0 y los hitos convierten progreso en PL."
        ],
        [
          "Preparacion de partida",
          "Actualizada",
          "Se agrega Dado de Instinto; Misiones siguen 2 por Entrenador y ahora entregan 4 PL + 1 FA."
        ],
        [
          "Lista de acciones por turno",
          "Agregada como referencia visible",
          "Era informacion esencial para mesa y ahora queda en tabla operativa."
        ],
        [
          "Secuencia de ronda",
          "Agregada como referencia visible",
          "Aclara inicio de ronda, acciones, fin de turno, fin de ronda y chequeo de Carrera de Legado."
        ],
        [
          "Modo Carrera de Legado",
          "Agregado",
          "Variante sin limite de rondas con metas de PL por mapa."
        ],
        [
          "Aeterna en modo sin rondas",
          "Actualizada",
          "Mismos requisitos temporales; Defensa base 26 + Instinto y recompensa 8 PL."
        ],
        [
          "Desempates",
          "Conservados y aplicables",
          "Funcionan tanto en modo por rondas como en Carrera de Legado."
        ],
        [
          "Eventos de reglas",
          "Conservados",
          "No se agrega mazo obligatorio de Eventos; se mantienen momentos de reglas."
        ],
        [
          "Hitos de Progresion",
          "Agregados",
          "Primer N2, N3, Equipo Avanzado, Equipo Ancestral y Libro III puntuan una vez por jugador."
        ],
        [
          "Especialidades de Entrenador",
          "Reforzadas",
          "Cada Entrenador debe poder construir una partida grande desde su identidad sin bloquear rutas hibridas."
        ],
        [
          "Bonificacion de entrada",
          "Agregada en v0.74",
          "Devuelve valor a Mover cuando disminuye Explorar. El limite de 2 por turno, una vez por loseta y los efectos de medio valor reducen bucles sin penalizar el viaje."
        ]
      ],
      "numero_filas_datos": 11
    },
    {
      "indice_tabla_docx": 53,
      "seccion_precedente": "Ajuste previo integrado: Resonancias y Equipo Significativo",
      "columnas": [
        "Punto de control",
        "Regla aplicada",
        "Objetivo de diseno"
      ],
      "filas": [
        [
          "Resonancias +0",
          "Deben aportar utilidad real: robar, filtrar, prevenir, mover, reducir costo o facilitar vinculo.",
          "Evitar cartas muertas sin crear estados permanentes."
        ],
        [
          "Ataques fuertes",
          "Se mantienen atractivos, pero se controlan los permisos de Dado de Riesgo.",
          "No inflar dano."
        ],
        [
          "Defensas",
          "Cuando previenen perdida, suelen dar robo, filtrado o recuperacion menor.",
          "Convertir defensa en tempo."
        ],
        [
          "Equipo basico",
          "No debe superar +2 Poder directo en combate.",
          "El Equipo ayuda; el Karmany sigue siendo el centro."
        ],
        [
          "Equipo defensivo",
          "Debe tener uso secundario si su condicion es muy situacional.",
          "Que el jugador sienta valor aunque no gane combate."
        ],
        [
          "Dado de Riesgo",
          "Solo se puede modificar, repetir o convertir una vez por combate. Si una carta habilita dado a no Salvaje, no se puede repetir salvo texto explicito.",
          "Evitar combos explosivos."
        ],
        [
          "Erratas corregidas",
          "R-23 ahora no contradice Explorar/Mover. EQ-34 ya no menciona 2 FA gastados. EQ-12 y EQ-29 quedan diferenciados.",
          "Cerrar dudas de mesa."
        ],
        [
          "Dado de Instinto",
          "-2/-1/0/0/+1/+2 Defensa. No puede modificarse por efectos de Riesgo.",
          "Agregar incertidumbre enemiga sin cambiar Defensa promedio."
        ],
        [
          "Hitos de Progresion",
          "Solo primera vez por jugador; puntuan inmediatamente.",
          "Premiar avance vertical sin volver a puntuar cada Karmany/Equipo."
        ],
        [
          "Bonificacion de entrada",
          "Mover o movimiento voluntario; maximo 2 por turno, primera entrada a cada loseta y sin premio al volver al origen. Sin PL, FA, crafteo, vinculo ni mejora de Libro.",
          "Hacer productivo el viaje sin reemplazar Interactuar ni crear farmeo por bucle."
        ]
      ],
      "numero_filas_datos": 10
    },
    {
      "indice_tabla_docx": 54,
      "seccion_precedente": "16. Cartilla de instrucciones basicas para jugadores v0.74",
      "columnas": [
        "Tema",
        "Regla rapida v0.74"
      ],
      "filas": [
        [
          "Regla de oro",
          "Explorar activa Al explorar. Mover puede activar Bonificacion de entrada. Interactuar usa Uso posterior. Maximo 2 Bonificaciones de entrada por turno."
        ],
        [
          "Acciones principales",
          "Usa seis acciones visibles: Explorar, Mover, Interactuar con loseta, Combatir, Llamar/Vincular Karmany y Mejorar Libro."
        ],
        [
          "Interactuar con loseta",
          "Agrupa Interactuar con loseta, renovar mercado y resolver usos posteriores. Si hay varias opciones, elige solo una."
        ],
        [
          "Craftear Equipo",
          "Crear Equipo requiere Interactuar en loseta/habilidad que lo permita, pagar costo y tomar carta del mercado. El Equipo acompana al Karmany, no lo reemplaza."
        ],
        [
          "Resonancias",
          "Usa maximo 1 por combate salvo efecto. Las Resonancias +0 ahora deben dar utilidad: robo, filtrado, defensa, movimiento o vinculo."
        ],
        [
          "Dado de Riesgo",
          "Solo puedes modificar, repetir o convertir el dado una vez por combate. Si una carta permite dado a un no Salvaje, ese dado no se puede repetir salvo texto explicito."
        ],
        [
          "Dado de Instinto",
          "Criaturas enemigas: -2/-1/0/0/+1/+2 a Defensa. Se lanza antes de elegir Resonancia. No se usa en PvP."
        ],
        [
          "Hitos de Progresion",
          "Primer N2 +1 PL; N3 +2; Equipo Avanzado +1; Ancestral +2; Libro III +3. Cada uno solo una vez por jugador."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 55,
      "seccion_precedente": "Seccion adicional v0.74 - Acciones simplificadas para mesa",
      "columnas": [
        "Antes",
        "Ahora v0.74",
        "Motivo"
      ],
      "filas": [
        [
          "Recolectar como accion separada",
          "Interactuar con loseta",
          "El jugador mira su loseta y resuelve su Uso posterior."
        ],
        [
          "Craftear como accion separada",
          "Interactuar con loseta o efecto de carta",
          "Reduce verbos y hace que Taller/Forja/Mercado importen mas."
        ],
        [
          "PvP como accion separada",
          "Combatir",
          "Todo enfrentamiento se aprende como una misma familia de reglas."
        ],
        [
          "Llamar y Vincular separados",
          "Llamar / Vincular Karmany",
          "Llamar muestra 2 Karmany del mismo nivel; Vincular obtiene uno visible."
        ],
        [
          "Sistema de cartas preparadas permanentes",
          "Eliminado; sus efectos pasan a Reaccion, Combate, Exploracion, Movimiento o Vinculo",
          "Quita una zona de tablero, un limite adicional, estados persistentes y preguntas de mantenimiento."
        ],
        [
          "Sintonizar Aeterna en lista principal",
          "Accion especial del Santuario",
          "Evita ensenar reglas tardias durante los primeros turnos."
        ],
        [
          "Combate con Defensa fija",
          "Defensa base + Dado de Instinto",
          "Agrega incertidumbre visible antes de comprometer Resonancia."
        ],
        [
          "Progreso avanzado sin PL base",
          "Hitos de Progresion",
          "Convierte N2/N3/Equipo avanzado/ancestral/Libro III en rutas reales de victoria."
        ],
        [
          "Mover sin efecto de loseta",
          "Mover + Bonificacion de entrada",
          "El viaje deja de ser una accion vacia cuando el mapa ya esta revelado; Interactuar sigue siendo la opcion mas fuerte para explotar una loseta."
        ]
      ],
      "numero_filas_datos": 9
    },
    {
      "indice_tabla_docx": 56,
      "seccion_precedente": "Esta cartilla resume lo necesario para jugar sin consultar todo el libro de reglas. Úsala como ayuda rápida junto al tablero de jugador.",
      "columnas": [
        "Objetivo del juego\nGana quien tenga mas PL al final. Obtienes PL por Bestias, PvP, Objetivos Publicos, tu Mision, Hitos de Progresion y Aeterna. Tu especialidad debe ser una ruta real de victoria, pero puedes combinarla con otras proezas."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 57,
      "seccion_precedente": "Esta cartilla resume lo necesario para jugar sin consultar todo el libro de reglas. Úsala como ayuda rápida junto al tablero de jugador.",
      "columnas": [
        "Antes de empezar",
        "Qué recibe cada jugador",
        "Qué se coloca en el tablero central"
      ],
      "filas": [
        [
          "1",
          "1 Entrenador, 1 tablero de jugador, 1 carta de ayuda, 1 carta guía de Entrenador, Libro I, meeple/standee.",
          "Mazos de Karmany, Bestias, Equipo y Resonancias; descartes, recursos, losetas ocultas, mercado de Equipo y Objetivos por familias. Coloca tambien el Dado de Instinto junto a Bestias."
        ],
        [
          "2",
          "Revela 3 Karmany iniciales aleatorios, elige 1 y devuelve los otros al fondo del mazo inicial.",
          "Revela 4 cartas de Equipo como mercado. Si es la primera partida, usa Equipo básico al inicio."
        ],
        [
          "3",
          "Roba 5 Resonancias. Inicia con 2 MN, 1 MR, 1 EK y 0 FA.",
          "Mapa 22: revela 1 Objetivo de Exploracion, 1 de Desarrollo y 1 de Confrontacion. Mapa 41: agrega 1 Ancestral. Los Objetivos no se reemplazan."
        ],
        [
          "4",
          "Coloca tu Karmany inicial como activo. Elige 1 de tus 2 Misiones; en primera partida usa *. Libro I permite 1 activo + 1 reserva. Tu Mision vale 4 PL + 1 FA.",
          "Si es una primera partida, coloca junto al tablero la Hoja de sugerencias para principiantes. No otorga PL ni se reclama."
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 58,
      "seccion_precedente": "Esta cartilla resume lo necesario para jugar sin consultar todo el libro de reglas. Úsala como ayuda rápida junto al tablero de jugador.",
      "columnas": [
        "Regla de oro de v0.74\nExplorar activa Al explorar; Mover puede activar Bonificacion de entrada; Interactuar usa Uso posterior. Maximo 2 Bonificaciones de entrada por turno; una loseta solo la otorga en tu primera entrada del turno y no al volver a la loseta donde empezaste. En combate contra criatura enemiga, declara el ataque y lanza Dado de Instinto antes de elegir Resonancia. PvP no usa Instinto."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 59,
      "seccion_precedente": "1. Tu turno en 20 segundos",
      "columnas": [
        "Paso",
        "Qué haces",
        "Recordatorio"
      ],
      "filas": [
        [
          "1",
          "Inicio de turno",
          "Revisa efectos “una vez por turno/ronda”. Mira tus recursos, mano y Karmany."
        ],
        [
          "2",
          "Acción 1",
          "Elige una acción legal. Resuélvela por completo."
        ],
        [
          "3",
          "Acción 2",
          "Puedes repetir acciones, excepto Explorar."
        ],
        [
          "4",
          "Reclama Objetivo o revela tu Mision de Entrenador si corresponde, descarta hasta limite de mano 5 y revisa estados.",
          "Reclama Objetivo/Misión si corresponde, descarta hasta límite de mano 5 y revisa estados."
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 60,
      "seccion_precedente": "1. Tu turno en 20 segundos",
      "columnas": [
        "Acción",
        "Cómo se hace",
        "Punto clave"
      ],
      "filas": [
        [
          "Explorar",
          "Revela una loseta oculta adyacente, puedes rotarla, entras y resuelves “Al explorar”.",
          "Resuelve solo Al explorar. No se repite en el mismo turno."
        ],
        [
          "Mover",
          "Ve a una loseta revelada adyacente.",
          "Puede activar Bonificacion de entrada. Maximo 2 por turno; primera entrada a cada loseta y no al volver al origen del turno. No entra a losetas ocultas."
        ],
        [
          "Interactuar con loseta",
          "Usa el “Uso posterior” de la loseta donde estás.",
          "Aquí se recolecta, se craftea, se renueva mercado o se resuelve el efecto indicado por la loseta."
        ],
        [
          "Combatir",
          "Declara objetivo. Si usa Instinto, lanza el dado y fija Defensa efectiva; luego arma tu Poder y compara.",
          "PvP no usa Instinto. Ronda 1: PvP prohibido."
        ],
        [
          "Llamar / Vincular Karmany",
          "Llamar mira 2 Karmany del mismo nivel de la loseta y deja 1 visible; Vincular obtiene uno visible pagando costo o cumpliendo condicion.",
          "Llamar maximo 1 vez por ronda. Las losetas de Vinculo guiado pueden buscar y vincular en la misma accion Interactuar."
        ],
        [
          "Mejorar Libro",
          "Paga el costo del siguiente nivel.",
          "No puedes saltar de Libro I a III."
        ],
        [
          "Acciones especiales",
          "Solo cuando una carta, loseta o regla lo indique.",
          "Sintonizar Aeterna u otros efectos especiales no son acciones principales para principiantes."
        ]
      ],
      "numero_filas_datos": 7
    },
    {
      "indice_tabla_docx": 61,
      "seccion_precedente": "2. Equipo, recursos y Karmany",
      "columnas": [
        "Recurso",
        "Para qué sirve",
        "Consejo"
      ],
      "filas": [
        [
          "MN — Material Natural",
          "Vínculos básicos, Equipo físico, efectos de naturaleza.",
          "Bueno para crafteo y algunos vínculos."
        ],
        [
          "MR — Mineral Rúnico",
          "Equipo, Libro, defensa y construcciones.",
          "Suele ser importante para Equipo y Libro."
        ],
        [
          "EK — Esencia Kármica",
          "Karmany, Resonancias, Libro y efectos místicos.",
          "Es el recurso más presionado: cuídalo."
        ],
        [
          "FA — Fragmento Ancestral",
          "Libro III, Karmany Nivel 3, Equipo ancestral, Aeterna.",
          "Raro. Mision da 1 FA; Forja puede convertir 2 recursos comunes en 1 FA una vez por jugador. Libro III sigue pidiendo 2 FA."
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 62,
      "seccion_precedente": "2. Equipo, recursos y Karmany",
      "columnas": [
        "Cómo crear Equipo con v0.74\nCrear Equipo se resuelve por Interactuar con loseta o habilidad. Usa el mercado de 4 cartas, paga el costo y aplica descuentos legales. Maximo 3 Equipos; al obtener un cuarto descartas uno. Nara puede crear 1 Basico desde cualquier loseta una vez por ronda y, si esta en N2/N3, puede crear 1 Avanzado. Equipo Ancestral requiere Forja o texto especifico. El primer Avanzado creado da 1 PL y el primer Ancestral 2 PL, una vez por jugador."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 63,
      "seccion_precedente": "2. Equipo, recursos y Karmany",
      "columnas": [
        "Tema",
        "Regla básica"
      ],
      "filas": [
        [
          "Mercado de Equipo",
          "Siempre hay 4 cartas visibles. Cuando una sale, se repone inmediatamente."
        ],
        [
          "No hay “comprar”",
          "Para evitar erratas, usa siempre el término Craftear / Crear Equipo."
        ],
        [
          "Duplicados",
          "No debería haber Equipos repetidos en el set. Un jugador no puede tener duplicados."
        ],
        [
          "Limite de Equipo",
          "Maximo 3 Equipos equipados. Si obtienes un cuarto, descarta uno inmediatamente; no existe una ranura de reserva de Equipo."
        ],
        [
          "Mazo agotado",
          "Baraja el descarte para formar nuevo mazo y registra el caso en testeo."
        ]
      ],
      "numero_filas_datos": 5
    },
    {
      "indice_tabla_docx": 64,
      "seccion_precedente": "2. Equipo, recursos y Karmany",
      "columnas": [
        "Karmany",
        "Cómo aparece",
        "Qué debes recordar"
      ],
      "filas": [
        [
          "Inicial",
          "Revela 3 iniciales aleatorios y elige 1 al preparar partida.",
          "El inicial no entra al mazo común y no se agota por derrota."
        ],
        [
          "Por loseta",
          "Las losetas de Vinculo guiado revelan Karmany del mismo nivel y pueden permitir vincular en la misma accion Interactuar.",
          "La loseta especializada ahorra una accion; no reduce costos por si sola."
        ],
        [
          "Por Llamar",
          "Usas 1 accion para mirar 2 Karmany del mismo nivel y dejar 1 visible.",
          "El Karmany visible puede ser disputado. Si lo vinculas por combate, ese Karmany no vinculado lanza Dado de Instinto."
        ],
        [
          "No vinculado",
          "Queda visible hasta el final del próximo turno del jugador que lo reveló.",
          "Si nadie lo vincula, se descarta."
        ],
        [
          "Reserva",
          "Libro I: 1 reserva. Libro II: 2. Libro III: 2.",
          "En reserva no usa habilidad salvo texto."
        ],
        [
          "Hitos N2/N3",
          "Primer N2 vinculado: +1 PL. Primer N3 vinculado: +2 PL.",
          "Cada hito solo una vez por jugador; no se gana PL por cada Karmany."
        ]
      ],
      "numero_filas_datos": 6
    },
    {
      "indice_tabla_docx": 65,
      "seccion_precedente": "3. Combate, Bestias y PvP",
      "columnas": [
        "Paso",
        "Secuencia de combate"
      ],
      "filas": [
        [
          "1",
          "Declara objetivo y verifica que sea legal."
        ],
        [
          "2",
          "Si es Bestia, Jefe, Aeterna o Karmany no vinculado por vinculo, lanza Instinto y fija Defensa efectiva."
        ],
        [
          "3",
          "Calcula Poder base del Karmany activo."
        ],
        [
          "4",
          "Aplica Equipo y bonos permanentes."
        ],
        [
          "5",
          "Juega hasta 1 Resonancia si quieres, salvo excepcion."
        ],
        [
          "6",
          "Activa Entrenador/habilidades."
        ],
        [
          "7",
          "Lanza Dado de Riesgo si corresponde."
        ],
        [
          "8",
          "Compara Poder total contra Defensa efectiva. Igualar o superar = victoria."
        ],
        [
          "9",
          "Aplica resultado, descarta Resonancias y marca estados."
        ]
      ],
      "numero_filas_datos": 9
    },
    {
      "indice_tabla_docx": 66,
      "seccion_precedente": "3. Combate, Bestias y PvP",
      "columnas": [
        "Resultado D6",
        "Efecto del Dado de Riesgo"
      ],
      "filas": [
        [
          "1",
          "-3 Poder."
        ],
        [
          "2",
          "Descarta 1 carta de tu mano."
        ],
        [
          "3-4",
          "Sin daño ni bono."
        ],
        [
          "5",
          "+7 Poder."
        ],
        [
          "6",
          "+10 Poder o efecto fuerte indicado por carta."
        ]
      ],
      "numero_filas_datos": 5
    },
    {
      "indice_tabla_docx": 67,
      "seccion_precedente": "3. Combate, Bestias y PvP",
      "columnas": [
        "Loseta amenazada por Bestia\nUna loseta con Bestia revelada está amenazada. No puedes pasar, Interactuar con loseta allí hasta derrotar la Bestia. Si entras o pasas por esa loseta, debes combatirla. Solo puede haber 1 Bestia por loseta."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 68,
      "seccion_precedente": "3. Combate, Bestias y PvP",
      "columnas": [
        "Si pierdes contra Bestia...",
        "Resultado"
      ],
      "filas": [
        [
          "Usaste Karmany inicial",
          "Retrocedes a tu loseta previa. El inicial no se agota."
        ],
        [
          "Usaste Karmany no inicial",
          "Retrocedes. Ese Karmany queda Agotado hasta el inicio de tu siguiente turno."
        ],
        [
          "Bestia no derrotada",
          "Permanece en la loseta y sigue bloqueándola."
        ],
        [
          "Quedaste rodeado por Bestias",
          "Modo Supervivencia una vez por ronda: recolecta el doble de tu loseta actual, o gana 1 acción extra que no puede usarse para Explorar ni entrar a loseta bloqueada."
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 69,
      "seccion_precedente": "3. Combate, Bestias y PvP",
      "columnas": [
        "PvP y Resonancia Cruzada\nPvP esta prohibido en ronda 1 y nunca usa Dado de Instinto. Normalmente requiere loseta/carta/efecto. Dorian, una vez por ronda desde ronda 2, puede retar a un rival en su loseta o adyacente con igual o mas PL; en su primer PvP de la ronda gana +3 Poder. Al terminar cualquier PvP ambos roban 1 Resonancia y se aplica Tregua."
      ],
      "filas": [],
      "numero_filas_datos": 0
    },
    {
      "indice_tabla_docx": 70,
      "seccion_precedente": "4. Puntuación, Objetivos, Misiones y Guía Aprendiz",
      "columnas": [
        "Fuente de PL",
        "Cómo funciona"
      ],
      "filas": [
        [
          "Bestias",
          "Otorgan PL según su dificultad. Las derrotadas van al descarte correspondiente."
        ],
        [
          "PvP",
          "Recompensa base: 2 PL, salvo texto. No roba FA, Equipo ni Karmany salvo carta."
        ],
        [
          "Objetivos Públicos",
          "Son carrera única: no se reemplazan y solo el primer jugador que cumple cada uno puede reclamarlo al final de su turno."
        ],
        [
          "Mision de Entrenador",
          "Elige 1 de 2. Al cumplirla durante tu turno: 4 PL + 1 FA."
        ],
        [
          "Guia Aprendiz",
          "No otorga PL. Es solo una hoja de sugerencias para orientar la primera partida."
        ],
        [
          "Aeterna",
          "Da 8 PL y recompensa; no da victoria automatica. Usa Dado de Instinto."
        ],
        [
          "Hitos de Progresion",
          "Primer N2 +1 PL; N3 +2; Equipo Avanzado +1; Ancestral +2; Libro III +3. Una vez cada hito por jugador."
        ]
      ],
      "numero_filas_datos": 7
    },
    {
      "indice_tabla_docx": 71,
      "seccion_precedente": "4. Puntuación, Objetivos, Misiones y Guía Aprendiz",
      "columnas": [
        "Hito sugerido para principiantes",
        "Uso en v0.74"
      ],
      "filas": [
        [
          "Primer Equipo creado",
          "Sugerencia de aprendizaje. Sin PL; no se reclama."
        ],
        [
          "Primer Karmany no inicial vinculado",
          "Sugerencia de aprendizaje. Sin PL; no se reclama."
        ],
        [
          "Primera Bestia derrotada",
          "Sugerencia de aprendizaje. Sin PL; no se reclama."
        ],
        [
          "Primer Libro II",
          "Sugerencia de aprendizaje. Sin PL; no se reclama."
        ],
        [
          "Primera Resonancia jugada",
          "Sugerencia de aprendizaje. Sin PL; no se reclama."
        ],
        [
          "Primer FA obtenido",
          "Sugerencia de aprendizaje. Sin PL; no se reclama."
        ],
        [
          "Primera entrada a Nivel 3",
          "Sugerencia de aprendizaje. Sin PL; no se reclama."
        ],
        [
          "Primer PvP ganado",
          "Sugerencia de aprendizaje. Sin PL; no se reclama."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 72,
      "seccion_precedente": "4. Puntuación, Objetivos, Misiones y Guía Aprendiz",
      "columnas": [
        "Si quieres jugar...",
        "Usa esto"
      ],
      "filas": [
        [
          "Primera partida / Aprendiz",
          "2-3 jugadores: mapa 22. 4 jugadores: mapa 41 a 9 rondas. Usa Hoja de sugerencias, Objetivos por familia y la Mision * recomendada del Entrenador."
        ],
        [
          "Estandar",
          "Mapa 22 para 2-3 o mapa 41 para 4. Objetivos Publicos por familias y 1 Mision de Entrenador elegida entre 2."
        ],
        [
          "Avanzado",
          "Mapa 41, 4 Objetivos Publicos por familias, Mision de Entrenador, Aeterna y Carrera de Legado opcional."
        ],
        [
          "Carrera de Legado",
          "Sin limite de rondas. Mapa 22: 22 PL. Mapa 41: 25 PL. La partida termina al final de la ronda."
        ]
      ],
      "numero_filas_datos": 4
    },
    {
      "indice_tabla_docx": 73,
      "seccion_precedente": "5. Dudas frecuentes que evitan erratas",
      "columnas": [
        "Pregunta rápida",
        "Respuesta corta"
      ],
      "filas": [
        [
          "¿Explorar activa Uso posterior?",
          "No. Explorar solo activa “Al explorar”. Uso posterior requiere Interactuar con loseta."
        ],
        [
          "¿Mover activa Al explorar?",
          "No. Mover no activa Al explorar; puede activar la Bonificacion de entrada de la loseta destino."
        ],
        [
          "¿Craftear es acción principal?",
          "No. Crear Equipo se hace con Interactuar con loseta si la loseta/carta lo permite."
        ],
        [
          "¿Qué es Interactuar con loseta?",
          "Usar el Uso posterior de tu loseta: Interactuar con loseta, renovar mercado, mirar cartas u otro efecto indicado."
        ],
        [
          "¿Puedo tocar una loseta por la punta?",
          "No. Adyacencia requiere compartir un lado completo."
        ],
        [
          "¿Mover activa algun efecto automatico?",
          "Si, puede activar Bonificacion de entrada. No activa Al explorar ni Uso posterior."
        ],
        [
          "¿Puedo usar Uso posterior mas de una vez?",
          "Si tienes acciones suficientes, puedes Interactuar de nuevo salvo que la loseta indique un limite especifico."
        ],
        [
          "¿Puedo combatir dos veces?",
          "Sí, pero no contra la misma Bestia/Karmany/jugador en la misma ronda salvo carta/loseta."
        ],
        [
          "¿Puedo usar Resonancias fuera de combate?",
          "Solo si la carta lo indica."
        ],
        [
          "¿Puedo atacar a alguien sin Karmany disponible?",
          "No. Un jugador sin Karmany disponible no puede ser objetivo de PvP."
        ],
        [
          "¿Qué pasa si se acaba un mazo?",
          "Baraja el descarte y forma nuevo mazo."
        ],
        [
          "¿Que es el Dado de Instinto?",
          "Un D6 enemigo: ajusta Defensa en -2/-1/0/0/+1/+2 antes de que elijas Resonancia. No se usa en PvP."
        ],
        [
          "¿Mi Mision da FA?",
          "Si. Al completarla ganas 4 PL + 1 FA. Taladro de Cristal no duplica ese FA."
        ],
        [
          "¿Puntuo cada Karmany o Equipo?",
          "No. Solo puntuas los Hitos de Progresion la primera vez que alcanzas N2/N3 o creas Avanzado/Ancestral."
        ],
        [
          "¿Cuantas Bonificaciones de entrada puedo usar?",
          "Maximo 2 por turno. Una loseta solo la otorga en tu primera entrada del turno; volver a la loseta donde empezaste no la activa. Explorar y movimientos forzados no cuentan."
        ]
      ],
      "numero_filas_datos": 15
    },
    {
      "indice_tabla_docx": 74,
      "seccion_precedente": "5. Dudas frecuentes que evitan erratas",
      "columnas": [
        "Entrenador",
        "Primer plan recomendado"
      ],
      "filas": [
        [
          "Alderion",
          "Explora y mira losetas. Busca Objetivos de exploración y recursos flexibles."
        ],
        [
          "Lyra",
          "Usa Llamar y vincula en la misma accion 1/ronda. Busca N2 temprano y convierte tu tempo en Libro III/N3."
        ],
        [
          "Dorian",
          "Desde ronda 2 busca rivales con igual o mas PL. Tu primer PvP de la ronda tiene +3 Poder; usa Tregua para cambiar de objetivo."
        ],
        [
          "Nara",
          "Crea Basicos visibles sin Taller; desde N2+ crea Avanzados visibles. Reserva FA y acceso a Forja para tu Ancestral."
        ],
        [
          "Maelis",
          "Guarda Resonancias +0: una por ronda puede valer +4 Poder despues de ver Instinto."
        ],
        [
          "Kael",
          "Caza Bestias para financiar tu motor. Tu +2 llega hasta Legendarias: prepara una ruta real a Aeterna."
        ],
        [
          "Saira",
          "Muévete, visita losetas nuevas y niveles distintos para ganar tempo."
        ],
        [
          "Oryn",
          "Usa Riesgo cuando el beneficio compense. Tu activa puede convertir un 1-2 en 3 una vez por ronda."
        ]
      ],
      "numero_filas_datos": 8
    },
    {
      "indice_tabla_docx": 75,
      "seccion_precedente": "5. Dudas frecuentes que evitan erratas",
      "columnas": [
        "Consejo final para jugadores nuevos\nNo intentes hacer todo. Tu Entrenador y su Mision personal te dan una direccion; los Objetivos Publicos son oportunidades compartidas. Elige una ruta: cazar Bestias, crear Equipo, vincular Karmany, competir por Objetivos o preparar Aeterna. Si una jugada te deja sin avance, recolecta recursos o usa Llamar Karmany: casi siempre abre una oportunidad."
      ],
      "filas": [],
      "numero_filas_datos": 0
    }
  ]
}
```
