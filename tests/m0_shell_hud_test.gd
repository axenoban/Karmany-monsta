extends Node

# M0: el HUD F46 aprobado debe ser el que ve el jugador en el flujo real
# MAIN_MENU -> SETUP -> PLAYING -> RESULT -> MAIN_MENU del Game Shell.

const SHELL_SCENE: PackedScene = preload("res://scenes/app/main.tscn")
const TEST_SEED: int = 47001
const PANELS: Array[String] = ["TopBar", "PlayerPanel", "ObjectivePanel", "ChoicePanel", "FeedbackBanner", "ContextStrip"]

var _failures: Array[String] = []


func _ready() -> void:
	print("")
	print("================================")
	print("KARMANY MONSTA - M0 SHELL HUD TEST")
	print("================================")
	await _run_test()
	print("")
	print("================================")
	if _failures.is_empty():
		print("M0 SHELL HUD OK - el Game Shell monta el HUD F46 en PLAYING, sin paneles Alpha obsoletos ni solapamientos, y lo libera con la partida.")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error(failure)
	get_tree().quit(1)


func _run_test() -> void:
	var shell := SHELL_SCENE.instantiate() as KarmanyAlphaGameShell
	add_child(shell)
	await get_tree().process_frame
	if not shell.start_new_match(TEST_SEED):
		_fail("Nueva partida fallo: %s" % shell.last_error)
		return
	await get_tree().process_frame
	_expect(shell.get_active_match_hud() == null, "El HUD F46 aparece durante SETUP, antes de confirmar la partida.")
	if not (shell.select_starting_karmany(0) and shell.confirm_starting_karmany() and shell.start_current_match()):
		_fail("No se pudo llegar a PLAYING: %s" % shell.last_error)
		return
	# El montaje es diferido al cierre del frame que emite playing_started.
	await get_tree().process_frame
	await get_tree().process_frame

	var hud := shell.get_active_match_hud()
	if hud == null:
		_fail("PLAYING no monta el HUD F46 en el Game Shell.")
		return
	_expect(_count_hud_controllers(shell) == 1, "Debe existir exactamente un KarmanyPhase46AlphaHudController en PLAYING.")
	_expect(hud is KarmanyPhase46PresentationSafeController, "El shell no usa el controlador F46 con compuerta visual.")
	_expect(hud.phase_38 == shell.active_match_root, "El HUD no esta enlazado al puente F41 de la partida activa.")
	_expect(hud.phase_38.full_session == shell.get_active_full_session(), "El HUD lee otra FullMatchSession distinta de la autoritativa.")
	_expect(hud.get_parent() == shell.active_match_root, "El HUD no cuelga de la raiz de partida y no compartiria su teardown.")
	_expect(hud.hud_root != null and hud.hud_root.visible, "El HUD F46 no es visible en PLAYING.")
	_expect(not shell.active_match_root.controls_panel.visible, "Los controles Alpha F38/F41 siguen visibles junto al HUD F46.")
	_expect(hud.choice_prompt != null and not hud.choice_prompt.text.is_empty(), "El panel de decisiones no muestra ninguna indicacion en el turno de P1.")
	await _check_layout(hud)

	var hud_ref: WeakRef = weakref(hud)
	if not shell.auto_complete_active_match():
		_fail("La partida no alcanzo FINISHED con el HUD montado.")
		return
	await get_tree().process_frame
	_expect(shell.app_state == KarmanyAlphaGameShell.AppState.RESULT, "FINISHED no conduce a RESULT con el HUD montado.")
	var result_state: String = String(shell.final_result.get("state", ""))
	_expect(result_state == "FINISHED", "RESULT no conserva el estado FINISHED con el HUD montado.")
	shell.return_to_main_menu()
	_expect(shell.get_active_match_hud() == null, "El shell conserva la referencia al HUD tras volver al menu.")
	await get_tree().process_frame
	await get_tree().process_frame
	_expect(hud_ref.get_ref() == null, "El HUD F46 sigue vivo despues de liberar la partida.")
	_expect(shell.get_match_host_child_count() == 0, "Volver al menu conserva nodos de partida.")
	print("M0 SHELL HUD | seed=%d | hud=1 | result=%s | freed=%s" % [TEST_SEED, result_state, str(hud_ref.get_ref() == null)])


func _check_layout(hud: KarmanyPhase46AlphaHudController) -> void:
	var window := get_window()
	var original_size := window.content_scale_size
	var original_mode := window.content_scale_mode
	var original_aspect := window.content_scale_aspect
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(1152, 648), Vector2i(1280, 720), Vector2i(1920, 1080)]:
		window.content_scale_size = extent
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var panels: Array[Control] = []
		for panel_name in PANELS:
			var panel := hud.hud_root.find_child(panel_name, true, false) as Control
			if panel == null:
				_fail("Falta %s en el HUD del shell." % panel_name)
				continue
			panels.append(panel)
			_expect(Rect2(Vector2.ZERO, Vector2(extent)).encloses(panel.get_global_rect()), "%s sale del viewport %s en el shell." % [panel_name, extent])
		for i in range(panels.size()):
			for j in range(i + 1, panels.size()):
				_expect(not panels[i].get_global_rect().intersects(panels[j].get_global_rect()), "%s se solapa con %s a %s en el shell." % [panels[i].name, panels[j].name, extent])
		print("M0 SHELL HUD LAYOUT viewport=", get_viewport().get_visible_rect().size)
	window.content_scale_size = original_size
	window.content_scale_mode = original_mode
	window.content_scale_aspect = original_aspect


func _count_hud_controllers(node: Node) -> int:
	var total: int = 1 if node is KarmanyPhase46AlphaHudController else 0
	for child in node.get_children():
		total += _count_hud_controllers(child)
	return total


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	_failures.append("M0 SHELL HUD TEST ERROR: %s" % message)
