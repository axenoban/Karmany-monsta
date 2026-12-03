# F48.20 · Karmany: reserva visible y los 15 Karmany apartados en juego

Rama `feature/f48-canonical-coverage`. Validado internamente; pendiente de «prueba correcta».

## Observaciones del propietario
- **El Karmany vinculado no aparecía.** La vista del asiento solo enviaba el activo. Ahora incluye `reserve_karmanys` y la reserva se muestra en el panel online («Reserva: …», también en el panel de componentes) y en el HUD sin conexión.
- **Elegir activo o reserva al vincular:**
  - el humano elige «Colocar a X como Karmany activo» (el anterior pasa a la reserva) o «Dejar a X en la reserva»;
  - la IA lo activa si tiene más Poder.
  - El reglamento solo regula el cambio de activo mediante cartas concretas; fuera de eso, se decide al vincular.
- **Losetas en las que no se podía interactuar.** Auditoría de las 41:
  - N3-05 (vínculo guiado N3) nunca ofrecía nada, porque el mazo de Karmany N3 estaba vacío. Ahora tiene 5 cartas.
  - En las losetas del catálogo salían duplicadas las opciones antiguas «Enfrentar Bestia de…» y «Craftear…» junto a su «Interactuar» propio. Se retiran.
  - Las opciones de moverse, mirar o Duelo dependen del entorno (loseta revelada al lado, oculta al lado o rival cerca) y aparecen cuando aplican.

## Karmany activados
Mazos por nivel: N1 2→5, N2 2→9, N3 0→5.

- **K-06 Brisu:** después de explorar una loseta N1, mira 1 loseta oculta adyacente (privado).
- **K-07 Rocerno:** -2 en la primera pérdida de recursos de la ronda, ahora también ante Aeterna.
- **K-08 Mistolin:** una vez por ronda, al robar Resonancias, roba 1 más y descarta 1.
- **K-12 Nimbara:** -2 recursos al perder contra Bestia Media o Compleja (ya funcionaba).
- **K-13 Ferrak, K-17 Orial, K-22 Runakar:** ya funcionaban; ahora entran en los mazos.
- **K-14 Selenix:** una vez por ronda, tras ganar un combate, roba 1.
- **K-15 Lignar:** al recolectar con Interactuar, puede convertir 1 recurso obtenido en otro.
- **K-16 Volcrin:** si el Dado de Riesgo sale 1, además descarta 1 Resonancia.
- **K-18 Torkal:** al perder contra una Bestia, puede descartar 1 Resonancia en lugar de perder recursos. El humano elige; la IA lo hace si tiene 3 cartas o más.
- **K-19 Velkar:** en PvP ves la Resonancia declarada por el rival antes de elegir la tuya.
- **K-20 Dravok:** Riesgo 6 y victoria: 2 recursos básicos a elección.
- **K-21 Celestia:** su primera derrota de la ronda no le cuesta recursos, también ante Aeterna. Perder un combate de vínculo consume esa primera derrota.
- **K-23 Eryndra:** una Resonancia +0 en combate vale +4 (una vez por combate).

## Corrección encontrada
`commit_combat_loss` rechazaba identificadores de partida negativos, que Godot puede generar. Por eso K-21 podía no registrar su primera derrota en PvP.

## Cobertura
Karmany 28 FULLY. Global: **122 FULLY · 72 PARTIAL · 11 DATA_ONLY**.

## Pruebas
- `f48_20_karmany_test`: elección activo/reserva para humano e IA, tamaño de los mazos y K-08, K-14, K-18, K-20, K-21 y K-23.
- e2e de 80 partidas: 80 registros restaurados idénticos.
- Pruebas actualizadas por esta decisión: `phase_44_2`, `phase_44_2c` (K-21 FULLY) y `phase_44_8`.
