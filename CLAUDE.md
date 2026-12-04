# Karmany Monsta · Forja de Resonancia

Guía de continuidad para Axe, Codex y Claude Code. Corte del **28 de noviembre de 2026**. El repositorio de trabajo es **axenoban/Karmany-monsta**, en Godot/GDScript. El README de `axenoban/karmany` describe otro prototipo en C#/.NET 8. Las entregas de Android, blockchain y el libro para colorear tienen otras líneas de desarrollo.

## Qué leer según la pregunta

| Pregunta | Fuente |
|---|---|
| ¿Qué puede hacer el jugador y cómo se resuelve? | [Libro físico v0.74, 47 páginas](docs/forja/reglamento-v074.md) y [excepciones aprobadas](docs/phase_43_canonical_decisions.md) |
| ¿Qué dice exactamente una ficha? | [Catálogo por código, con tabla y fila de procedencia](docs/forja/catalogo-v074.md), [76 tablas de origen](docs/forja/tablas-v074.md) y [auditoría F43](docs/phase_43_canonical_content_audit.md) |
| ¿Qué discrepancias requieren criterio del autor? | [Incidencias de extracción](docs/forja/incidencias-v074.md). Incluyen EQ-26, EQ-34, Poder temporal de entrada, losetas homónimas y la distinción entre K-24 y L-01. |
| ¿Cómo funciona el mundo de Vael? | [Compendio canónico v3](docs/forja/compendio-universo-v3.md), [maestro de historia v0.2](docs/forja/maestro-historia-v02.md) y [El último viaje v5.1](docs/forja/el-ultimo-viaje-v51.md). El primero fija conceptos del universo; los otros permiten consultar decisiones narrativas y escenas. |
| ¿Cómo diseñar e imprimir componentes? | [Biblia de dirección artística v1](docs/forja/biblia-artistica-v1.md), capítulo 15 del reglamento y originales físicos enlazados abajo. La biblia establece la dirección anime fantástico premium, la composición y la legibilidad. |
| ¿Qué existe en Godot? | [Auditoría de lógica F44](docs/phase_44_logic_coverage_audit.md), [HUD F46](docs/phase_46_alpha_hud_complete.md), [persistencia F47.1, incluida la adenda](docs/phase_47_1_save_persistence_audit.md) y [roadmap F47–F55](docs/roadmap_to_1_0.md) |
| ¿Cómo colaborar e integrar? | [Contrato del proyecto](AGENTS.md). El canon aprobado y sus decisiones preceden al catálogo reconciliado, los tests aprobados, el runtime estable, los informes de fase y el roadmap, en ese orden. |

## El juego físico que se está adaptando

De dos a cuatro entrenadores compiten por Puntos de Legado (PL). En cada turno se resuelven dos acciones. El formato compacto usa 22 losetas, tres objetivos públicos y normalmente siete rondas (ocho en el compacto extendido). MAP41 usa cuatro inicios, 18 N1, 12 N2, seis N3 y el Santuario. Con cuatro participantes se recomiendan ocho rondas si conocen el juego y nueve para una primera partida. En Carrera de Legado se termina la ronda en que alguien alcanza la meta y se comparan los PL.

- **Preparación.** Cada participante recibe entrenador, elige uno de tres Karmany iniciales, empieza con Libro I, cinco Resonancias, 2 MN, 1 MR y 1 EK. Elige en secreto una de sus dos misiones. Hay cuatro Equipos en el mercado. El reglamento detalla mulligan, efectos iniciales y familias de objetivos.
- **Terreno.** Explorar revela, desplaza y resuelve «Al explorar». Mover permite activar la bonificación de entrada en una loseta revelada. Interactuar consume una acción y aplica una opción de «Uso posterior». Límite de dos bonificaciones de entrada por turno, en la primera entrada de cada loseta elegible. La de inicio del turno queda excluida.
- **Excepción decisiva.** Axe aprobó repetir Explorar en el mismo turno pagando cada acción. El DOCX original y su copia (5) conservan frases contradictorias; la copia elimina dos prohibiciones, pero conserva otras referencias anteriores. La decisión F43 resuelve ambas ediciones. Llamar mantiene su propio límite de una vez por ronda y jugador.
- **Combate y progreso.** El PvP se habilita desde la segunda ronda y prescinde del Dado de Instinto. El juego distingue Riesgo e Instinto. Los PL provienen de fuentes expresas, entre ellas hitos, objetivos y misiones. Una misión completada otorga 4 PL y 1 FA. Consultar costes, derrota, ventanas, Aeterna y desempates directamente en el libro.
- **Inventario.** 205 identidades en ocho familias: 8 Entrenadores, 28 Karmany, 24 Bestias, 36 Equipos, 40 Resonancias, 41 Losetas, 12 Objetivos y 16 Misiones. Para fabricar también se necesitan tableros, ayudas, dados y marcadores. Las cantidades de producción y el montaje están en el capítulo 2 y las tablas. Un recurso presente en Godot por sí solo no demuestra que su efecto esté automatizado.

