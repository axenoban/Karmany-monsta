class_name KarmanyTileClauseCatalog
extends RefCounted

# F48.12 · Cláusulas «Al explorar» y «Entrada» de las losetas jugables,
# transcritas de su texto canónico (on_explore_text / entry_bonus_text). Se
# usan solo cuando el Resource no las trae estructuradas (entry_effects /
# on_explore_effects), para no duplicar efectos. Cada opción:
#   label · gain {tipo: n} · spend {tipo: n} · draw n · discard n
#   buff {min_tier, amount} (+Poder en la próxima Bestia de ese nivel o más este turno)
# F48.13 (tanda 2), opciones especiales que resuelve la sesión:
#   reveal {tier} + victory {gain|draw|discard}: revela una Bestia y combátela
#   equip_pick n: mira n cartas de Equipo; 1 sustituye a una visible (N1-02)
#   equip_swap n: roba n y cámbiala por una visible (N2-05, decisión propietario)
#   equip_peek n: mira la primera; arriba o abajo
#   craft: craftea 1 Equipo básico pagando su costo (sin gastar acción)
#   fa_tile: 1 FA con el límite de la Cueva (1 por jugador y ronda)
# F48.14 (tanda 3):
#   book: mejora tu Libro pagando su costo normal
#   equip_renew: descarta 1 carta visible del mercado y repón
#   min_hand n: requiere n Resonancias en mano (p. ej. FA descartando 2)
#   round_limit id / turn_limit id: 1 vez por jugador y ronda / turno
#   move: muévete 1 loseta revelada adyacente (sin gastar otra acción)
#   peek nivel: mira 1 loseta oculta adyacente de ese nivel (-1: cualquiera); privado
# F48.15: karmany_pick n (mira n Karmany del nivel de la loseta, 1 queda visible
#   aquí, el otro al fondo) · karmany_peek (primera carta: arriba o abajo) ·
#   guided_bond (vínculo guiado: mira 2 y elige 1, o usa el visible, e intenta
#   vincular de inmediato; 1 vez por turno)
# F48.16: duel (Duelo contra un jugador en tu loseta o adyacente, sin gastar
#   otra acción) · peek_optional (el robo vale aunque no haya loseta que mirar)
#   · pvp_entry (+1 Poder en tu próximo PvP este turno; sin rival legal, roba 1
#   y descarta 1). N3-01: el Duelo perdido aplica el retroceso normal (decisión:
#   sin retroceso extra, para no castigar de más).
# LATER: «Uso posterior» de losetas sin later_use_effects (perfil clause).

const MN := KarmanyEffectData.ResourceType.MN
const MR := KarmanyEffectData.ResourceType.MR
const EK := KarmanyEffectData.ResourceType.EK
const FA := KarmanyEffectData.ResourceType.FA

const BASIC := 0
const MEDIUM := 1
const COMPLEX := 2
const ANY_LEVEL := -1
const N2_LEVEL := 2  # KarmanyTileData.TileLevel.N2
const N3_LEVEL := 3  # KarmanyTileData.TileLevel.N3

