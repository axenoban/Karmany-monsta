# F48.1 · Inventario de componentes

Generado por `tools/f48/component_inventory.gd` (no editar a mano). Estado y motivo salen de los contratos runtime vigentes; «Jugable» indica si el componente entra hoy en los pools reales de una partida normal (catálogo runtime F37; Losetas y Entrenadores por su contrato); «Tests» cuenta archivos de `tests/` que citan su ID o nombre.

| Familia | FULLY | PARTIAL | DATA_ONLY | Jugables no FULLY |
|---|---:|---:|---:|---:|
| Losetas | 20 | 1 | 20 | 1 |
| Karmany | 15 | 13 | 0 | 1 |
| Bestias | 6 | 18 | 0 | 0 |
| Equipos | 9 | 27 | 0 | 0 |
| Resonancias | 12 | 28 | 0 | 1 |
| Objetivos | 8 | 0 | 4 | 0 |
| Misiones | 9 | 0 | 7 | 0 |
| Entrenadores | 0 | 3 | 5 | 8 |
| **Total** | **79** | **90** | **36** | **11** |

## Losetas

| ID | Nombre | Ruta | Estado | Jugable | Hook | Hueco declarado | Tests | Texto canónico |
|---|---|---|---|---|---|---|---:|---|
| N1-05 | Sendero Verde | canonical_pending | DATA_ONLY | no |  |  | 3 | Elige: revela 1 Bestia Basica y combatela; o recolecta 2 MN. / Entrada: +1 Poder contra tu proxima Bestia este turno. / Enfrentar 1 Bestia Basica o moverte 1 loseta revelada adyacente. / Si la Bestia no es derrotada, permanece bloqueando la loseta. |
| N1-06 | Claro de Resonancia | canonical_pending | FULLY | sí |  |  | 5 | Elige: roba 3 Resonancias y descarta 1; o recolecta 2 EK. / Entrada: Roba 1 Resonancia y descarta 1. / Robar 1 Resonancia y descartar 1. |
| N1-07 | Ruinas del Eco | canonical_pending | DATA_ONLY | no |  |  | 3 | Elige: revela 1 Bestia Basica y combatela; o recolecta 2 MR o 2 EK. / Entrada: Obten 1 MR o 1 EK. / Enfrentar 1 Bestia Basica o recolectar 2 MR o 2 EK. / Si la Bestia no es derrotada, permanece bloqueando la loseta. |
| N1-08 | Puente de Musgo | canonical_pending | DATA_ONLY | no |  |  | 2 | Mira 2 Karmany N1, elige 1 y dejalo visible aqui; el otro va al fondo. Alternativamente, mira una loseta N2 adyacente sin revelarla. / Entrada: Mira la primera carta de Karmany N1; dejala arriba o abajo. / Vinculo guiado N1: mira 2 Karmany N1, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese en su lugar. / Vinculo guiado maximo 1 vez por turno. |
| N1-09 | Pradera de Luma | canonical_pending | DATA_ONLY | no |  |  | 3 | Elige: muevete 1 loseta revelada adyacente; o mira una loseta Nivel 2 adyacente sin revelarla. / Entrada: Mira 1 loseta oculta adyacente. / Moverte 1 loseta revelada o mirar una loseta oculta adyacente. |
| N1-10 | Pozo de Bruma | canonical_pending | FULLY | sí |  |  | 5 | Elige: recolecta 2 EK; o roba 2 Resonancias y descarta 1. / Entrada: Roba 1 Resonancia y descarta 1. / Recolectar 2 EK o robar 1 Resonancia y descartar 1. |
| N1-11 | Rocas del Alba | canonical_pending | FULLY | sí |  |  | 5 | Elige: recolecta 2 MR; o cambia 2 MN por 2 MR. / Entrada: Obten 1 MR. / Recolectar 2 MR. |
| N1-12 | Sendero Partido | canonical_pending | DATA_ONLY | no |  |  | 3 | Elige: muevete a una loseta revelada adyacente; o mira una loseta Nivel 2 adyacente. / Entrada: Mira 1 loseta oculta adyacente. / Moverte 1 loseta revelada o mirar una loseta oculta adyacente. |
| N1-13 | Refugio Menor | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: mira 2 Karmany N1, deja 1 visible y devuelve el otro al fondo; o recolecta 2 MN. / Entrada: Mira la primera carta de Karmany N1; dejala arriba o abajo. / Vinculo guiado N1: mira 2 Karmany N1, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 MN. / Vinculo guiado maximo 1 vez por turno. |
| N1-14 | Hierbas de Vael | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: revela 1 Bestia Basica y combatela; o recolecta 2 MN. / Entrada: +1 Poder contra tu proxima Bestia este turno. / Enfrentar 1 Bestia Basica o robar 2 Resonancias y descartar 1. / Si la Bestia no es derrotada, permanece bloqueando la loseta. |
| N1-15 | Taller Improvisado | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: craftea 1 Equipo basico pagando costo normal; o recolecta 2 MN. / Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo. / Craftear 1 Equipo basico o recolectar 2 MN. / No permite Equipo avanzado ni ancestral. |
| N1-16 | Fuente Serena | canonical_pending | FULLY | sí |  |  | 5 | Elige: roba 2 Resonancias y descarta 1; o recolecta 2 EK. / Entrada: Roba 1 Resonancia y descarta 1. / Recolectar 2 EK o robar 2 Resonancias y descartar 1. |
| N1-17 | Colina de Guardia | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: revela 1 Bestia Basica y combatela; o mira una loseta Nivel 2 adyacente sin revelarla. / Entrada: Mira 1 loseta oculta adyacente. / Enfrentar 1 Bestia Basica o recolectar 2 MR. / Si la Bestia no es derrotada, permanece bloqueando la loseta. |
| N1-18 | Cruce de Raices | canonical_pending | FULLY | sí |  |  | 6 | Elige: recolecta 2 MN, 2 MR o 2 EK. / Entrada: Obten 1 recurso comun a eleccion. / Recolectar 2 MN. / Uso posterior solo da MN; Al explorar y Entrada permiten recurso flexible. |
| N2-02 | Bosque de Vinculo | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: mira 2 Karmany N2, deja 1 visible y devuelve el otro al fondo; o recolecta 2 EK. / Entrada: Mira la primera carta de Karmany N2; dejala arriba o abajo. / Vinculo guiado N2: mira 2 Karmany N2, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 EK. / Vinculo guiado maximo 1 vez por turno. |
| N2-03 | Ruinas del Eco | canonical_pending | FULLY | sí |  |  | 5 | Elige: revela 1 Bestia Media y combatela; si la derrotas, roba 2 Resonancias y conserva 1; o recolecta 2 EK. / Entrada: Roba 1 Resonancia y descarta 1. / Enfrentar 1 Bestia Media o robar 2 Resonancias y conservar 1; descarta la otra. / Si la Bestia no es derrotada, permanece bloqueando la loseta. |
| N2-04 | Atalaya Exterior | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: roba 1 Resonancia y mira una loseta N3 adyacente; o si hay jugador adyacente, puedes iniciar Duelo. / Entrada: +1 Poder en tu proximo PvP este turno; si no hay rival legal, roba 1 y descarta 1 Resonancia. / Mirar una loseta oculta adyacente o iniciar Duelo contra jugador en la misma loseta o adyacente. |
| N2-06 | Santuario Quebrado | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: mira 2 Karmany N2, deja 1 visible y devuelve el otro al fondo; o recolecta 2 EK. / Entrada: Mira la primera carta de Karmany N2; dejala arriba o abajo. / Vinculo guiado N2: mira 2 Karmany N2, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 EK. / Vinculo guiado maximo 1 vez por turno. |
| N2-07 | Garganta del Aullido | canonical_pending | FULLY | sí |  |  | 4 | Elige: revela 1 Bestia Media y combatela; o roba 2 Resonancias y descarta 1. / Entrada: +1 Poder contra tu proxima Bestia Media o superior este turno. / Enfrentar 1 Bestia Media o robar 2 Resonancias y descartar 1. / Si la Bestia no es derrotada, permanece bloqueando la loseta. |
| N2-08 | Refugio de Karmany | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: mira 2 Karmany N2, deja 1 visible y devuelve el otro al fondo; o recolecta 2 EK. / Entrada: Mira la primera carta de Karmany N2; dejala arriba o abajo. / Vinculo guiado N2: mira 2 Karmany N2, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. Tambien puedes recolectar 2 EK. / Vinculo guiado maximo 1 vez por turno; no reduce FA. |
| N2-09 | Mercado de Ruinas | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: mira 2 cartas de Equipo, deja 1 visible; o craftea 1 Equipo basico. / Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo. / Craftear 1 Equipo basico o renovar 1 carta del mercado de Equipo. / Solo 1 crafteo por turno. |
| N2-10 | Puente de Atalaya | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: muevete 1 loseta revelada; o mira una loseta Nivel 3 adyacente. / Entrada: Mira 1 loseta N3 oculta adyacente. / Moverte 1 loseta revelada o mirar una loseta oculta adyacente. |
| N2-11 | Nido Salvaje | canonical_pending | FULLY | sí |  |  | 5 | Elige: revela 1 Bestia Media y combatela; o roba 2 Resonancias y descarta 1. / Entrada: +1 Poder contra tu proxima Bestia Media o superior este turno. / Enfrentar 1 Bestia Media o robar 2 Resonancias y descartar 1. / Si la Bestia no es derrotada, permanece bloqueando la loseta. |
| N2-12 | Obelisco Menor | canonical_pending | DATA_ONLY | no |  |  | 3 | Elige: recolecta 2 EK; o mejora tu Libro pagando su costo normal. / Entrada: Obten 1 EK. / Recolectar 2 EK o mejorar Libro. |
| N3-01 | Arena de Ruinas | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: inicia Duelo contra un jugador en la misma loseta o adyacente; o roba 3 Resonancias, conserva 2 y descarta 1. / Entrada: Roba 1 Resonancia y descarta 1. / Iniciar Duelo contra jugador en la misma loseta o adyacente; o robar 2 Resonancias, conservar 1 y descartar 1. / Si pierdes un Duelo iniciado desde esta loseta, el ganador puede elegir recompensa PvP normal y ademas hacerte retroceder 1 loseta. |
| N3-04 | Puerta del Santuario | canonical_pending | DATA_ONLY | no |  |  | 2 | Roba 3 Resonancias, conserva 2 y descarta 1. / Entrada: Roba 1 Resonancia y descarta 1. / Roba 2 Resonancias, conserva 1 y descarta 1. |
| N3-05 | Santuario del Eco Ancestral | canonical_pending | DATA_ONLY | no |  |  | 2 | Mira 2 Karmany N3, elige 1 y dejalo visible aqui; el otro va al fondo. / Entrada: Mira la primera carta de Karmany N3; dejala arriba o abajo. / Vinculo guiado N3: mira 2 Karmany N3, elige 1 y puedes intentar vincularlo inmediatamente; si ya hay uno visible, puedes intentar vincular ese. / Vinculo guiado maximo 1 vez por turno. |
| N3-06 | Fisura Ancestral | canonical_pending | DATA_ONLY | no |  |  | 2 | Elige: revela 1 Bestia Compleja y combatela; o recolecta 1 FA descartando 2 cartas de tu mano. / Entrada: +1 Poder contra tu proxima Bestia Compleja, Jefe o Legendaria este turno. / Enfrentar 1 Bestia Compleja o recolectar 1 FA descartando 2 cartas. / Maximo 1 FA por jugador por ronda desde esta loseta. |
| I-01 | Refugio del Valle Jade | directo | FULLY | sí |  |  | 5 | No otorga recurso automático al comenzar. El jugador inicia aquí solo con recursos comunes. / Obtén 1 MN. / Recolectar 2 Material Natural. / Sin límite especial. |
| I-02 | Campamento del Rio Bruma | directo | FULLY | sí |  |  | 4 | No otorga recurso automatico al comenzar. / Entrada: Obten 1 EK. / Recolectar 2 EK. |
| I-03 | Puesto Rocoso | directo | FULLY | sí |  |  | 5 | No otorga recurso automatico al comenzar. La ventaja de crafteo se aplica mediante Uso posterior. / Entrada: Obten 1 MR. / Recolectar 2 MR. |
| I-04 | Sendero del Primer Vinculo | directo | FULLY | sí |  |  | 3 | No otorga recurso automatico al comenzar. / Entrada: Obten 1 MN o 1 EK. / Recolectar 2 MN o 2 EK. |
| L-01 | Santuario de Aeterna | directo | FULLY | sí |  |  | 5 | Si no cumples requisitos, roba 2 Resonancias y descarta 1. Si cumples, puedes enfrentar a Aeterna Draconis pagando 1 FA o prepararte robando 3 Resonancias y descartando 1. / Si ya usaste Sintonia del Santuario, roba 1 Resonancia y descarta 1; si no, Sintonia reemplaza esta bonificacion. / Intentar Legendario si cumples requisitos; Sintonizar con Aeterna una vez por partida; o, si Aeterna ya fue derrotada, recolectar 2 EK una vez por ronda. / Requiere Libro III, 1 FA disponible, ronda habilitada y Karmany activo. Aeterna solo puede derrotarse una vez por partida. |
| N1-01 | Bosque de Raíces | directo | FULLY | sí |  |  | 4 | Elige: recolecta 2 MN; o roba 2 Resonancias y descarta 1. / Obtén 1 MN. / Recolectar 2 MN. / Sin límite especial. |
| N1-02 | Mina Pequena | directo | FULLY | sí |  |  | 5 | Elige: recolecta 2 MR; o mira 2 cartas de Equipo, deja 1 visible y devuelve la otra abajo. / Entrada: Obten 1 MR. / Recolectar 2 MR. |
| N1-03 | Arroyo Karmico | directo | FULLY | sí |  |  | 2 | Elige: recolecta 2 EK; o roba 2 Resonancias y descarta 1. / Entrada: Obten 1 EK. / Recolectar 2 EK. |
| N1-04 | Campamento Antiguo | directo | FULLY | sí |  |  | 2 | Elige: craftea 1 Equipo basico pagando su costo normal; o recolecta 2 MN. / Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo. / Craftear 1 Equipo basico o recolectar 2 MN. / No permite craftear Equipo avanzado o ancestral. |
| N2-01 | Nido de Bruma | directo | FULLY | sí |  |  | 6 | Elige: revela 1 Bestia Media y combatela; o recolecta 2 EK. / Entrada: +1 Poder contra tu proxima Bestia Media o superior este turno. / Enfrentar 1 Bestia Media o recolectar 2 EK. / Si la Bestia no es derrotada, permanece bloqueando la loseta. |
| N2-05 | Paso de Cristal | directo | FULLY | sí |  |  | 2 | Elige: recolecta 2 MR y mira 1 carta del mercado; o craftea 1 Equipo Basico pagando su costo. / Entrada: Mira 1 carta de Equipo del mazo; dejala arriba o abajo. / Recolectar 2 MR o craftear 1 Equipo Basico/Avanzado si puedes pagar. / Maximo 1 crafteo por turno desde esta loseta. |
| N3-02 | Forja Antigua | directo | PARTIAL | sí |  |  | 2 | Elige una preparacion de Forja segun v0.74. / Entrada: preparacion de Forja. / Craftear Equipo Avanzado/Ancestral; mejorar Libro si puedes pagar; o convertir 2 recursos comunes en 1 FA una vez por jugador. / Conversion a FA maximo una vez por jugador por partida. |
| N3-03 | Cueva de Cristal Ancestral | directo | FULLY | sí |  |  | 3 | Elige: revela 1 Bestia Compleja y combatela; si la derrotas obtienes +1 FA; o recolecta 1 FA; o recolecta 2 MR y roba 2 Resonancias y descarta 1. / Entrada: +1 Poder contra tu proxima Bestia Compleja, Jefe o Legendaria este turno. / Enfrentar 1 Bestia Compleja, recolectar 2 MR o recolectar 1 FA. / Maximo 1 FA por jugador por ronda desde esta loseta. |

