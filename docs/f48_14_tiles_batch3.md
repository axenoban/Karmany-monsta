# F48.14–F48.16 · Losetas, tanda 3: las 41 en el mapa

Rama `feature/f48-canonical-coverage`. Validado internamente; pendiente de «prueba correcta».

## Decisiones del propietario
- **Las 41 losetas deben estar en el mapa.** Ahora entran todas: N1 18, N2 12 y N3 6, más 4 iniciales y el Santuario. Cada loseta aparece una vez; ya no hay repeticiones.
- **Mazos ordenados de Karmany:** cada nivel es un mazo barajado. «Llamar Karmany» toma las 2 de arriba y las devuelve al fondo; las losetas miran o mueven esas mismas cartas.
- **N3-01 Arena de Ruinas:** el Duelo perdido aplica el retroceso normal de 1 loseta, sin retroceso extra. Se eligió esta lectura para no castigar de más al perdedor; el propietario pidió la opción más jugable.

## Qué se hizo
- **Perfil `clause`:** el «Uso posterior» queda transcrito en `KarmanyTileClauseCatalog` (tabla LATER). La sesión crea las opciones de Interactuar, que gastan la acción de Interactuar con sus validaciones de siempre.
- **3a:**
  - revelar y combatir Bestia Básica (al explorar gratis; como Uso posterior por 1 acción en total);
  - mejorar el Libro pagando su costo;
  - renovar 1 carta del mercado;
  - conservar 2 de 3 Resonancias;
  - FA descartando 2 cartas (1 por ronda);
  - crafteo limitado a 1 por turno.
- **3b:**
  - mirar 1 loseta oculta adyacente, por nivel o cualquiera. Es información privada: una elección «Has visto…» solo para ese jugador y una marca 👁 en su tablero online. La IA no la usa.
  - moverse 1 loseta revelada adyacente sin gastar otra acción. La Entrada de destino se aplica con sus reglas.
- **3c:**
  - mirar 2 Karmany del nivel y dejar 1 visible en la loseta;
  - mirar la primera carta del mazo y dejarla arriba o al fondo;
  - vínculo guiado: mira 2 y elige 1, o usa el que ya está visible, e intenta vincularlo de inmediato pagando o combatiendo. 1 vez por turno.
- **3d:**
  - Duelo contra un jugador en tu loseta o adyacente (desde la ronda 2), sin gastar otra acción;
  - Entrada de N2-04: +1 Poder en tu próximo PvP este turno; sin rival legal, roba 1 y descarta 1.

## Correcciones
- Los límites por ronda o turno se comprobaban después del crafteo, así que no se aplicaban.
- **K-04 (IA):** la carta robada de más Poder se fijaba aunque la IA no pudiera jugarla (excluida del runtime o «solo PvP»), y el combate se rechazaba en bucle. Ahora solo fija una robada jugable.
- **Cierre de turno:** un descarte pendiente de un efecto que coincidía con el límite de mano dejaba el turno sin poder cerrarse. Ahora se resuelven ambos.
- **Privacidad:** las losetas miradas van en `peeked_tiles`, un campo privado del asiento. El tablero público sigue idéntico para todos (`m1_seat_view_test`).

## Certificadas FULLY (20 nuevas, 40 de 41)
N1-05, N1-07, N1-08, N1-09, N1-12, N1-13, N1-14, N1-15, N1-17, N2-02, N2-04, N2-06, N2-08, N2-09, N2-10, N2-12, N3-01, N3-04, N3-05, N3-06.

Cobertura global: **99 FULLY · 90 PARTIAL · 16 DATA_ONLY**. Losetas: 40 · 1 · 0.

## N3-02 Forja Antigua (reglamento v0.74, aportado por el propietario)
- **Al explorar:** craftea 1 Equipo Avanzado o Ancestral pagando su costo (1 crafteo por turno), o roba 3 cartas de Equipo y elige 1 para el mercado. Esta segunda opción se resuelve como N1-02: la elegida sustituye a una visible y el resto se mezcla en el mazo.
- **Entrada:** mira 1 Equipo del mazo y déjalo arriba o abajo.
- **Uso posterior:** el perfil F39 `forge` ya existente.
- Regla general de Entradas (v0.74): si piden mirar una loseta oculta adyacente y no queda ninguna, roba 1 Resonancia y descarta 1.
- **Resultado:** las 41 losetas quedan FULLY. Global: **100 FULLY · 89 PARTIAL · 16 DATA_ONLY**.

## Pendiente
- **N2-08 «no reduce FA»:** se tomó como una nota sin efecto adicional.

## Pruebas
- `f48_14_tiles_3a_test`: 3a, 3b, 3c y 3d por el camino real del humano, incluida la privacidad de la loseta mirada.
- e2e de 80 partidas: 2885 cláusulas de loseta, 362 Bestias reveladas y 80 registros restaurados idénticos.
- Pruebas que fijaban contratos anteriores, actualizadas por estas decisiones:
  - `phase_39`: 41 losetas en el mapa;
  - `phase_44_1b`: N1-05, N1-09 y N1-12 se mueven por el catálogo;
  - `phase_45_2`: el fixture elige una opción solo de recursos;
  - `f48_4`: K-04 solo fija una robada jugable.
- Suite: 120 escenas sin fallos nuevos (solo los 5 preexistentes documentados). Online OK.