## Dónde quedó el desarrollo digital

| Referencia remota | Estado observado |
|---|---|
| `main` · `93c608a` | Rama de publicación. Para retomar el trabajo, consultar dev. |
| `dev/karmany-core` · `a92e7e6` | Contiene HUD F46, auditoría F47.1 y corrección de solapamiento de paneles. Los resultados de pruebas que constan en la auditoría son históricos. |
| `feature/f47-1-save-persistence-audit` y `feature/f47-a-persistence-core` | Ambas apuntaban al mismo commit que dev. El nombre F47-A no acredita implementación adicional. |
| `feature/phase-47-save-load-continue` · `6582b6b` | Diverge desde `61012b1`. Cinco commits exclusivos aportan adaptador, fachada, rehidratación de Aeterna y pruebas. Hay seis commits exclusivos del lado de dev. Requiere comparación y reproducción antes de reutilizarla. |

La partida usa `KarmanyFullMatchSession` como autoridad. La escena inicial es `res://scenes/app/main.tscn`. Existen preparación humana, flujo de menú a resultado, MAP41, decisiones humanas, IA y HUD. F26 prueba un sistema de guardado previo. En FullMatch el diagnóstico de F47.1 documentó que el mazo de 19 cartas se reducía a 4, dos misiones carecían de ruta, se perdían 36 niveles y una restauración rechazada alteraba MN de 2 a 9. Un test diagnóstico que termina correctamente puede estar reproduciendo esos defectos.

## Trabajo pendiente y evidencia de cierre

1. **Retomar F47-A.** Verificar el viewport real de Axe (tamaño y modo incrustado/separado). La corrección pasó cuatro tamaños, con render real y headless, según la adenda. Comparar la rama divergente contra esos requisitos y contra pruebas que preserven IDs, orden, MAP41 privado, RNG, IA, elecciones y atomicidad. Una restauración fallida debe conservar la sesión activa.
2. **F47-B/C.** Tras validar el núcleo, conectar Continuar al menú y probar escritura, error y recuperación; ejecutar una partida en proceso nuevo hasta el resultado, con privacidad y liberación de recursos. D47-01/02/03 ya autorizan guardar PLAYING estable, incluidas decisiones completas, y rechazar históricos incompletos. Quedan por decidir slots/autoguardado, política de copias y eventual nube.
3. **Camino a 1.0.** F48 cierra cobertura canónica; F49, paridad humana/IA y modos públicos; F50, arte/audio/animación; F51, navegación y accesibilidad; F52, estabilidad y rendimiento; F53, QA y beta; F54, exportación y distribución; F55, candidato final y publicación. Cada fase tiene criterios propios en el roadmap.
4. **Mesa física.** Existe material Print & Play (PnP). Siguiente paso propuesto: cotejar un juego imprimible con las 205 fichas y los auxiliares; aplicar la decisión de Explorar en todas las ayudas y aclarar las incidencias con Axe. Imprimir una hoja de prueba para revisar cuerpos de texto, contraste, cortes, reversos y losetas. Después registrar pruebas MAP22/MAP41 siguiendo el capítulo 17, con jugadores, rondas, duración, dudas y distribución de PL. No se localizó un acta que certifique una tirada final o esos resultados.