## Karmany

| ID | Nombre | Ruta | Estado | Jugable | Hook | Hueco declarado | Tests | Texto canónico |
|---|---|---|---|---|---|---|---:|---|
| K-06 | Brisu | canonical_pending | PARTIAL | no | after_explore_n1 | falta selector privado de loseta oculta adyacente | 2 | Paga 2 EK o derrota Defensa 8 |
| K-07 | Rocerno | canonical_pending | PARTIAL | no | defeat_resource_loss | mitigacion estructurada contra derrota de Bestia cubierta; falta extender el trigger generico a otras derrotas | 4 | Paga 2 MR + 1 MN o derrota Defensa 9 |
| K-08 | Mistolin | canonical_pending | PARTIAL | no | resonance_draw | falta evento central robar+descartar Resonancia | 2 | Paga 2 EK |
| K-12 | Nimbara | canonical_pending | PARTIAL | no | defeat_beast_resource_loss | mitigacion para consecuencias estructuradas cubierta; faltan Bestias canonical_pending sin consequence IDs ejecutables | 4 | Paga 1 EK + 2 MR o derrota Defensa 12 |
| K-13 | Ferrak | canonical_pending | FULLY | no | beast_combat_medium |  | 3 | Paga 2 MR + 2 MN o derrota Defensa 14 |
| K-14 | Selenix | canonical_pending | PARTIAL | no | combat_won | falta evento post-combate para robo de Resonancia | 2 | Paga 1 MN + 2 EK |
| K-15 | Lignar | canonical_pending | PARTIAL | no | tile_collect_conversion | requiere eleccion de recurso obtenido y destino | 2 | Paga 2 MN + 1 EK o derrota Defensa 12 |
| K-16 | Volcrin | canonical_pending | PARTIAL | no | beast_combat_risk | autoriza Riesgo; falta descarte adicional de Resonancia en cara 1 | 2 | Derrota Defensa 14 |
| K-17 | Orial | canonical_pending | FULLY | no | pvp_defense |  | 4 | Paga 3 EK o derrota Defensa 12 |
| K-18 | Torkal | canonical_pending | PARTIAL | no | beast_defeat_choice | requiere elegir descarte de Resonancia en lugar de recursos | 2 | Paga 3 MR o derrota Defensa 14 |
| K-19 | Velkar | canonical_pending | PARTIAL | no | pvp_resonance_order | falta ventana PvP secuencial de declaracion | 2 | Derrota Defensa 16 |
| K-20 | Dravok | canonical_pending | PARTIAL | no | beast_combat_risk | autoriza Riesgo; falta eleccion/aplicacion de 2 recursos al ganar con 6 | 2 | Derrota Defensa 18 |
| K-21 | Celestia | canonical_pending | PARTIAL | no | combat_loss | la mitigacion contra Bestia y el consumo de la primera derrota PvP estan integrados; faltan Aeterna y combate contra Karmany sin vincular | 6 | Paga 1 FA + 2 EK o derrota Defensa 16 |
| K-22 | Runakar | canonical_pending | FULLY | no | high_tier_combat |  | 4 | Derrota Defensa 20 o paga 1 FA + 3 MR |
| K-23 | Eryndra | canonical_pending | PARTIAL | no | combat_resonance_zero | falta adaptador de Resonancia +0 a +4 una vez por combate | 2 | Derrota Defensa 16 o paga 1 FA + 2 EK |
| K-01 | Terrakor | directo | FULLY | sí | beast_combat |  | 13 | Karmany inicial |
| K-02 | Aquaris | directo | FULLY | sí | beast_defeat_choice |  | 6 | Karmany inicial. |
| K-03 | Pyrox | directo | FULLY | sí | beast_combat_risk |  | 6 | Karmany inicial |
| K-04 | Lumirra | directo | FULLY | sí | combat_resonance_filter |  | 6 | Karmany inicial |
| K-05 | Floravia | directo | FULLY | sí | collect_mn |  | 10 | Paga 2 MN + 1 EK o derrota Defensa 8 |
| K-09 | Verdan | directo | FULLY | sí | passive_none |  | 4 | Derrota Defensa 9 |
| K-10 | Brumak | directo | FULLY | sí | beast_combat_n2 |  | 9 | Paga 3 EK o derrota Defensa 12 |
| K-11 | Rauk Colmillo | directo | FULLY | sí | beast_combat_risk |  | 6 | Derrota Defensa 14 |
| K-24 | Aeterna Draconis | directo | FULLY | sí | combat_resonance_replay |  | 8 | Solo en Santuario de Aeterna. Requiere Libro III, 1 FA disponible para intento, ronda 6 o 7 en mapa base / 8 o 9 en mapa 41 y Karmany activo. |
| K-25 | Zephyr | directo | FULLY | sí | after_explore |  | 4 | Karmany inicial. |
| K-26 | Umbrio | directo | PARTIAL | sí | forced_discard | F48.2: ventana de pago en el descarte forzado por Bestia; ningún contenido jugable obliga hoy a un rival a hacerte descartar (sin fuente para esa cláusula) | 5 | Karmany inicial |
| K-27 | Gemmir | directo | FULLY | sí | collect_conversion |  | 4 | Karmany inicial. |
| K-28 | Vulkai | directo | FULLY | sí | beast_combat_risk |  | 5 | Karmany inicial |

