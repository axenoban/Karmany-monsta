class_name KarmanyTileClauseCatalog
extends RefCounted

# F48.12 · Cláusulas «Al explorar» y «Entrada» de las losetas jugables,
# transcritas de su texto canónico (on_explore_text / entry_bonus_text). Se
# usan solo cuando el Resource no las trae estructuradas (entry_effects /
# on_explore_effects), para no duplicar efectos. Cada opción:
#   label · gain {tipo: n} · spend {tipo: n} · draw n · discard n
#   buff {min_tier, amount} (+Poder en la próxima Bestia de ese nivel o más este turno)
# Opciones con «special» (revelar Bestia, mirar Equipo, craftear) se añaden en
# la tanda 2; mientras tanto esas losetas no se certifican.

const MN := KarmanyEffectData.ResourceType.MN
const MR := KarmanyEffectData.ResourceType.MR
const EK := KarmanyEffectData.ResourceType.EK
const FA := KarmanyEffectData.ResourceType.FA

const EXPLORE: Dictionary = {
	"N1-01": [{"label": "Recolectar 2 MN", "gain": {MN: 2}}, {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}],
	"N1-03": [{"label": "Recolectar 2 EK", "gain": {EK: 2}}, {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}],
	"N1-06": [{"label": "Robar 3 Resonancias y descartar 1", "draw": 3, "discard": 1}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N1-10": [{"label": "Recolectar 2 EK", "gain": {EK: 2}}, {"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}],
	"N1-11": [{"label": "Recolectar 2 MR", "gain": {MR: 2}}, {"label": "Cambiar 2 MN por 2 MR", "spend": {MN: 2}, "gain": {MR: 2}}],
	"N1-16": [{"label": "Robar 2 Resonancias y descartar 1", "draw": 2, "discard": 1}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
	"N1-18": [{"label": "Recolectar 2 MN", "gain": {MN: 2}}, {"label": "Recolectar 2 MR", "gain": {MR: 2}}, {"label": "Recolectar 2 EK", "gain": {EK: 2}}],
}

const ENTRY: Dictionary = {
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


# IA: si tiene pocas Resonancias, prefiere robar; si no, el primer recurso.
static func ai_pick(player: KarmanyPlayerState, options: Array) -> Dictionary:
	if options.is_empty():
		return {}
	if player.get_resonance_count() < 3:
		for option in options:
			if int(option.get("draw", 0)) > 0:
				return option
	return options[0]
