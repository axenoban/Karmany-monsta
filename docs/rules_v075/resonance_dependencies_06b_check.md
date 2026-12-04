# Bloque 6B — comprobación de dependencias antes de validación

Fecha 2026-12-04. HEAD de partida 07302ee6185b2f2489dd88fe5ae99690b833b905.
Estado: comprobación documental, no nuevas aprobaciones. Fuentes: resonance_catalog_41_review.md, decisions_06a.md, decisions_05a.md, elemental_catalog_53.md, decisions_02_trainers.md, source_v074_extracted.txt §16.11.
Se reanudó la auditoría por solicitud del propietario. El bloque 6A permanece 11/12 aprobado; VC-02 pendiente. No inferir aprobación de 6B ni cambiar runtime.

## Verificación del catálogo de propuestas

41 IDs únicos (R-01 a R-41). Distribución O=20, R=11, U=10. Única ordinaria de +0 impreso: R-37 Instinto de Caza. R-25 sigue U con cupo ordinario cuando aporta Poder, según propuesta pendiente. No confundir ventana con tipo temático.

## Hallazgo prioritario: escasez de +0 ordinarias
La clasificación propuesta deja solo una carta ordinaria de +0 impreso en un mazo de 41 cartas. Maelis y Eryndra convierten una +0 legal ordinaria en +4, Gemmir recupera +0 legal ordinaria; EQ-02 Guante Rúnico mejora la primera +0 jugada por ronda, EQ-31 Medallón del Eco filtra tras la primera +0 jugada. Revisar por separado las ventanas de las dos últimas cartas y pasiva de Maelis, que no necesariamente coinciden con la conversión ordinaria. No convertir reacciones/utilidades en ordinarias automáticamente ni aplicar +4 fuera de la ventana.
Con una sola copia de R-37 y una mano aleatoria de 5 de 41, probabilidad inicial de tenerla = 5/41 = 12,20%; con 6 cartas = 6/41 = 14,63%. No mide disponibilidad posterior, reciclaje, robos o elección de Entrenador. Gemmir puede acceder desde descarte, no garantiza disponibilidad. La nueva clasificación puede reducir significativamente la utilidad de especializaciones previamente aprobadas.
Recomendación: conservar sus efectos aprobados por ahora, no ampliar elegibilidad por inferencia. Abrir revisión focal de diversidad de ordinarias +0 y sinergias Maelis/Eryndra/Gemmir/EQ-02/EQ-31 antes de cerrar balance de Equipo/Entrenadores. Si el propietario prefiere ampliar pool, presentar cambios concretos y comparar con alternativa de ampliar elegibilidad a cartas +2 impresas; ninguna opción aprobada aquí.

## Control del límite VC-02-R
El límite propuesto de dos cartas y +10 Poder de Resonancia no es un límite de Poder total. Separar aporte de Resonancia (impreso, efectos propios, conversiones y mejoras explícitas de carta) de Poder directo de Karmany, Equipo, Entrenador, Libro, afinidad y Riesgo. EQ-18 dos ordinarias simultáneas o una ordinaria más reacción; no tercera carta bajo propuesta. No aplicar por esta escritura.
Casos a validar:
- R-12 + R-11 puede aportar +16 antes de mejoras, contra Jefe en ronda válida; Aeterna excluida por R-11. R-12 + R-41 favorable +14 con Velo; ambas quedarían +10 bajo techo, se conservan demás efectos.
- R-31 usa reacción de preparación; no puede combinarse con R-35, R-39 o R-40 en el mismo combate bajo cupo propuesto. R-40 alternativa Riesgo no aporta +4, recalcula R-08 (pierde +2 por usar dado) y Aeterna (+2 D al lanzar dado); no repetir cierre.
- R-40 +4 con aporte previo 8 solo puede sumar 2; no garantiza victoria. El usuario debe poder conocer margen disponible antes de elegir, sin revelar cartas del rival.
- No atribuir a la carta el Poder del dado que autoriza. No cancelar el coste o efecto de una carta por exceder el techo. R-25 se registra como carta comprometida para ese encuentro si aporta Poder. R-21 evita el encuentro y no genera combate inexistente.
- R-35 aprobado +2 total en decisions_06a.md, no +4 de borrador de IDs distintos. Conservar la resolución registrada hasta corrección explícita.
- R-19 y R-17 conservan solapamiento de protección; revisar utilidad real antes de rediseñar. No modificar sus efectos en esta fase.
- No declarar un equilibrio por limitar aporte: dado 6 suma +10 aparte y las bonificaciones directas de Equipo/Entrenador se mantienen. Probar su combinación.

## Próxima validación
Presentar VC-02-R (clasificación, cupo y techo, excepción Velo) y nueve decisiones específicas R-03/07/10/11/25/26/28/30/33. El resto de efectos de tabla se conserva salvo aprobación expresa. Tras resolver, cerrar catálogo de Resonancias y revisar los Equipos por bloques cohesivos; incluir el hallazgo de +0 como revisión focal. No cambiar reglas ya aprobadas, código ni ramas estables. No se ejecutaron partidas o Godot.