const EXPLORE: Dictionary = {
	"N1-05": [{"label": "Revelar 1 Bestia Básica y combatirla", "reveal": BASIC}, {"label": "Recolectar 2 MN", "gain": {MN: 2}}],
	"N1-07": [{"label": "Revelar 1 Bestia Básica y combatirla", "reveal": BASIC}, {"label": "Recolectar 2 MR", "gain": {MR: 2}}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N1-14": [{"label": "Revelar 1 Bestia Básica y combatirla", "reveal": BASIC}, {"label": "Recolectar 2 MN", "gain": {MN: 2}}],
	"N1-15": [{"label": "Craftear 1 Equipo básico", "craft": true}, {"label": "Recolectar 2 MN", "gain": {MN: 2}}],
	"N1-17": [{"label": "Revelar 1 Bestia Básica y combatirla", "reveal": BASIC}, {"label": "Mirar 1 loseta Nivel 2 adyacente", "peek": N2_LEVEL}],
	"N1-09": [{"label": "Moverte 1 loseta revelada adyacente", "move": 1}, {"label": "Mirar 1 loseta Nivel 2 adyacente", "peek": N2_LEVEL}],
	"N1-12": [{"label": "Moverte 1 loseta revelada adyacente", "move": 1}, {"label": "Mirar 1 loseta Nivel 2 adyacente", "peek": N2_LEVEL}],
	"N2-10": [{"label": "Moverte 1 loseta revelada adyacente", "move": 1}, {"label": "Mirar 1 loseta Nivel 3 adyacente", "peek": N3_LEVEL}],
	"N1-08": [{"label": "Mirar 2 Karmany N1 y dejar 1 visible aquí", "karmany_pick": 2}, {"label": "Mirar 1 loseta Nivel 2 adyacente", "peek": N2_LEVEL}],
	"N1-13": [{"label": "Mirar 2 Karmany N1 y dejar 1 visible aquí", "karmany_pick": 2}, {"label": "Recolectar 2 MN", "gain": {MN: 2}}],
	"N2-02": [{"label": "Mirar 2 Karmany N2 y dejar 1 visible aquí", "karmany_pick": 2}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N2-06": [{"label": "Mirar 2 Karmany N2 y dejar 1 visible aquí", "karmany_pick": 2}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N2-08": [{"label": "Mirar 2 Karmany N2 y dejar 1 visible aquí", "karmany_pick": 2}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N3-05": [{"label": "Mirar 2 Karmany N3 y dejar 1 visible aquí", "karmany_pick": 2}],
	"N2-04": [{"label": "Robar 1 Resonancia y mirar 1 loseta N3 adyacente", "draw": 1, "peek": N3_LEVEL, "peek_optional": true}, {"label": "Iniciar Duelo contra un jugador en tu loseta o adyacente", "duel": true}],
	"N3-01": [{"label": "Iniciar Duelo contra un jugador en tu loseta o adyacente", "duel": true}, {"label": "Robar 3 Resonancias, conservar 2 y descartar 1", "draw": 3, "discard": 1}],
	"N2-09": [{"label": "Mirar 2 Equipos y dejar 1 en el mercado", "equip_pick": 2}, {"label": "Craftear 1 Equipo básico", "craft": true, "turn_limit": "N2-09"}],
	"N2-12": [{"label": "Recolectar 2 EK", "gain": {EK: 2}}, {"label": "Mejorar tu Libro pagando su costo", "book": true}],
	"N3-04": [{"label": "Robar 3 Resonancias, conservar 2 y descartar 1", "draw": 3, "discard": 1}],
	# N3-02 Forja Antigua (reglamento v0.74): «roba 3 cartas de Equipo y elige 1
	# para mercado» usa la misma resolución que N1-02 (sustituye a una visible).
	"N3-02": [{"label": "Craftear 1 Equipo Avanzado o Ancestral", "craft": "advanced", "turn_limit": "N3-02"}, {"label": "Mirar 3 Equipos y dejar 1 en el mercado", "equip_pick": 3}],
	"N3-06": [{"label": "Revelar 1 Bestia Compleja y combatirla", "reveal": COMPLEX}, {"label": "Recolectar 1 FA descartando 2 cartas", "min_hand": 2, "discard": 2, "gain": {FA: 1}, "round_limit": "N3-06"}],
	"N1-02": [{"label": "Recolectar 2 MR", "gain": {MR: 2}}, {"label": "Mirar 2 Equipos y dejar 1 en el mercado", "equip_pick": 2}],
	"N1-04": [{"label": "Craftear 1 Equipo básico", "craft": true}, {"label": "Recolectar 2 MN", "gain": {MN: 2}}],
	"N2-01": [{"label": "Revelar 1 Bestia Media y combatirla", "reveal": MEDIUM}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N2-03": [{"label": "Revelar 1 Bestia Media y combatirla (si ganas: roba 2 y conserva 1)", "reveal": MEDIUM, "victory": {"draw": 2, "discard": 1}}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N2-05": [{"label": "Recolectar 2 MR y cambiar 1 Equipo del mercado", "gain": {MR: 2}, "equip_swap": 1}, {"label": "Craftear 1 Equipo básico", "craft": true}],
	"N2-07": [{"label": "Revelar 1 Bestia Media y combatirla", "reveal": MEDIUM}, {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}],
	"N2-11": [{"label": "Revelar 1 Bestia Media y combatirla", "reveal": MEDIUM}, {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}],
	"N3-03": [{"label": "Revelar 1 Bestia Compleja y combatirla (si ganas: +1 FA)", "reveal": COMPLEX, "victory": {"gain": {FA: 1}}}, {"label": "Recolectar 1 FA", "fa_tile": true}, {"label": "Recolectar 2 MR, robar 2 Resonancias y descartar 1", "gain": {MR: 2}, "draw": 2, "discard": 1}],
	"N1-01": [{"label": "Recolectar 2 MN", "gain": {MN: 2}}, {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}],
	"N1-03": [{"label": "Recolectar 2 EK", "gain": {EK: 2}}, {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}],
	"N1-06": [{"label": "Robar 3 Resonancias y descartar 1", "draw": 3, "discard": 1}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N1-10": [{"label": "Recolectar 2 EK", "gain": {EK: 2}}, {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}],
	"N1-11": [{"label": "Recolectar 2 MR", "gain": {MR: 2}}, {"label": "Cambiar 2 MN por 2 MR", "spend": {MN: 2}, "gain": {MR: 2}}],
	"N1-16": [{"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N1-18": [{"label": "Recolectar 2 MN", "gain": {MN: 2}}, {"label": "Recolectar 2 MR", "gain": {MR: 2}}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
}

const ENTRY: Dictionary = {
	"N1-05": [{"label": "+1 Poder contra tu próxima Bestia este turno", "buff": {"min_tier": 0, "amount": 1}}],
	"N1-07": [{"label": "Obtener 1 MR", "gain": {MR: 1}}, {"label": "Obtener 1 EK", "gain": {EK: 1}}],
	"N1-14": [{"label": "+1 Poder contra tu próxima Bestia este turno", "buff": {"min_tier": 0, "amount": 1}}],
	"N1-15": [{"label": "Mirar 1 Equipo del mazo", "equip_peek": 1}],
	"N1-17": [{"label": "Mirar 1 loseta oculta adyacente", "peek": ANY_LEVEL}],
	"N1-09": [{"label": "Mirar 1 loseta oculta adyacente", "peek": ANY_LEVEL}],
	"N1-12": [{"label": "Mirar 1 loseta oculta adyacente", "peek": ANY_LEVEL}],
	"N2-10": [{"label": "Mirar 1 loseta N3 oculta adyacente", "peek": N3_LEVEL}],
	"N2-09": [{"label": "Mirar 1 Equipo del mazo", "equip_peek": 1}],
	"N3-02": [{"label": "Mirar 1 Equipo del mazo", "equip_peek": 1}],
	"N2-04": [{"label": "+1 Poder en tu próximo PvP este turno (sin rival: roba 1 y descarta 1)", "pvp_entry": true}],
	"N3-01": [{"label": "Robar 1 Resonancia y descartar 1", "draw": 1, "discard": 1}],
	"N1-08": [{"label": "Mirar la primera carta de Karmany N1", "karmany_peek": 1}],
	"N1-13": [{"label": "Mirar la primera carta de Karmany N1", "karmany_peek": 1}],
	"N2-02": [{"label": "Mirar la primera carta de Karmany N2", "karmany_peek": 1}],
	"N2-06": [{"label": "Mirar la primera carta de Karmany N2", "karmany_peek": 1}],
	"N2-08": [{"label": "Mirar la primera carta de Karmany N2", "karmany_peek": 1}],
	"N3-05": [{"label": "Mirar la primera carta de Karmany N3", "karmany_peek": 1}],
	"N2-12": [{"label": "Obtener 1 EK", "gain": {EK: 1}}],
	"N3-04": [{"label": "Robar 1 Resonancia y descartar 1", "draw": 1, "discard": 1}],
	"N3-06": [{"label": "+1 Poder contra tu próxima Bestia Compleja, Jefe o Legendaria este turno", "buff": {"min_tier": 2, "amount": 1}}],
	# L-01: si no usaste Sintonizar, la Entrada la reemplaza (gratis); si no, roba 1 y descarta 1.
	"L-01": [{"label": "Entrada del Santuario", "sanctuary_entry": true}],
	"N1-04": [{"label": "Mirar 1 Equipo del mazo", "equip_peek": 1}],
	"N2-05": [{"label": "Mirar 1 Equipo del mazo", "equip_peek": 1}],
	"I-04": [{"label": "Obtener 1 MN", "gain": {MN: 1}}, {"label": "Obtener 1 EK", "gain": {EK: 1}}],
	"N1-06": [{"label": "Robar 1 Resonancia y descartar 1", "draw": 1, "discard": 1}],
	"N1-10": [{"label": "Robar 1 Resonancia y descartar 1", "draw": 1, "discard": 1}],
	"N1-11": [{"label": "Obtener 1 MR", "gain": {MR: 1}}],
	"N1-16": [{"label": "Robar 1 Resonancia y descartar 1", "draw": 1, "discard": 1}],
	"N1-18": [{"label": "Obtener 1 MN", "gain": {MN: 1}}, {"label": "Obtener 1 MR", "gain": {MR: 1}}, {"label": "Obtener 1 EK", "gain": {EK: 1}}],
	"N2-01": [{"label": "+1 Poder contra tu próxima Bestia Media o superior este turno", "buff": {"min_tier": 1, "amount": 1}}],
	"N2-03": [{"label": "Robar 1 Resonancia y descartar 1", "draw": 1, "discard": 1}],
	"N2-07": [{"label": "+1 Poder contra tu próxima Bestia Media o superior este turno", "buff": {"min_tier": 1, "amount": 1}}],
	"N2-11": [{"label": "+1 Poder contra tu próxima Bestia Media o superior este turno", "buff": {"min_tier": 1, "amount": 1}}],
	"N3-03": [{"label": "+1 Poder contra tu próxima Bestia Compleja, Jefe o Legendaria este turno", "buff": {"min_tier": 2, "amount": 1}}],
}


const LATER: Dictionary = {
	"N1-05": [{"label": "Enfrentar 1 Bestia Básica", "reveal": BASIC}, {"label": "Moverte 1 loseta revelada adyacente", "move": 1}],
	"N1-09": [{"label": "Moverte 1 loseta revelada adyacente", "move": 1}, {"label": "Mirar 1 loseta oculta adyacente", "peek": ANY_LEVEL}],
	"N1-12": [{"label": "Moverte 1 loseta revelada adyacente", "move": 1}, {"label": "Mirar 1 loseta oculta adyacente", "peek": ANY_LEVEL}],
	"N2-10": [{"label": "Moverte 1 loseta revelada adyacente", "move": 1}, {"label": "Mirar 1 loseta oculta adyacente", "peek": ANY_LEVEL}],
	"N1-07": [{"label": "Enfrentar 1 Bestia Básica", "reveal": BASIC}, {"label": "Recolectar 2 MR", "gain": {MR: 2}}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N1-14": [{"label": "Enfrentar 1 Bestia Básica", "reveal": BASIC}, {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}],
	"N1-15": [{"label": "Craftear 1 Equipo básico", "craft": true}, {"label": "Recolectar 2 MN", "gain": {MN: 2}}],
	"N1-17": [{"label": "Enfrentar 1 Bestia Básica", "reveal": BASIC}, {"label": "Recolectar 2 MR", "gain": {MR: 2}}],
	"N1-08": [{"label": "Vínculo guiado N1", "guided_bond": true, "turn_limit": "guided"}],
	"N1-13": [{"label": "Vínculo guiado N1", "guided_bond": true, "turn_limit": "guided"}, {"label": "Recolectar 2 MN", "gain": {MN: 2}}],
	"N2-02": [{"label": "Vínculo guiado N2", "guided_bond": true, "turn_limit": "guided"}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N2-06": [{"label": "Vínculo guiado N2", "guided_bond": true, "turn_limit": "guided"}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N2-08": [{"label": "Vínculo guiado N2", "guided_bond": true, "turn_limit": "guided"}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N3-05": [{"label": "Vínculo guiado N3", "guided_bond": true, "turn_limit": "guided"}],
	"N2-04": [{"label": "Mirar 1 loseta oculta adyacente", "peek": ANY_LEVEL}, {"label": "Iniciar Duelo contra un jugador en tu loseta o adyacente", "duel": true}],
	"N3-01": [{"label": "Iniciar Duelo contra un jugador en tu loseta o adyacente", "duel": true}, {"label": "Robar 2 Resonancias, conservar 1 y descartar 1", "draw": 2, "discard": 1}],
	"N2-09": [{"label": "Craftear 1 Equipo básico", "craft": true, "turn_limit": "N2-09"}, {"label": "Renovar 1 carta del mercado de Equipo", "equip_renew": true}],
	"N2-12": [{"label": "Recolectar 2 EK", "gain": {EK: 2}}, {"label": "Mejorar tu Libro pagando su costo", "book": true}],
	"N3-04": [{"label": "Robar 2 Resonancias, conservar 1 y descartar 1", "draw": 2, "discard": 1}],
	"N3-06": [{"label": "Enfrentar 1 Bestia Compleja", "reveal": COMPLEX}, {"label": "Recolectar 1 FA descartando 2 cartas", "min_hand": 2, "discard": 2, "gain": {FA: 1}, "round_limit": "N3-06"}],
}


static func options_for(tile_id: String, clause: String) -> Array:
	var table: Dictionary = EXPLORE if clause == "explore" else (LATER if clause == "later" else ENTRY)
	return (table.get(tile_id, []) as Array).duplicate(true)


static func has_clause(tile_id: String, clause: String) -> bool:
	return not options_for(tile_id, clause).is_empty()


static func is_special(option: Dictionary) -> bool:
	return option.has("reveal") or option.has("equip_pick") or option.has("equip_swap") or option.has("equip_peek") or option.has("craft") or option.has("fa_tile") or option.has("sanctuary_entry") or option.has("book") or option.has("equip_renew") or option.has("move") or option.has("peek") or option.has("karmany_pick") or option.has("karmany_peek") or option.has("guided_bond") or option.has("duel") or option.has("pvp_entry") or option.has("beast_peek") or option.has("pick_basic") or option.has("use_or_skip") or option.has("saira_move") or option.has("kael_reward") or option.has("bond_attempt") or option.has("r22_peek") or option.has("k26_window") or option.has("karmany_slot") or option.has("lignar_convert")


static func is_legal(player: KarmanyPlayerState, option: Dictionary) -> bool:
	if player.get_resonance_count() < int(option.get("min_hand", 0)):
		return false
	var spend: Dictionary = option.get("spend", {})
	for resource_type in spend.keys():
		if player.get_resource(int(resource_type)) < int(spend[resource_type]):
			return false
	return true


static func legal_options(player: KarmanyPlayerState, tile_id: String, clause: String) -> Array:
	var result: Array = []
	for option in options_for(tile_id, clause):
		if is_legal(player, option):
			result.append(option)
	return result


# Aplica gastos, ganancias y robo; el descarte queda pendiente en la mano para
# que el jugador (o la IA) elija qué carta descarta. Devuelve false si no es legal.
static func apply(player: KarmanyPlayerState, option: Dictionary, deck: KarmanyResonanceDeck) -> bool:
	if not is_legal(player, option):
		return false
	var spend: Dictionary = option.get("spend", {})
	for resource_type in spend.keys():
		player.spend_resource(int(resource_type), int(spend[resource_type]))
	var gain: Dictionary = option.get("gain", {})
	for resource_type in gain.keys():
		player.gain_resource(int(resource_type), int(gain[resource_type]))
	if int(option.get("draw", 0)) > 0:
		deck.draw_to_hand(player.resonance_hand, int(option.draw))
	var discard := mini(int(option.get("discard", 0)), player.get_resonance_count())
	if discard > 0:
		player.resonance_hand.request_discard(discard)
	return true


# IA: revela y combate si puede; si tiene pocas Resonancias, prefiere robar;
# si no, la primera opción.
static func ai_pick(player: KarmanyPlayerState, options: Array) -> Dictionary:
	if options.is_empty():
		return {}
	for option in options:
		if option.has("reveal"):
			return option
	if player.get_resonance_count() < 3:
		for option in options:
			if int(option.get("draw", 0)) > 0:
				return option
	return options[0]