## Bestias

| ID | Nombre | Ruta | Estado | Jugable | Hook | Hueco declarado | Tests | Texto canónico |
|---|---|---|---|---|---|---|---:|---|
| B-01 | Garravol | directo | FULLY | sí | generic_reward_defeat_choice |  | 10 | Ninguno. / Descarta 2 recursos basicos de tu eleccion. / 1 PL + 2 MN |
| B-02 | Picorroca | directo | FULLY | sí | risk_used_plus_2_power |  | 6 | Si usaste Dado de Riesgo 2.0, gana +2 Poder. / Retrocede 1 loseta. / 1 PL + 2 MR |
| B-04 | Murcielago Bruma | directo | FULLY | sí | generic_resonance_reward |  | 3 | Ninguno. / Descarta 1 Resonancia. / 1 PL + roba 3 Resonancias y descarta 1. |
| B-07 | Terranuk | directo | FULLY | sí | stable_win_plus_2_mn |  | 10 | Si lo derrotas con Karmany Estable, obtienes +2 MN. / Descarta 2 recursos basicos de tu eleccion y retrocedes 1 loseta. / 2 PL + 2 MR |
| B-15 | Vermis de Cristal | directo | FULLY | sí | generic_reward_defeat_choice |  | 9 | Permanece si no es derrotada. / Descarta 2 recursos basicos de tu eleccion y 1 carta de la mano. / 3 PL + 1 FA |
| B-22 | Custodio del Santuario | directo | FULLY | sí | requires_book_2_or_higher |  | 9 | Solo puede enfrentarse con Libro II o superior. / Descarta 3 recursos basicos de tu eleccion y retrocedes 1 loseta. / 5 PL + 1 FA |
| B-23 | Drakmaw | directo | PARTIAL | no | risk_lock_equipment_choice | bloqueo de Riesgo ejecutable; falta seleccion de Equipo ancestral y descartes de derrota | 4 | Durante este combate no puedes repetir ni modificar el Dado de Riesgo. / Pierdes 2 recursos basicos, 1 Resonancia y retrocedes 1 loseta. / 6 PL + 2 FA + roba 2 Equipo y conserva 1 ancestral si esta disponible. |
| B-03 | Raicillo Feral | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Si tu Karmany es Recolector, gana +2 Poder en este combate. / Pierdes 2 MN si tienes; si no, 2 recursos basicos de tu eleccion. / 1 PL + 2 MN |
| B-05 | Cuernillo Verde | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | No puede ser evitada con cartas de movimiento. / Descarta 2 recursos basicos de tu eleccion. / 1 PL + 2 MN o 2 EK |
| B-06 | Limo de Runa | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Las Resonancias +0 no suman efectos contra esta Bestia. / Retrocede 1 loseta. / 1 PL + 2 EK |
| B-08 | Brumacerno | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Las Resonancias +0 no pueden usarse contra esta Bestia. / Retrocede 1 loseta y descarta 1 Resonancia. / 2 PL + 2 EK |
| B-09 | Garraespina | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Si pierdes, no puedes recolectar en tu siguiente accion. / Descarta 2 recursos basicos de tu eleccion. / 2 PL + 2 MN + roba 3 Resonancias y descarta 1 |
| B-10 | Vigia de Atalaya | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Retrocede 1 loseta. / 2 PL + mira una loseta oculta adyacente |
| B-11 | Escarabajo Runico | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Si ganas con Catalizador equipado, gana +1 PL. / Pierdes 2 MR si tienes; si no, 2 recursos basicos de tu eleccion. / 2 PL + 2 MR |
| B-12 | Aullador de Bruma | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Antes del combate, debes jugar tu Resonancia boca abajo. / Descarta 1 carta de tu mano. / 2 PL + 2 EK |
| B-13 | Raptor de Ruinas | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Si usas Herramienta equipada, gana +2 Poder contra esta Bestia. / Pierdes 2 recursos basicos y retrocedes. / 2 PL + puedes renovar 1 carta de Equipo del mercado |
| B-14 | Feraluz | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Si no jugaste Resonancia en este combate, esta Bestia gana +1 Defensa. / Descarta 1 Resonancia si tienes. / 2 PL + roba 3 Resonancias y descarta 1 |
| B-16 | Colmillo de Ceniza | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Si usas Dado de Riesgo 2.0 y sacas 1, descarta tambien 1 Resonancia. / Descarta 3 recursos basicos de tu eleccion. / 3 PL + 2 MR + 2 EK |
| B-17 | Guardian del Umbral | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Solo puede enfrentarse si tienes Libro II o superior. / Retrocede 1 loseta y descarta 1 Resonancia. / 3 PL + 1 FA |
| B-18 | Cervix de Obsidiana | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Los efectos de Proteccion no evitan el retroceso contra esta Bestia. / Pierdes 2 MR y retrocedes. / 3 PL + roba 2 Equipo y conserva 1 del mazo; puedes dejarlo en mercado |
| B-19 | Brumagor | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Si ganas usando carta +3 o mayor, gana +1 PL. / Descarta 2 Resonancias. / 3 PL + 2 EK + roba 3 Resonancias y descarta 1 |
| B-20 | Raiz Devora | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Si tu Karmany es Recolector, esta Bestia gana +1 Defensa. / Pierdes 1 recurso y no puedes moverte en tu siguiente accion. / 3 PL + 2 MN + 1 FA |
| B-21 | Centinela Runico | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Permanece si no es derrotada. / Descarta 1 Equipo equipado de tu eleccion si tienes; si no, descarta 1 recurso basico de tu eleccion. / 3 PL + 2 MR + roba 1 Resonancia |
| B-24 | Eco de Aeterna | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; reglas aun no estructuradas para runtime | 2 | Si tienes Libro III, gana +2 Poder contra esta Bestia. / Descarta 1 Resonancia y pierde 2 EK. / 5 PL + roba 2 Resonancias y conserva 1 |