## Trabajo virtual al estilo de Evalia

**Sí para colaboración remota.** Ambos asistentes pueden trabajar sobre GitHub con ramas separadas. Al comenzar, hacer fetch, revisar HEAD y asignar una sola persona o IA responsable de cada bloque. Por ejemplo, Claude puede auditar F47 y Codex cotejar PnP y ayudas. Cada entrega identifica commit, archivos, pruebas realmente ejecutadas y pendientes. Integrar en dev después de la validación de Axe. Para probar el juego actual se abre el proyecto en Godot; la auditoría usó 4.7.1.

**Jugar desde una URL requiere una prueba técnica propia.** El proyecto usa Forward Plus y el baseline inspeccionado carece de preset de exportación y workflow de GitHub Actions. Una prueba aislada puede evaluar Compatibility, exportación web, alojamiento estático y rendimiento en escritorio y móvil antes de elegir plataforma. Criterio propuesto: desde una URL temporal abrir el menú, iniciar una partida, ejecutar decisiones, comprobar legibilidad del HUD y documentar restricciones de guardado. GitHub + pruebas headless + builds descargables ya permiten un flujo remoto sin cambiar el motor. El juego simultáneo desde varios equipos requeriría diseñar sincronización, autoridad y protección de información privada. Vercel o Supabase no son requisitos del juego actual. [Exportación web de Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)

## Originales de producción

Los Markdown anteriores se leen directamente en GitHub y contienen el texto recuperado. La extracción de texto de documentos paginados pierde la composición visual. Para reconstruir columnas usar las tablas estructuradas. Para impresión y edición con diseño usar los originales de la cuenta de Axe; el enlace personal puede requerir acceso.

- Reglamento original: [Karmany_Monsta_Forja_de_Resonancia_Libro_de_Reglas_v0_74_Movimiento_y_Bonificacion_de_Entrada.docx](https://chatgpt.com/library?file_id=libfile_a593ffd434d08191a527a0e37f60c451&account_id=personal).
- Paquete canónico y planilla editable: [Karmany_Monsta_Paquete_Canonico_Componentes_v0_74.zip](https://chatgpt.com/library?file_id=libfile_e3755ee882448191ad832a230bae1cea&account_id=personal) · [Karmany_Monsta_Catalogo_Editable_v0_74.xlsx](https://chatgpt.com/library?file_id=libfile_6fe289ff0ad481919e91673439d50b1a&account_id=personal).
- Print & Play de losetas con entrada simplificada: [Karmany_Monsta_PnP_v0_74_Losetas_Entrada_Simplificada.zip](https://chatgpt.com/library?file_id=libfile_4fe1642c9b208191aafbc6af20d1fd36&account_id=personal) · [Karmany_Monsta_PnP_v0_74_Losetas_Entrada_Simplificada.html](https://chatgpt.com/library?file_id=libfile_6f3fd6d8a41c8191ac11714a4d10d2ac&account_id=personal). El HTML referencia imágenes locales y recursos externos. Comprobar el paquete antes de imprimir.
- Dirección artística original y canon de universo: [Karmany_Monsta_Biblia_Estilo_Artistico_v1.docx](https://chatgpt.com/library?file_id=libfile_9859c2379e9481919190dbf9f9ab73d5&account_id=personal) · [Compendio Canónico del Universo Karmany Monsta.pdf](https://chatgpt.com/library?file_id=libfile_befb940a5f04819190e06f4605f6f7a8&account_id=personal).

## Primer mensaje para Claude Code

> Abre axenoban/Karmany-monsta y lee CLAUDE.md en feature/continuidad-forja, AGENTS.md y la auditoría F47.1. Verifica el remoto, los HEAD y las ramas antes de tocar código. Tu primera tarea es comparar el guardado de feature/phase-47-save-load-continue con dev/karmany-core y con los criterios F47-A. Entrega una tabla por requisito con archivo, prueba existente, resultado reproducido o pendiente y trabajo recuperable. Comprueba qué evidencia falta del viewport de Axe. Deja los cambios de gameplay, balance e integración para el bloque que acordemos.
