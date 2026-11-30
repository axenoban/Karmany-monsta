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

const MN := KarmanyEffectData.ResourceType.MN
const MR := KarmanyEffectData.ResourceType.MR
const EK := KarmanyEffectData.ResourceType.EK
const FA := KarmanyEffectData.ResourceType.FA

const BASIC := 0
const MEDIUM := 1
const COMPLEX := 2

const EXPLORE: Dictionary = {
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


static func options_for(tile_id: String, clause: String) -> Array:
	var table: Dictionary = EXPLORE if clause == "explore" else ENTRY
	return (table.get(tile_id, []) as Array).duplicate(true)


static func has_clause(tile_id: String, clause: String) -> bool:
	return not options_for(tile_id, clause).is_empty()


static func is_special(option: Dictionary) -> bool:
	return option.has("reveal") or option.has("equip_pick") or option.has("equip_swap") or option.has("equip_peek") or option.has("craft") or option.has("fa_tile") or option.has("sanctuary_entry")


static func is_legal(player: KarmanyPlayerState, option: Dictionary) -> bool:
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