## Equipos

| ID | Nombre | Ruta | Estado | Jugable | Hook | Hueco declarado | Tests | Texto canónico |
|---|---|---|---|---|---|---|---:|---|
| EQ-06 | Sello de Impacto | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | La primera vez por ronda que derrotes una Bestia media o compleja, gana +1 PL. |
| EQ-07 | Anillo del Eco | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Una vez por ronda, repite un Dado de Riesgo. Debes conservar el nuevo resultado. |
| EQ-10 | Armadura de Terracota | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | La primera vez por ronda que pierdas contra una Bestia, pierde 2 recursos basicos menos. |
| EQ-11 | Capa de Bruma | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | La primera vez por ronda que pierdas contra una Bestia, no retrocedes. |
| EQ-12 | Escudo de Raiz | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Cuando defiendes en PvP, gana +2 Poder. |
| EQ-13 | Brazal de Piedra | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | La primera vez por ronda que perderias MN o MR, evita hasta 2 de esos recursos. |
| EQ-14 | Manto de Serenidad | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | La primera vez por ronda que una Bestia te obligue a descartar una Resonancia, ignora ese descarte. |
| EQ-15 | Coraza Runica | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Una vez por ronda, ignora el efecto negativo de una cara 1 o 2 del Dado de Riesgo. |
| EQ-16 | Guardia del Libro | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Una vez por ronda, despues de perder un combate, roba 2 Resonancias y conserva 1; descarta la otra. |
| EQ-17 | Placa Ancestral | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | La primera vez por ronda que pierdas contra una Bestia compleja o jefe, no pierdes recursos. |
| EQ-18 | Velo de Aeterna | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Contra Jefes o Legendarios, puedes jugar hasta 2 Resonancias en ese combate. Este efecto es una excepcion al limite normal de 1 Resonancia por jugador por combate. |
| EQ-20 | Botas Ligeras | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Una vez por ronda, si llegas a una loseta Nivel 2 o superior, puedes moverte 1 loseta revelada adyacente adicional sin gastar accion. |
| EQ-21 | Brujula de Vael | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Antes de Explorar, mira 1 loseta oculta adyacente. |
| EQ-22 | Mochila Reforzada | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Tu limite de mano aumenta a 7. |
| EQ-23 | Lampara de Ruinas | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | La primera vez por ronda que explores una loseta Nivel 2, mira la primera carta del mazo de Bestias y puedes dejarla arriba o ponerla al fondo. |
| EQ-24 | Cuerda de Atalaya | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Una vez por ronda, despues de resolver una loseta, puedes moverte 1 loseta revelada adyacente. |
| EQ-25 | Kit de Artesano | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Tu primer Equipo basico que craftees cada ronda cuesta 1 recurso comun menos. |
| EQ-26 | Taladro de Cristal | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Una vez por partida, la primera vez que obtengas FA mediante una loseta o al derrotar una Bestia despues de crear este Equipo, obten +1 FA adicional. No se activa con Mision ni Sintonia. |
| EQ-27 | Mapa de las Derivas | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Antes de Explorar una loseta Nivel 3, mira hasta 2 losetas Nivel 3 ocultas adyacentes y elige cual explorar. |
| EQ-28 | Colgante de Armonia | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Tu primer vinculo de cada ronda cuesta 1 recurso comun menos. No reduce FA. |
| EQ-29 | Piedra de Calma | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Despues de perder un PvP, roba 1 Resonancia. |
| EQ-30 | Amuleto de Raiz | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Al final de tu turno, si no combatiste, roba 1 Resonancia. |
| EQ-31 | Medallon del Eco | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | La primera vez por ronda que juegues una Resonancia +0, roba 1 Resonancia y descarta 1. |
| EQ-32 | Reliquia de Vinculo | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Tu primer Karmany Nivel 2 vinculado cada ronda cuesta 1 recurso comun menos. No reduce FA. |
| EQ-33 | Totem del Guardian | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Si tienes un Karmany Defensivo activo, gana +2 Poder contra Bestias. |
| EQ-35 | Fragmento del Libro | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Una vez por partida, despues de usar una Resonancia, devuelvela a tu mano en vez de descartarla. |
| EQ-36 | Corona de Resonancia | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | Al final de la partida, si tienes Libro III, gana +3 PL. |
| EQ-01 | Cristal de Crecimiento | directo | FULLY | sí | automatic_beast_power |  | 7 | Tu Karmany gana +2 Poder contra Bestias. |
| EQ-02 | Guante Runico | directo | FULLY | sí | first_zero_resonance_round |  | 6 | La primera Resonancia +0 que juegues en cada ronda gana +2 Poder. |
| EQ-03 | Baculo de Bruma | directo | FULLY | sí | after_explore_next_combat |  | 4 | Despues de Explorar, gana +2 Poder en tu proximo combate de ese turno. |
| EQ-04 | Daga de Resonancia | directo | FULLY | no | after_pvp_draw_resonance |  | 4 | Despues de un PvP, roba 1 Resonancia. |
| EQ-05 | Nucleo Luminico | directo | FULLY | sí | before_combat_resonance_filter |  | 7 | Una vez por ronda, antes de combatir, roba 2 Resonancias y conserva 1; descarta la otra. |
| EQ-08 | Prisma Ancestral | directo | FULLY | sí | resonance_played_power |  | 6 | La Resonancia que juegues en combate gana +2 Poder. |
| EQ-09 | Catalizador de Aeterna | directo | FULLY | sí | boss_legendary_power |  | 7 | Contra Jefes o Legendarios, gana +4 Poder. |
| EQ-19 | Pico Runico | directo | FULLY | no | collect_mr_once_round |  | 4 | Cuando recolectes MR, obten +2 MR adicionales. Maximo una vez por ronda. |
| EQ-34 | Sello del Santuario | directo | FULLY | no | legendary_power |  | 5 | Contra Legendarios, gana +4 Poder. |

