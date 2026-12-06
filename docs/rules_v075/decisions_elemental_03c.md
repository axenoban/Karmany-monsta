# Decisiones aprobadas — Bloque elemental 3C: vinculables N3

Fecha: 2026-12-04. HEAD anterior: d6c134d2e614a98237d9741ffb7a9c7b48ec178c. Fuente: [propuestas N3](elemental_n3_review.md).
Estado: aprobado para prototipo documental; balance e implementación pendientes. Sustituye los textos incompatibles de v0.74. No cambia runtime.

## Confirmación del propietario

K-19 Velkar/Vendaval, K-20 Dravok/Ascua, K-21 Celestia/Eco, K-22 Runakar/Mineral y K-23 Eryndra/Eco: "Apruebo la propuesta completa." Cinco decisiones completas, ninguna omitida. Se conservan estadísticas, tipo, nivel y adquisición.

## Datos funcionales aprobados

| ID | Karmany / elemento aprobado | Tipo / Poder / Defensa | Obtención vigente | Habilidad de combate aprobada | Pasiva de utilidad |
|---|---|---|---|---|---|
| K-19 | Velkar / Vendaval | Táctico / 11 / 16 | Solo combate | Acecho preciso: en PvP, el rival compromete y revela su Resonancia ordinaria (o declara que pasa) antes de que Velkar elija la suya. Conservar excepción SYS-07. El rival no sustituye su compromiso salvo efecto explícito. No se revela su mano completa. | Ninguna |
| K-20 | Dravok / Ascua | Salvaje / 12 / 18 | Solo combate | Furia de obsidiana: puede lanzar voluntariamente Riesgo en cualquier combate legal que lo admita. Si gana con resultado definitivo 6, obtiene 2 recursos básicos adicionales a elección (conservar habilidad original). No modificar el dado ni repetir fuera del límite SYS-10. | Ninguna |
| K-21 | Celestia / Eco | Defensivo / 11 / 16 | 1 FA + 2 EK o combate | Amparo del santuario: una vez por ronda, al perder un combate, evita todas las pérdidas de recursos comunes de esa derrota y hasta un descarte obligatorio de Resonancia provocado explícitamente por la derrota. No conserva la carta ordinaria jugada, no cancela el pago de FA, costes voluntarios, ni descartes de Riesgo o de la propia Resonancia; no evita retroceso ni agotamiento. | Ninguna |
| K-22 | Runakar / Mineral | Estable / 13 / 20 | 1 FA + 3 MR o combate | Fuerza titánica: +2 Poder contra Bestias complejas, Jefes o Legendarias. Conservar habilidad actual sin extenderla a PvP, dado su Poder base 13. | Ninguna |
| K-23 | Eryndra / Eco | Táctico / 11 / 16 | 1 FA + 2 EK o combate | Resonancia ascendente: una vez por combate, una Resonancia ordinaria de +0 impreso jugada legalmente en ese combate puede convertirse en +4 Poder. Conserva sus otros efectos. No transforma una reacción o carta de utilidad fuera de ventana en carta ordinaria. No acumular otra conversión +0→+4 (Maelis); sí modificadores aditivos independientes como EQ-02 Guante Rúnico. | Ninguna |

## Interacciones

- Velkar: P11, P12 si favorable; su ventaja informativa no es un bono plano. Efecto para ambos roles PvP. Si ambos usan una habilidad de prioridad incompatible, queda pendiente la regla de desempate de esa prioridad. No añadir efecto PvE por defecto. Vendaval propuesto por velocidad/acecho, no arte confirmado. Revisar R-35/R-40 y autoridad del defensor humano.
- Dravok: Ascua propuesta por asociación volcánica de obsidiana, no dato de lore. Riesgo medio +14/6 Poder antes de otros efectos; con P12 y cara 6 llega a P22, P23 favorable. Recompensa adicional conserva texto, puede coexistir con premio normal del dado y Oryn según sus límites. Si cara 6 y victoria, puede obtener premio del dado de 2 comunes +2 de Dravok =4 comunes, o 1 PL +2 comunes. No dar otro PL propio. Medir sinergias y frecuencia de activación.
- Celestia: amplía protección de comunes a una penalización explícita de carta de la derrota, una vez/ronda. Distinguir de Umbrio (protege o conserva carta ordinaria mediante coste), Rocerno (protege hasta 2 comunes y evita agotamiento) y Torkal (evita pérdida común y retroceso pagando carta). No convierte derrota en victoria ni impide bloqueo.
- Runakar: P15 contra avanzada elegible, P16 con afinidad favorable, P18 con Kael elegible, P20 si además Libro III. Contra Aeterna D26+Instinto, antes de Equipo/Resonancia/Riesgo quedan diferencias de 4–8 en ese escenario; la cifra depende de afinidad K-24 pendiente. Sin ventaja +1, P19 y faltan 5–9. No es victoria automática. No aumentar su P13 ni darle bono PvP gratuito.
- Eryndra: con +0 convertido llega a P15 (P16 favorable); Guante puede añadir +2. Mantener SYS/E-05 sobre conversión única, evitar dobles +4 y conservar límite normal de cartas. Maelis puede preservar su activa si Eryndra realizó la conversión; su pasiva se determina por texto impreso según regla aprobada, sin crear un robo adicional. No inventar elegibilidad de +0 no jugables en combate.

- Distribución confirmada de 27 Karmany vinculables: Ascua 4, Raíz 4, Mineral 5, Vendaval 4, Marea 4, Eco 6. No asignar por fuerza simetría a Bestias.
- Precisión de Aeterna: Libro III es requisito, no una opción. Una relación elemental desfavorable aumenta Defensa enemiga en +1, no reduce el Poder impreso. K-24 permanece pendiente de asignación elemental y habilidad, encuentro exclusivo.
- El catálogo de 27 vinculables está aprobado para prototipo. Sigue pendiente conducta durante vínculo hostil, orden de reacciones/compromisos, Oryn/Vulkai y otros casos límite ya registrados. No resolverlos por inferencia.
- Próximo bloque B-01 a B-06, seis Bestias básicas. No se ejecutaron simulaciones ni pruebas Godot; no integrar a dev.
