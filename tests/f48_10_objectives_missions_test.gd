extends Node

# F48.10 · Certificación de los 8 Objetivos y 9 Misiones jugables (G9) con el
# gestor real (KarmanyObjectiveMissionManager), las cargas exactas que emite el
# runtime (coordinador y sesión, revisadas en docs/f48_10_objectives_missions.md)
# y el cierre de turno real. Cada caso comprueba que NO se cumple antes de la
# última condición (o con la variante que no vale) y SÍ al completarla.

const SEED: int = 731177

var _failures: Array[String] = []
var _passed := 0


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - F48.10 OBJECTIVES & MISSIONS")
	print("================================")
	_objective("op_a03_preparacion_final", func(c: Dictionary) -> void: _book(c, 2); _equip(c, 2), func(c: Dictionary) -> void: _fa(c, 1))
	_objective("op_c01_cazador_de_bruma", func(c: Dictionary) -> void: _ev(c, &"beast_defeated", {"beast_tier": 0}, 2), func(c: Dictionary) -> void: _ev(c, &"beast_defeated", {"beast_tier": 0}, 1))
	_objective("op_c03_duelista_del_eco", func(c: Dictionary) -> void: _ev(c, &"pvp_won", {"opponent_id": "player_2"}, 1, 1), func(c: Dictionary) -> void: _ev(c, &"pvp_won", {"opponent_id": "player_2"}, 1, 2))
	_objective("op_d01_primer_vinculo", func(_c: Dictionary) -> void: pass, func(c: Dictionary) -> void: _ev(c, &"karmany_linked", {"karmany_id": "K-05", "rank": 1}, 1))
	_objective("op_d02_forja_consistente", func(c: Dictionary) -> void: _equip(c, 2), func(c: Dictionary) -> void: _equip(c, 1))
	_objective("op_d03_libro_despierto", func(c: Dictionary) -> void: _book(c, 2), func(c: Dictionary) -> void: _link(c))
	_objective("op_e01_cartografo_experto", func(c: Dictionary) -> void: _visits(c, 4), func(c: Dictionary) -> void: _visits(c, 5))
	_objective("op_e02_explorador_de_ruinas", func(c: Dictionary) -> void: _ev(c, &"tile_revealed", {"tile_id": "N1-01"}, 3), func(c: Dictionary) -> void: _ev(c, &"tile_revealed", {"tile_id": "N1-02"}, 1))
	_mission("me_a1_cartografo_del_primer_eco", func(c: Dictionary) -> void: _reveal_distinct(c, 3), func(c: Dictionary) -> void: _ev(c, &"entered_n2_or_higher", {"tile_id": "N2-01", "tile_level": 2}, 1))
	_mission("me_a2_mapa_de_legado", func(c: Dictionary) -> void: _reveal_distinct(c, 2), func(c: Dictionary) -> void: _book(c, 2))
	_mission("me_d1_rival_de_vael", func(c: Dictionary) -> void: _ev(c, &"pvp_won", {}, 1, 2); _ev(c, &"beast_defeated", {"beast_tier": 0}, 1, 2), func(c: Dictionary) -> void: _ev(c, &"beast_defeated", {"beast_tier": 0}, 1, 3))
	_mission("me_d2_duelo_preparado", func(c: Dictionary) -> void: _ev(c, &"pvp_won", {}, 1, 2), func(c: Dictionary) -> void: _book(c, 2))
	_mission("me_k1_cazador_del_umbral", func(c: Dictionary) -> void: _ev(c, &"beast_defeated", {"beast_tier": 0}, 2), func(c: Dictionary) -> void: _ev(c, &"beast_defeated", {"beast_tier": 1}, 1))
	_mission("me_l1_vinculos_del_camino", func(c: Dictionary) -> void: _ev(c, &"karmany_linked", {"rank": 1}, 1), func(c: Dictionary) -> void: _ev(c, &"karmany_linked", {"rank": 1}, 1))
	_mission("me_l2_guardian_de_dos_ecos", func(c: Dictionary) -> void: _book(c, 2); _ev(c, &"karmany_linked", {"rank": 1}, 1), func(c: Dictionary) -> void: _ev(c, &"karmany_linked", {"rank": 2}, 1))
	_mission("me_n1_forja_personal", func(c: Dictionary) -> void: _book(c, 2); _equip(c, 1), func(c: Dictionary) -> void: _equip(c, 1))
	_mission("me_o1_apuesta_victoriosa", func(c: Dictionary) -> void: _ev(c, &"combat_won_with_risk", {"risk_roll": 5}, 1), func(c: Dictionary) -> void: _ev(c, &"combat_won_with_risk", {"risk_roll": 6}, 1))
	print("F48.10 | %d/17 certificados" % _passed)
	if _failures.is_empty() and _passed == 17:
		print("F48.10 OBJECTIVES & MISSIONS OK - 8 Objetivos y 9 Misiones jugables certificados con el gestor real.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _context() -> Dictionary:
	var authority := KarmanyMatchAuthority.new()
	var extra: Array[StringName] = []
	authority.create(SEED, &"player_1", extra)
	while authority.is_setup_phase():
		var seat := authority.get_awaited_seat()
		authority.submit_setup_choice(seat, StringName(authority.get_seat_view(seat).candidates[0].karmany_id))
	authority.advance()
	var manager := authority.runtime.local_session.turn_manager
	return {"authority": authority, "player": manager.get_active_player(), "turn": manager, "equip_index": 1}


func _objective(file: String, before: Callable, last: Callable) -> void:
	var c := _context()
	var objective := load("res://data/objectives/%s.tres" % file) as KarmanyObjectiveData
	var manager := KarmanyObjectiveMissionManager.new()
	var objectives: Array[KarmanyObjectiveData] = [objective]
	manager.configure(c.turn, objectives)
	c["manager"] = manager
	before.call(c)
	manager._on_turn_ended(c.player, 3)
	var early := manager.get_objective_state(objective.objective_id).is_claimed()
	last.call(c)
	manager._on_turn_ended(c.player, 3)
	var claimed := manager.get_objective_state(objective.objective_id).is_claimed()
	_record(String(objective.objective_id), not early and claimed, "antes=%s después=%s" % [str(early), str(claimed)])


func _mission(file: String, before: Callable, last: Callable) -> void:
	var c := _context()
	var mission := load("res://data/missions/%s.tres" % file) as KarmanyMissionData
	var manager := KarmanyObjectiveMissionManager.new()
	var objectives: Array[KarmanyObjectiveData] = [load("res://data/objectives/op_c01_cazador_de_bruma.tres") as KarmanyObjectiveData]
	manager.configure(c.turn, objectives)
	manager.assign_secret_mission(c.player, mission.trainer_id, mission)
	c["manager"] = manager
	before.call(c)
	manager._on_turn_ended(c.player, 3)
	var early := manager.get_mission_assignment(c.player.player_id).is_completed()
	last.call(c)
	manager._on_turn_ended(c.player, 3)
	var done := manager.get_mission_assignment(c.player.player_id).is_completed()
	_record(String(mission.mission_id), not early and done, "antes=%s después=%s" % [str(early), str(done)])


func _record(component: String, ok: bool, detail: String) -> void:
	if ok:
		_passed += 1
	else:
		_failures.append("F48.10 [%s]: %s" % [component, detail])
	print("F48.10 | %s | %s | %s" % [component, "OK" if ok else "FALLO", detail])


func _ev(c: Dictionary, event_id: StringName, payload: Dictionary, times: int, round_number: int = 3) -> void:
	for _i in range(times):
		(c.manager as KarmanyObjectiveMissionManager).record_event(c.player, event_id, payload.duplicate(), round_number)


func _visits(c: Dictionary, total: int) -> void:
	for i in range(total):
		_ev(c, &"tile_visited", {"coord_key": "%d,0" % i}, 1)


func _reveal_distinct(c: Dictionary, total: int) -> void:
	for i in range(total):
		_ev(c, &"tile_revealed", {"tile_id": "N1-%02d" % (i + 1), "tile_level": 1}, 1)


func _book(c: Dictionary, level: int) -> void:
	(c.manager as KarmanyObjectiveMissionManager).set_progress_state(c.player, &"book_level", level)


func _equip(c: Dictionary, amount: int) -> void:
	var files := ["eq_01_cuchilla_de_raiz", "eq_02_guante_runico", "eq_03_baculo_de_bruma", "eq_05_nucleo_luminico"]
	for _i in range(amount):
		var index: int = int(c.equip_index)
		c.equip_index = index + 1
		for f in DirAccess.get_files_at("res://data/equipment"):
			if f.begins_with("eq_0%d_" % index) and f.ends_with(".tres"):
				(c.player as KarmanyPlayerState).equipment_inventory.add_equipment(load("res://data/equipment/" + f) as KarmanyEquipmentData)


func _fa(c: Dictionary, amount: int) -> void:
	(c.player as KarmanyPlayerState).add_resource(KarmanyEffectData.ResourceType.FA, amount)


func _link(c: Dictionary) -> void:
	var runtime_state := KarmanyRuntimeState.new()
	runtime_state.configure(load("res://data/karmanys/k_05_floravia.tres") as KarmanyData, &"f48_10_link")
	runtime_state.set_owner_player_id((c.player as KarmanyPlayerState).player_id)
	runtime_state.set_bond_state(KarmanyRuntimeState.BondState.LINKED)
	(c.player as KarmanyPlayerState).add_linked_karmany(runtime_state)