## Resonancias

| ID | Nombre | Ruta | Estado | Jugable | Hook | Hueco declarado | Tests | Texto canónico |
|---|---|---|---|---|---|---|---:|---|
| R-10 | Pulso de Batalla | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 2 | En PvP, si el rival jugo una Resonancia en este combate, gana +2 Poder adicional; si no jugo Resonancia, gana +1 Poder adicional. |
| R-11 | Destello Final | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Solo puedes usarla en ronda 6 o 7. No puede usarse contra Aeterna. Despues descarta 2 recursos basicos. |
| R-12 | Ira del Santuario | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Contra Jefes o Legendario, gana +3 Poder adicional. |
| R-14 | Guardia de Raiz | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Si pierdes contra Bestia, no pierdes recursos basicos. Si evita al menos 1 recurso perdido, roba 1 Resonancia. |
| R-15 | Reflejo Karmico | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Si pierdes PvP, el rival no puede robar carta ni asimilar carta. Si pierdes el PvP, roba 1 Resonancia. |
| R-16 | Escudo Breve | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Si pierdes, reduce la penalizacion en hasta 2 recursos basicos. |
| R-17 | Paso Cubierto | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Juega al sufrir un retroceso: evita ese retroceso y despues puedes moverte 1 loseta revelada adyacente. |
| R-18 | Calma Interior | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Cancela el descarte de 1 Resonancia provocado por derrota. Si cancelas ese descarte, roba 1 Resonancia y descarta 1. |
| R-19 | Piel de Bruma | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Juega cuando pierdas un combate: no retrocedes. |
| R-21 | Paso Silencioso | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Juega antes de un combate obligatorio contra Bestia para evitarlo. No funciona contra Jefes ni Legendarios. |
| R-23 | Visita Segura | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Despues de usar Mover para entrar en una loseta revelada nueva para ti, roba 2 Resonancias y descarta 1. |
| R-24 | Avance Ligero | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Muevete 1 loseta revelada adicional. Si terminas en una loseta Nivel 2 o superior, roba 1 Resonancia. |
| R-25 | Rastreo de Vael | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Si revelas Nivel 2, puedes mirar la primera Bestia antes de combatir. Si combates esa Bestia, gana +2 Poder. |
| R-26 | Eco del Bosque | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Al explorar Nivel 1, recolecta 2 MN adicionales. Si ya estas en Nivel 2 o superior, puedes ganar 1 EK en vez de esos MN. |
| R-27 | Brujula Espiritual | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Antes de Explorar, mira una loseta Nivel 3 oculta adyacente. Si es Santuario, roba 1 Resonancia; si no, roba 1 Resonancia y descarta 1. |
| R-28 | Camino Abierto | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Despues de explorar, puedes moverte a una loseta revelada adyacente. |
| R-29 | Pulso de Vinculo | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Si usas esta carta al derrotar un Karmany, paga 1 EK menos para vincularlo. |
| R-30 | Llamado Sereno | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Mira 3 Karmany del mazo compatible con tu nivel actual; revela 1 y devuelve los otros abajo. Si no revelas o no puedes revelar un Karmany, gana 1 EK. |
| R-31 | Cambio de Guardia | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Antes de combatir, cambia tu Karmany activo por uno en reserva sin gastar accion. El nuevo Karmany gana +1 Poder en este combate. |
| R-32 | Resonancia Compartida | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Si tu Karmany fue vinculado esta ronda, gana +2 Poder adicional. |
| R-33 | Marca de Confianza | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Al vincular un Karmany, paga 1 recurso comun menos. No reduce FA. Despues roba 1 Resonancia. |
| R-34 | Eco de Compania | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Si tienes 2 o mas Karmany, roba 2 Resonancias y descarta 1. |
| R-35 | Contraimpulso | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Despues de que el rival juegue Resonancia, juega esta carta y gana +2 Poder adicional. |
| R-36 | Mano Rapida | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Cuando un rival intente robar carta de tu mano o asimilar carta, descarta esta carta para cancelar ese efecto. Si cancelas el efecto, roba 1 Resonancia. |
| R-38 | Reserva Oculta | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Despues de descartar recursos basicos por una derrota, roba 1 Resonancia y descarta 1. |
| R-39 | Destino Cambiante | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Despues de lanzar Dado de Riesgo 2.0, repite el dado, convierte un resultado 1 en 3, o cancela el descarte de la cara 2. Si repites, debes quedarte con el nuevo resultado. No puede combinarse con Anillo del Eco en el mismo combate. |
| R-40 | Ultimo Aliento | canonical_pending | PARTIAL | no | canonical_pending | Resource aislado en canonical_pending; regla aun no promovida a runtime directo | 1 | Si estas perdiendo un combate por 4 o menos, juega esta carta para sumar +4 Poder. Alternativamente, puedes lanzar Dado de Riesgo 2.0 aunque tu Karmany no sea Salvaje; ese dado no puede repetirse ni modificarse por otro efecto. |
| R-01 | Impulso Luminico | directo | FULLY | sí | combat_power_win_ek |  | 10 | Combate: +4 Poder. Si ganas, recupera 2 EK. |
| R-02 | Golpe Salvaje | directo | FULLY | sí | risk_authorization_discard |  | 5 | Despues del combate, descarta 1 carta de tu mano. Si tu Karmany no usa Dado de Riesgo, puedes lanzar el Dado de Riesgo 2.0; aplica resultados 1-6 completos. Ese dado no puede repetirse ni modificarse por otro efecto. |
| R-03 | Corte de Bruma | directo | FULLY | sí | tile_recent_draw_filter |  | 7 | Combate: +4 Poder. Si estas en una loseta revelada o explorada este turno, roba 2 Resonancias y descarta 1. |
| R-04 | Embate de Raiz | directo | FULLY | sí | beast_bonus_power |  | 4 | Combate: +3 Poder. Si combates contra Bestia, gana +2 Poder adicional. |
| R-05 | Furia Controlada | directo | FULLY | sí | pvp_risk_authorization |  | 5 | Solo PvP legal. Si pierdes, descarta 1 Resonancia adicional de tu mano si tienes. Puedes lanzar Dado de Riesgo 2.0 aunque tu Karmany no sea Salvaje; aplica resultados 1-6 completos. No puede combinarse con otro efecto que permita Dado en este PvP. |
| R-06 | Chispa del Libro | directo | FULLY | sí | book_draw_filter |  | 6 | Si tienes Libro II o III, roba 2 Resonancias y descarta 1. |
| R-07 | Golpe Certero | directo | FULLY | sí | exact_defense_draw |  | 4 | Carta segura de buen valor. Si esta carta te hace igualar exactamente la Defensa, roba 1 Resonancia. |
| R-08 | Resonancia Creciente | directo | FULLY | sí | stable_karmany_power |  | 2 | Combate: +3 Poder. Si usas Karmany Estable, gana +2 Poder adicional. |
| R-09 | Ruptura Runica | directo | FULLY | sí | beast_win_mr |  | 3 | Combate: +4 Poder. Si ganas contra Bestia, obten +2 MR. |
| R-13 | Defensa Instintiva | directo | FULLY | sí | prevent_retreat_on_loss |  | 7 | Combate: +3 Poder. Si pierdes, no retrocedes. |
| R-20 | Ultima Defensa | directo | FULLY | no | loss_draw_filter |  | 3 | Si pierdes de todos modos, roba 2 Resonancias y descarta 1. |
| R-22 | Mirada del Sendero | directo | PARTIAL | sí | exploration_peek_filter | Robo/descarte y condicion de mirar estan estructurados; falta resolver la seleccion real de loseta y la segunda mirada condicional de Nivel 1 | 2 | Mira 1 loseta oculta adyacente antes de explorar. Si es Nivel 1, puedes mirar otra Nivel 1 adyacente. Despues roba 1 Resonancia y descarta 1. |
| R-37 | Instinto de Caza | directo | FULLY | sí | beast_only_power |  | 5 | En un combate contra Bestia, gana +2 Poder. |

