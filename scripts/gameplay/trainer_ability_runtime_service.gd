class_name KarmanyTrainerAbilityRuntimeService
extends RefCounted


const STATUS_FULLY: StringName = &"FULLY_EXECUTABLE"
const STATUS_PARTIAL: StringName = &"PARTIAL"
const STATUS_DATA_ONLY: StringName = &"DATA_ONLY"
const STATUS_PENDING: StringName = &"PENDING"

# F44.7: contrato runtime por Entrenador sobre los Resources v0.74 reales.
# Cada passive_id/active_id/setup_bonus_id debe aparecer exactamente en una de
# estas categorias: implemented, partial o excluded. Asi ninguna regla textual
# puede parecer ejecutable por accidente.
const CONTRACTS: Dictionary = {
	&"alderion": {
		"status": STATUS_FULLY,
		"implemented": ["alderion_exploration_passive", "alderion_resonance_after_explore", "alderion_setup_peek"],
		"partial": [],
		"excluded": [],
		"reason": "F48.18: Pasiva: mira 1 loseta oculta al empezar cada turno (la primera ronda, por la preparación), recurso al revelar la mirada y elección en la primera N2+ de la ronda. Activa: tras explorar, roba 2 y descarta 1 (opcional). Preparación: mira 1 loseta N1 adyacente."
	},
	&"lyra": {
		"status": STATUS_FULLY,
		"implemented": ["lyra_bond_passive", "lyra_call_and_bond", "lyra_setup_karmany_peek"],
		"partial": [],
		"excluded": [],
		"reason": "F48.18: Pasiva: primer intento de vínculo pagando de la ronda, -1 recurso común (adaptación: la alternativa «mirar 1 Karmany adicional» no se ofrece); primer vínculo de la partida roba 2 y descarta 1. Activa: tras Llamar, intentar vincular en la misma acción. Preparación: primera carta de Karmany N1 arriba o al fondo."
	},
	&"dorian": {
		"status": STATUS_FULLY,
		"implemented": ["dorian_pvp_win_draw", "dorian_catchup_pvp", "dorian_setup_resonance"],
		"partial": [],
		"excluded": [],
		"reason": "F48.18: Pasiva: al ganar un PvP roba 2 y descarta 1. Activa: desde la ronda 2, PvP contra un rival en tu loseta o adyacente con igual o más PL; +3 Poder en tu primer PvP de la ronda. Preparación: +1 Resonancia."
	},
	&"nara": {
		"status": STATUS_FULLY,
		"implemented": ["nara_craft_discount", "nara_remote_craft", "nara_setup_equipment_peek"],
		"partial": [],
		"excluded": [],
		"reason": "F48.18: Pasiva: primer crafteo de la ronda, -1 recurso común (nunca FA). Activa: 1 vez por ronda crea 1 Básico visible desde cualquier loseta revelada (Avanzado en N2/N3), por 1 acción. Preparación: primera carta de Equipo arriba o al fondo."
	},
	&"maelis": {
		"status": STATUS_FULLY,
		"implemented": ["maelis_zero_draw", "maelis_zero_to_four", "maelis_setup_filter"],
		"partial": [],
		"excluded": [],
		"reason": "F48.18: Pasiva: la primera +0 jugada en la ronda roba 1. Activa: 1 vez por ronda una +0 en combate gana +4. Preparación: roba 1 y descarta 1 (el humano elige al empezar su primer turno)."
	},
	&"kael": {
		"status": STATUS_FULLY,
		"implemented": ["kael_beast_power", "kael_beast_reward_choice", "kael_setup_beast_peek"],
		"partial": [],
		"excluded": [],
		"reason": "F48.18: Pasiva: primer combate contra Bestia de la ronda +2 (Media+) o +1 (Básica) si no iniciaste PvP. Activa: tras derrotar una Bestia, +2 del recurso de la recompensa o mirar la primera carta de su mazo. Preparación: primera Bestia Básica arriba o al fondo."
	},
	&"saira": {
		"status": STATUS_FULLY,
		"implemented": ["saira_new_tile_bonus", "saira_move_followup", "saira_setup_peek"],
		"partial": [],
		"excluded": [],
		"reason": "F48.18: Pasiva: primera loseta revelada nueva de la ronda (recurso o +1 Poder en el próximo combate) y primer nivel nuevo de la partida (roba 1 o recurso). Activa: tras moverte, mira una N2/N3 oculta o muévete 1 más. Preparación: mira 1 loseta N1 adyacente."
	},
	&"oryn": {
		"status": STATUS_FULLY,
		"implemented": ["oryn_risk_passive", "oryn_risk_authorization", "oryn_setup_resonance"],
		"partial": [],
		"excluded": [],
		"reason": "F48.18: Pasiva: primer Riesgo de la ronda, 3-4 roba 1; 5-6 y victoria +1 PL (máx. 2 por partida). Activa: 1 vez por ronda un Karmany no Salvaje lanza Riesgo contra Bestia o en PvP y el 1-2 cuenta como 3 (no aplica a Aeterna). Preparación: +1 Resonancia."
	},
}


static func has_contract(trainer_id: StringName) -> bool:
	return CONTRACTS.has(trainer_id)


static func get_contract(trainer_id: StringName) -> Dictionary:
	var value: Variant = CONTRACTS.get(trainer_id, {})
	return value.duplicate(true) if value is Dictionary else {}


static func get_status(trainer_id: StringName) -> StringName:
	var contract := get_contract(trainer_id)
	return StringName(contract.get("status", STATUS_PENDING))


static func get_contract_counts() -> Dictionary:
	var result := {
		STATUS_FULLY: 0,
		STATUS_PARTIAL: 0,
		STATUS_DATA_ONLY: 0,
		STATUS_PENDING: 0,
	}
	for trainer_id in CONTRACTS.keys():
		var status := get_status(StringName(trainer_id))
		result[status] = int(result.get(status, 0)) + 1
	return result


static func get_implemented_clauses(trainer_id: StringName) -> Array:
	return _get_clause_array(trainer_id, "implemented")


static func get_partial_clauses(trainer_id: StringName) -> Array:
	return _get_clause_array(trainer_id, "partial")


static func get_excluded_clauses(trainer_id: StringName) -> Array:
	return _get_clause_array(trainer_id, "excluded")


static func get_clause_coverage(trainer_id: StringName, clause_id: StringName) -> StringName:
	var text := String(clause_id)
	if get_implemented_clauses(trainer_id).has(text):
		return &"implemented"
	if get_partial_clauses(trainer_id).has(text):
		return &"partial"
	if get_excluded_clauses(trainer_id).has(text):
		return &"excluded"
	return &"missing"


static func _get_clause_array(trainer_id: StringName, key: String) -> Array:
	var contract := get_contract(trainer_id)
	var value: Variant = contract.get(key, [])
	return value.duplicate() if value is Array else []
