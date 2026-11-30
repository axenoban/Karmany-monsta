class_name KarmanyBeastDefeatFlow
extends RefCounted

# F48.2 · Consecuencias de derrota contra Bestia compartidas por humano e IA.
# Solo calcula opciones legales y aplica elecciones ya tomadas; el orden de las
# decisiones lo conduce la sesión (IA automática o peticiones humanas).
#
# Canon aplicado (textos de los componentes):
# - B-01/B-07/B-15/B-22: «Descarta N recursos básicos de tu elección».
# - B-15: «... y 1 carta de la mano».
# - K-02: «Si pierdes contra una Bestia, evita el retroceso o reduce en 2
#   recursos básicos la pérdida de derrota».
# - K-26: «Una vez por ronda, cuando una Bestia o rival te obligue a descartar
#   una carta, puedes gastar 1 recurso básico para evitar ese descarte».

const K02_ID: StringName = &"K-02"
const K26_ID: StringName = &"K-26"
const K02_AVOID_RETREAT: StringName = &"avoid_retreat"
const K02_REDUCE_LOSS: StringName = &"reduce_loss"
const BASIC_TYPES: Array[int] = [
	KarmanyEffectData.ResourceType.MN,
	KarmanyEffectData.ResourceType.MR,
	KarmanyEffectData.ResourceType.EK,
]


static func active_karmany_id(player: KarmanyPlayerState) -> StringName:
	if player == null:
		return &""
	var active := player.get_active_karmany()
	if active == null or active.karmany_data == null:
		return &""
	return active.karmany_data.karmany_id


static func total_basic(player: KarmanyPlayerState) -> int:
	var total := 0
	for resource_type in BASIC_TYPES:
		total += player.get_resource(resource_type)
	return total


# K-02: opciones aplicables (vacío si no es el Karmany activo o nada aplica).
static func k02_options(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> Array[StringName]:
	var options: Array[StringName] = []
	if result == null or not result.is_defeat() or active_karmany_id(player) != K02_ID:
		return options
	if result.retreat_required:
		options.append(K02_AVOID_RETREAT)
	if result.basic_resource_loss_pending > 0:
		options.append(K02_REDUCE_LOSS)
	return options


static func apply_k02(result: KarmanyBeastCombatResult, option: StringName) -> bool:
	match option:
		K02_AVOID_RETREAT:
			if not result.retreat_required:
				return false
			result.retreat_required = false
			result.retreat_prevented_by = K02_ID
			return true
		K02_REDUCE_LOSS:
			if result.basic_resource_loss_pending <= 0:
				return false
			var reduction := mini(2, result.basic_resource_loss_pending)
			result.basic_resource_loss_pending -= reduction
			result.basic_resource_loss_reduction += reduction
			result.basic_resource_loss_mitigation_id = K02_ID
			return true
	return false


# Una pérdida mayor que los recursos disponibles se limita a lo que se tiene.
static func clamp_loss_to_available(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	result.basic_resource_loss_pending = mini(result.basic_resource_loss_pending, total_basic(player))


static func k26_usage_key(player: KarmanyPlayerState, round_number: int, match_scope_id: int) -> String:
	return KarmanyAbilityRuntimeService.round_usage_key(match_scope_id, player.player_id, K26_ID, round_number, "avoid_forced_card_discard")


static func k26_available(player: KarmanyPlayerState, round_number: int, match_scope_id: int) -> bool:
	if active_karmany_id(player) != K26_ID or total_basic(player) <= 0:
		return false
	return KarmanyAbilityRuntimeService.is_round_usage_free(k26_usage_key(player, round_number, match_scope_id))


static func pay_k26(player: KarmanyPlayerState, resource_type: int, round_number: int, match_scope_id: int) -> bool:
	if not BASIC_TYPES.has(resource_type) or player.get_resource(resource_type) <= 0:
		return false
	if not k26_available(player, round_number, match_scope_id):
		return false
	if not player.spend_resource(resource_type, 1):
		return false
	return KarmanyAbilityRuntimeService.mark_round_usage(k26_usage_key(player, round_number, match_scope_id))


# Descarta de la mano la carta indicada (va al descarte del mazo).
static func discard_card(player: KarmanyPlayerState, resonance_id: StringName, deck: KarmanyResonanceDeck) -> bool:
	if not player.resonance_hand.has_card_id(resonance_id):
		return false
	if not player.resonance_hand.request_discard(1):
		return false
	var ids: Array[StringName] = [resonance_id]
	return player.resonance_hand.resolve_pending_discard(ids, deck)


# --- Política IA determinista ------------------------------------------------

# Reducir la pérdida conserva recursos; si no hay pérdida, evitar el retroceso.
static func ai_k02(options: Array[StringName]) -> StringName:
	return K02_REDUCE_LOSS if options.has(K02_REDUCE_LOSS) else options[0]


# Descarta siempre del recurso más abundante (empate: MN, MR, EK).
static func ai_resources(player: KarmanyPlayerState, amount: int) -> Array[int]:
	var counts: Dictionary = {}
	for resource_type in BASIC_TYPES:
		counts[resource_type] = player.get_resource(resource_type)
	var result: Array[int] = []
	for _i in range(amount):
		var best := -1
		for resource_type in BASIC_TYPES:
			if int(counts[resource_type]) > 0 and (best < 0 or int(counts[resource_type]) > int(counts[best])):
				best = resource_type
		if best < 0:
			break
		counts[best] = int(counts[best]) - 1
		result.append(best)
	return result


# K-26: paga con el recurso más abundante si le quedan al menos 2 básicos.
static func ai_k26_payment(player: KarmanyPlayerState) -> int:
	if total_basic(player) < 2:
		return -1
	var picks := ai_resources(player, 1)
	return picks[0] if not picks.is_empty() else -1