## Objetivos

| ID | Nombre | Ruta | Estado | Jugable | Hook | Hueco declarado | Tests | Texto canónico |
|---|---|---|---|---|---|---|---:|---|
| OP-A01 | Dominio Territorial | canonical_pending | DATA_ONLY | no |  |  | 2 | Ser el primer jugador en entrar a 2 losetas Nivel 3 distintas. |
| OP-A02 | Rumbo al Santuario | canonical_pending | DATA_ONLY | no |  |  | 2 | Ser el primer jugador en llegar al Santuario con Libro II o superior. |
| OP-C02 | Mano Resonante | canonical_pending | DATA_ONLY | no |  |  | 2 | Ser el primer jugador en jugar 3 Resonancias en combates distintos. |
| OP-E03 | Caminante de Vael | canonical_pending | DATA_ONLY | no |  |  | 2 | Ser el primer jugador en entrar mediante Mover en 3 losetas reveladas distintas. |
| OP-A03 | Preparacion Final | directo | FULLY | sí |  |  | 3 | Ser el primer jugador en terminar su turno con Libro II o superior, 2 Equipos y 1 FA. |
| OP-C01 | Cazador de Bruma | directo | FULLY | sí |  |  | 2 | Ser el primer jugador en derrotar 3 Bestias. |
| OP-C03 | Duelista del Eco | directo | FULLY | sí |  |  | 3 | Ser el primer jugador en ganar 1 PvP desde ronda 2 o posterior. |
| OP-D01 | Primer Vinculo | directo | FULLY | sí |  |  | 2 | Ser el primer jugador en vincular 1 Karmany no inicial. |
| OP-D02 | Forja Consistente | directo | FULLY | sí |  |  | 3 | Ser el primer jugador con 3 Equipos equipados. |
| OP-D03 | Libro Despierto | directo | FULLY | sí |  |  | 2 | Ser el primer jugador en mejorar a Libro II y tener 1 Karmany en reserva. |
| OP-E01 | Cartografo Experto | directo | FULLY | sí |  |  | 6 | Ser el primer jugador en visitar 5 losetas distintas. |
| OP-E02 | Explorador de Ruinas | directo | FULLY | sí |  |  | 2 | Ser el primer jugador en revelar 4 losetas durante la partida. |

