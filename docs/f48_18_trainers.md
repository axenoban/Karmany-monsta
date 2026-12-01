# F48.18 · Los 8 Entrenadores (reglamento v0.74, sección 16.1)

Rama `feature/f48-canonical-coverage`. Validado internamente; pendiente de «prueba correcta».

## Preparación
La IA la resuelve al empezar su primer turno. El humano la recibe justo después de su primera acción del primer turno: así la partida siempre empieza con su decisión de acción (router, relevo online, pruebas).

- **Alderion y Saira:** miran 1 loseta N1 adyacente. Es privado: elección «Has visto…» y marca 👁.
- **Lyra:** primera carta de Karmany N1, arriba o al fondo.
- **Nara:** primera carta de Equipo, arriba o al fondo.
- **Kael:** primera Bestia Básica, arriba o al fondo.
- **Maelis:** roba 1 y descarta 1. El humano elige la carta; la IA descarta la de menos Poder.
- **Dorian y Oryn:** +1 Resonancia (ya existía).

## Pasivas
- **Alderion:**
  - mira 1 loseta oculta adyacente al empezar su turno (en la primera ronda ya lo hace la preparación);
  - si revela una loseta que miró, 1 recurso básico a elección;
  - en la primera loseta Nivel 2+ de la ronda, 1 recurso o robar 1.
- **Lyra:**
  - primer intento de vínculo pagando de la ronda: -1 recurso común (nunca FA);
  - primer vínculo de la partida: roba 2 y descarta 1.
- **Dorian:** al ganar un PvP, roba 2 y descarta 1.
- **Nara:** primer crafteo de la ronda, -1 recurso común (nunca FA). Vale para cualquier crafteo: loseta, Interactuar o su activa.
- **Maelis:** la primera Resonancia +0 jugada en la ronda roba 1.
- **Kael:** en su primer combate contra Bestia de la ronda, +2 (Media o superior, incluida Aeterna) o +1 (Básica), si no ha iniciado PvP esa ronda.
- **Saira:**
  - primera loseta revelada nueva para ella en la ronda: 1 recurso, o +1 Poder en su próximo combate esta ronda;
  - primer nivel nuevo de la partida: robar 1 o 1 recurso.
- **Oryn:** primer Dado de Riesgo de la ronda. Con 3-4 roba 1; con 5-6 y victoria, +1 PL (máximo 2 por partida).

## Activas (1 vez por ronda)
- **Alderion:** tras explorar, roba 2 y descarta 1 (opcional).
- **Lyra:** tras Llamar Karmany, intentar vincular al elegido en la misma acción: pagar, combatir o no intentarlo.
- **Dorian:**
  - desde la ronda 2, PvP contra un rival en su loseta o adyacente con igual o más PL, aunque la loseta no lo habilite;
  - +3 Poder en su primer PvP de la ronda como atacante.
- **Nara:** crea 1 Equipo Básico visible desde cualquier loseta revelada (Avanzado si está en N2/N3), por 1 acción.
- **Maelis:** una +0 jugada en combate gana +4.
- **Kael:** tras derrotar una Bestia, +2 del recurso de su recompensa, o mirar la primera carta del mazo de ese nivel.
- **Saira:** tras moverse, mirar una loseta N2/N3 oculta adyacente o moverse 1 loseta revelada más.
- **Oryn:** un Karmany no Salvaje puede lanzar Riesgo contra Bestia o en PvP, y un 1 o 2 cuenta como 3.

## Adaptaciones (pendientes de confirmación del propietario)
- **Lyra (pasiva):** solo se aplica la rama «reduce el costo en 1 recurso común». La alternativa «mira 1 Karmany adicional» no se ofrece.
- **Alderion (pasiva):** «mira 1 loseta adicional del mismo nivel antes de elegir» se hace al empezar su turno, con cualquier loseta oculta adyacente.
- **Oryn (activa):** no se aplica contra Aeterna, porque el resolutor de Aeterna solo acepta Riesgo del Karmany o de una Resonancia.
- **Dorian:** el +3 solo cuenta en el primer PvP de la ronda en que él ataca.

## Correcciones encontradas
- **Router:** la elección «lanzar Dado de Instinto» aceptaba cualquier identificador de opción. Lo detectó `m1_authority_clients_test` (una opción falsa cambiaba el estado). Ahora solo acepta `roll_instinct`.
- **Cierre de turno tras combate:** no comprobaba si quedaba una elección de loseta o Entrenador abierta. Lo detectó `m1_match_record_test` (la activa de Kael quedaba huérfana).
- **Cola de etapas:** las elecciones de Entrenador del humano se encolan al ejecutar la acción y se abren tras las del combate o al final de la acción. Una elección rechazada no mueve la cola.

## Infraestructura
- **Cola de etapas:** varias elecciones pueden coincidir (cláusula de loseta, pasiva y activa tras explorar). Se abren una detrás de otra, también cuando termina el flujo posterior a un combate.
- **Modo automático** (relevo y pruebas antiguas): resuelve con la política de la IA cualquier elección humana que quede abierta.
- **Mazo de Bestias:** puede mirar su primera carta y mandarla al fondo.

## Cobertura
Entrenadores 8 FULLY. Global: **108 FULLY · 86 PARTIAL · 11 DATA_ONLY**.

## Pruebas
- `f48_18_trainers_test`: las 8 preparaciones y las pasivas y activas por el camino real o con unidades de sesión.
- e2e de 80 partidas: 80 registros restaurados idénticos.
- Pruebas antiguas actualizadas por esta decisión:
  - `phase_44_7`: 8 FULLY; el camino automático de Maelis se valida con un jugador IA;
  - `phase_44_8`: conteos globales.
