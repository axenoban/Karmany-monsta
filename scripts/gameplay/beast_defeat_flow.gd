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


# Descarta de la mano la carta indicada (va al descarte del mazo). Es directo:
# no usa el mecanismo de descartes pendientes, que puede estar ocupado por
# otro efecto (p. ej. la derrota contra Aeterna).
static func discard_card(player: KarmanyPlayerState, resonance_id: StringName, deck: KarmanyResonanceDeck) -> bool:
	var card := player.resonance_hand.remove_card_by_id(resonance_id)
	if card == null:
		return false
	deck.discard_card(card)
	player.resonance_hand.clamp_pending_discard_to_hand()
	return true


# --- F48.3 · Dado de Riesgo contra Bestias -----------------------------------
# K-03/K-11/K-16/K-20/K-28 autorizan el dado (contrato F44.2); R-02 lo autoriza
# al jugarse («si tu Karmany no usa Dado de Riesgo, puedes lanzarlo»).

const RISK_KARMANY: Array[StringName] = [&"K-03", &"K-11", &"K-16", &"K-20", &"K-28"]
const K11_ID: StringName = &"K-11"
const K28_ID: StringName = &"K-28"


static func risk_available(player: KarmanyPlayerState, resonance_id: StringName) -> bool:
	if RISK_KARMANY.has(active_karmany_id(player)):
		return true
	if resonance_id == &"" or player == null:
		return false
	var card := player.resonance_hand.get_card_by_id(resonance_id)
	return card != null and card.tags.has("risk_authorization")


# F48.20 · K-18 Torkal: «Si pierdes contra Bestia, puedes descartar 1
# Resonancia en lugar de perder recursos básicos».
const K18_ID: StringName = &"K-18"