## Misiones

| ID | Nombre | Ruta | Estado | Jugable | Hook | Hueco declarado | Tests | Texto canónico |
|---|---|---|---|---|---|---|---:|---|
| ME-K2 | Camino del Cazador | canonical_pending | DATA_ONLY | no |  |  | 2 | Derrota 1 Bestia Media o superior y entra a una loseta Nivel 3. |
| ME-M1 | Resonancia Decisiva | canonical_pending | DATA_ONLY | no |  |  | 2 | Gana 2 combates en los que hayas jugado una Resonancia. |
| ME-M2 | Eco Transformado | canonical_pending | DATA_ONLY | no |  |  | 2 | Gana 1 combate usando una Resonancia +0 modificada por un efecto y mejora tu Libro a Nivel II. |
| ME-N2 | Arsenal Escalonado | canonical_pending | DATA_ONLY | no |  |  | 2 | Crea al menos 1 Equipo Basico y 1 Equipo Avanzado durante la partida. |
| ME-O2 | Riesgo Calculado | canonical_pending | DATA_ONLY | no |  |  | 2 | Lanza el Dado de Riesgo en 3 combates y mejora tu Libro a Nivel II. |
| ME-S1 | Cartografia Viva | canonical_pending | DATA_ONLY | no |  |  | 2 | Visita 5 losetas distintas e incluye al menos una N2 y una N3. |
| ME-S2 | Ruta al Centro | canonical_pending | DATA_ONLY | no |  |  | 2 | Explora 2 losetas y entra al Santuario de Aeterna. |
| ME-A1 | Cartografo del Primer Eco | directo | FULLY | sí |  |  | 5 | Revela 3 losetas y entra al menos una vez en Nivel 2 o superior. |
| ME-A2 | Mapa de Legado | directo | FULLY | sí |  |  | 2 | Revela 2 losetas y mejora tu Libro a Nivel II. |
| ME-D1 | Rival de Vael | directo | FULLY | sí |  |  | 3 | Gana 1 PvP y derrota 1 Bestia en rondas distintas. |
| ME-D2 | Duelo Preparado | directo | FULLY | sí |  |  | 2 | Gana 1 PvP y termina un turno con Libro II o superior. |
| ME-K1 | Cazador del Umbral | directo | FULLY | sí |  |  | 4 | Derrota 2 Bestias; al menos una debe ser Media o superior. |
| ME-L1 | Vinculos del Camino | directo | FULLY | sí |  |  | 2 | Vincula 2 Karmany no iniciales. |
| ME-L2 | Guardian de Dos Ecos | directo | FULLY | sí |  |  | 2 | Vincula al menos 1 Karmany Nivel 2 y mejora tu Libro a Nivel II. |
| ME-N1 | Forja Personal | directo | FULLY | sí |  |  | 3 | Termina tu turno con 2 Equipos equipados y Libro II o superior. |
| ME-O1 | Apuesta Victoriosa | directo | FULLY | sí |  |  | 4 | Gana 2 combates en los que hayas lanzado el Dado de Riesgo. |

## Entrenadores

| ID | Nombre | Ruta | Estado | Jugable | Hook | Hueco declarado | Tests | Texto canónico |
|---|---|---|---|---|---|---|---:|---|
| E-01 | Alderion | directo | DATA_ONLY | sí |  | Requiere mirar losetas ocultas y elecciones de recompensa/orden que el runtime humano aun no representa. | 5 | La primera vez que explores en cada ronda, mira 1 loseta oculta adyacente adicional del mismo nivel antes de elegir. Si revelas una loseta que miraste, despues de resolverla obten 1 recurso basico a eleccion. La primera vez que reveles una loseta Nivel 2 o superior en cada ronda, elige: obten 1 recurso basico adicional o roba 1 Resonancia. / Una vez por ronda, despues de explorar una loseta oculta, roba 2 Resonancias y descarta 1. / Mira 1 loseta Nivel 1 adyacente antes de tu primera exploracion. |
| E-02 | Lyra | directo | DATA_ONLY | sí |  | Requiere elegir descuento o carta extra, encadenar Vincular dentro de Llamar Karmany y manipular la cima del mazo. | 3 | La primera vez en cada ronda que intentes vincular, mira 1 Karmany adicional o reduce el costo en 1 recurso comun. No reduce FA. Tu primer vinculo de la partida: roba 2 Resonancias y descarta 1. / Una vez por ronda, cuando uses Llamar Karmany, puedes intentar Vincular inmediatamente al elegido dentro de esa misma accion. / Mira la primera carta del mazo de Karmany; puedes dejarla arriba o ponerla al fondo. |
| E-03 | Dorian | directo | PARTIAL | sí |  | El setup roba exactamente 1 Resonancia; la pasiva requiere descarte elegido y la activa una autorizacion PvP propia con comparacion de PL. | 9 | Cuando ganas un PvP, roba 2 Resonancias y descarta 1. / Una vez por ronda desde ronda 2, puedes iniciar PvP contra un rival en tu loseta o adyacente con igual o mas PL, aunque la loseta no lo habilite. En tu primer PvP de la ronda ganas +3 Poder. Tregua se aplica normalmente. / Roba 1 Resonancia adicional durante la preparacion. |
| E-04 | Nara | directo | DATA_ONLY | sí |  | Descuento y crafteo remoto necesitan seleccionar recurso/carta y ampliar legalidad; el setup requiere inspeccion privada del mazo. | 4 | La primera vez que craftees en cada ronda, reduce el costo en 1 recurso comun. Nunca reduce FA. / Una vez por ronda, puedes crear 1 Equipo Basico visible del mercado desde cualquier loseta revelada. Si estas en N2 o N3, puedes crear 1 Equipo Avanzado visible. Equipo Ancestral requiere Forja o efecto especifico. / Mira la primera carta del mazo de Equipo; puedes dejarla arriba o ponerla al fondo. |
| E-05 | Maelis | directo | PARTIAL | sí |  | El setup Alpha roba y descarta 1, pero automatiza cual se descarta; las ventanas de Resonancia +0 aun no estan conectadas. | 4 | La primera vez en cada ronda que juegues una Resonancia +0, roba 1 Resonancia. / Una vez por ronda, una Resonancia +0 que juegues en combate obtiene +4 Poder. / Roba 1 Resonancia adicional y luego descarta 1 Resonancia. |
| E-06 | Kael | directo | DATA_ONLY | sí |  | La pasiva depende del historial PvP y categoria del primer combate; activa/setup requieren eleccion e inspeccion de Pila de Bestias. | 4 | La primera vez que combatas contra una Bestia media, compleja, jefe o legendaria en cada ronda, gana +2 Poder si no has iniciado PvP esta ronda. Contra Bestias basicas gana +1. / Una vez por ronda, despues de derrotar una Bestia, elige: obten +2 recursos basicos del tipo de la recompensa, o mira la primera carta de Bestia del mazo correspondiente. / Mira la primera carta del mazo de Bestias basicas y dejala arriba o ponla al fondo. |
| E-07 | Saira | directo | DATA_ONLY | sí |  | Pasiva y activa contienen elecciones de recurso/Poder/mirada/movimiento; setup requiere informacion oculta. | 3 | La primera vez que entres en una loseta revelada nueva para ti en cada ronda, elige: obten 1 recurso basico o gana +1 Poder en tu proximo combate esta ronda. La primera vez que entres en una loseta de un nivel que no habias visitado esta partida, roba 1 Resonancia u obten 1 recurso basico. / Una vez por ronda, despues de moverte, puedes mirar una loseta oculta N2/N3 adyacente o moverte 1 loseta revelada adicional. / Mira 1 loseta Nivel 1 adyacente antes de tu primera exploracion. |
| E-08 | Oryn | directo | PARTIAL | sí |  | El setup roba exactamente 1 Resonancia; pasiva/activa necesitan una ventana canonica completa del Dado de Riesgo y su limite de PL. | 6 | La primera vez que lances Dado de Riesgo en cada ronda: con 3-4 roba 1 Resonancia; con 5-6, si ganas, gana +1 PL. Maximo 2 PL por partida por esta pasiva. / Una vez por ronda, permite que un Karmany no Salvaje lance Dado de Riesgo. Si ese lanzamiento sale 1 o 2, puedes tratarlo como 3. / Roba 1 Resonancia adicional durante la preparacion. |