static func k18_available(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> bool:
	return active_karmany_id(player) == K18_ID and result != null and result.basic_resource_loss_pending > 0 and not player.get_resonance_hand().is_empty()


static func k18_replace_loss(player: KarmanyPlayerState, result: KarmanyBeastCombatResult, resonance_id: StringName, deck: KarmanyResonanceDeck) -> bool:
	if not k18_available(player, result) or not discard_card(player, resonance_id, deck):
		return false
	result.basic_resource_loss_pending = 0
	KarmanyCombatConsequenceResolver._remove_beast_consequence(result, result.basic_resource_loss_consequence_id)
	return true


static func risk_roll_of(result: KarmanyBeastCombatResult) -> int:
	return result.combat_result.risk_roll if result != null and result.combat_result != null else 0


# Marca en el resultado las consecuencias de Riesgo y de K-28 que requieren
# una elección. K-11 no requiere elección: lo aplica la sesión.
static func prepare_risk_consequences(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> void:
	if result == null or result.combat_result == null:
		return
	var pending := result.combat_result.pending_consequences
	result.risk_card_pending = 1 if pending.has(KarmanyCombatResolver.CONSEQUENCE_RISK_DISCARD_CARD) else 0
	result.risk_filter_pending = 1 if pending.has(KarmanyCombatResolver.CONSEQUENCE_RISK_FILTER_RESONANCE) else 0
	result.risk_reward_pending = KarmanyCombatConsequenceResolver.has_risk_win_reward(result.combat_result)
	result.k28_reward_pending = not result.from_pvp and active_karmany_id(player) == K28_ID and result.is_victory() and risk_roll_of(result) in [5, 6]


static func k11_applies(player: KarmanyPlayerState, result: KarmanyBeastCombatResult) -> bool:
	return active_karmany_id(player) == K11_ID and result.is_victory() and risk_roll_of(result) == 6


static func clear_risk_consequence(result: KarmanyBeastCombatResult, consequence: String) -> void:
	var index := result.combat_result.pending_consequences.find(consequence)
	if index >= 0:
		result.combat_result.pending_consequences.remove_at(index)


# Combinaciones legales de «2 recursos básicos» (orden indiferente).
static func resource_pairs() -> Array[Array]:
	var pairs: Array[Array] = []
	for i in range(BASIC_TYPES.size()):
		for j in range(i, BASIC_TYPES.size()):
			pairs.append([BASIC_TYPES[i], BASIC_TYPES[j]])
	return pairs


# IA: el +1 PL de Riesgo; K-28 toma el recurso que menos tiene.
static func ai_scarcest_resource(player: KarmanyPlayerState) -> int:
	var best: int = BASIC_TYPES[0]
	for resource_type in BASIC_TYPES:
		if player.get_resource(resource_type) < player.get_resource(best):
			best = resource_type
	return best


# --- F48.4 · Robar y elegir antes del combate (EQ-05, K-04) -------------------

const K04_ID: StringName = &"K-04"
const EQ05_ID: StringName = &"EQ-05"


static func eq05_usage_key(player: KarmanyPlayerState, round_number: int, scope: int) -> String:
	return KarmanyAbilityRuntimeService.round_usage_key(scope, player.player_id, EQ05_ID, round_number, "draw_2_keep_1_before_combat")


static func eq05_available(player: KarmanyPlayerState, round_number: int, scope: int) -> bool:
	return player != null and player.equipment_inventory.has_equipment_id(EQ05_ID) and KarmanyAbilityRuntimeService.is_round_usage_free(eq05_usage_key(player, round_number, scope))


static func mark_eq05(player: KarmanyPlayerState, round_number: int, scope: int) -> void:
	KarmanyAbilityRuntimeService.mark_round_usage(eq05_usage_key(player, round_number, scope))


# Roba y devuelve los IDs de las cartas que entraron en la mano. Se toman por
# posición (las robadas se añaden al final), así funciona también si el mazo
# tiene copias de una carta que ya estaba en la mano.
static func draw_tracked(player: KarmanyPlayerState, deck: KarmanyResonanceDeck, amount: int) -> Array[StringName]:
	var before := player.get_resonance_count()
	deck.draw_to_hand(player.resonance_hand, amount)
	var hand := player.get_resonance_hand()
	var drawn: Array[StringName] = []
	for index in range(before, hand.size()):
		if hand[index] != null:
			drawn.append(hand[index].resonance_id)
	return drawn


static func higher_power(player: KarmanyPlayerState, ids: Array[StringName], combat_only: bool = false) -> StringName:
	var best: StringName = &""
	var best_power := -999
	for resonance_id in ids:
		var card := player.resonance_hand.get_card_by_id(resonance_id)
		if card == null or (combat_only and not card.can_use_in(KarmanyResonanceUseContext.WINDOW_COMBAT)):
			continue
		if card.printed_power > best_power:
			best = resonance_id
			best_power = card.printed_power
	if best == &"" and not ids.is_empty():
		best = ids[0]
	return best


# --- F48.5 · PvP --------------------------------------------------------------

# En PvP autorizan los mismos Karmany salvo K-28 («solo contra Bestias»).
static func risk_available_pvp(player: KarmanyPlayerState, resonance_id: StringName) -> bool:
	var karmany := active_karmany_id(player)
	if karmany != K28_ID and RISK_KARMANY.has(karmany):
		return true
	if resonance_id == &"" or player == null:
		return false
	var card := player.resonance_hand.get_card_by_id(resonance_id)
	return card != null and card.tags.has("risk_authorization")


# Adapta un lado del PvP al formato de resultado que usa la secuencia de
# consecuencias (F48.2/F48.3). El retroceso del PvP ya lo aplicó el coordinador.
static func pvp_side_result(pvp: KarmanyPvpCombatResult, player_id: StringName, risk_roll: int, consequences: PackedStringArray) -> KarmanyBeastCombatResult:
	var result := KarmanyBeastCombatResult.new()
	result.status = KarmanyBeastCombatResult.Status.RESOLVED
	result.combat_result = KarmanyCombatResult.new()
	result.combat_result.status = KarmanyCombatResult.Status.RESOLVED
	result.combat_result.outcome = KarmanyCombatResult.Outcome.VICTORY if pvp.winner_player_id == player_id else KarmanyCombatResult.Outcome.DEFEAT
	result.combat_result.risk_roll = risk_roll
	result.combat_result.pending_consequences = consequences.duplicate()
	result.retreat_required = false
	result.from_pvp = true
	return result


# --- F48.8 · Disparadores de combate (EQ-02, EQ-08, R-07) ---------------------

const EQ02_ID: StringName = &"EQ-02"


# Disparadores de Equipo activos al jugar `resonance_id` en un combate:
# «resonance_played» (EQ-08) y, si es una Resonancia +0 y es la primera de la
# ronda con EQ-02, «first_zero_resonance_each_round» (consume el uso de la ronda).
static func combat_resonance_triggers(player: KarmanyPlayerState, resonance_id: StringName, round_number: int, scope: int) -> PackedStringArray:
	var triggers := PackedStringArray()
	if player == null or resonance_id == &"":
		return triggers
	var card := player.resonance_hand.get_card_by_id(resonance_id)
	if card == null:
		return triggers
	triggers.append("resonance_played")
	if card.printed_power == 0 and player.equipment_inventory.has_equipment_id(EQ02_ID):
		if KarmanyAbilityRuntimeService.mark_round_usage(KarmanyAbilityRuntimeService.round_usage_key(scope, player.player_id, EQ02_ID, round_number, "first_zero_resonance")):
			triggers.append("first_zero_resonance_each_round")
	return triggers


# R-07: si esta carta hizo igualar exactamente la Defensa, roba 1. Con una sola
# Resonancia por combate, igualar con aporte de Resonancia > 0 significa que
# sin ella no se alcanzaba la Defensa.
static func r07_exact_draw(player: KarmanyPlayerState, card: KarmanyResonanceData, combat: KarmanyCombatResult, deck: KarmanyResonanceDeck) -> bool:
	if card == null or card.resonance_id != &"R-07" or combat == null or not combat.is_resolved():
		return false
	if combat.total_power != combat.effective_defense or combat.resonance_power <= 0:
		return false
	return deck.draw_to_hand(player.resonance_hand, 1) == 1


# --- F48.9 · K-24 Aeterna Draconis (decisión del propietario: lectura A) ------
# «Una vez por partida, puedes repetir una carta de Resonancia usada en
# combate»: la Resonancia jugada en ese combate se repite y su aporte de Poder
# cuenta dos veces.

static func k24_usage_key(player: KarmanyPlayerState, scope: int) -> String:
	return KarmanyAbilityRuntimeService.round_usage_key(scope, player.player_id, &"K-24", 0, "repeat_resonance_once_per_match")


static func k24_available(player: KarmanyPlayerState, resonance_id: StringName, scope: int) -> bool:
	return resonance_id != &"" and active_karmany_id(player) == &"K-24" and KarmanyAbilityRuntimeService.is_round_usage_free(k24_usage_key(player, scope))


static func resonance_key_for(candidate: KarmanyAiActionCandidate) -> String:
	return "attacker_resonance_id" if candidate.action_type == KarmanyAiActionCandidate.ActionType.PVP else "resonance_id"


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
