class_name KarmanyAlphaGameShell
extends Node


signal app_state_changed(state_value: int)
signal match_created(seed_value: int)
signal match_destroyed()
signal result_presented(result: Dictionary)


enum AppState {
	MAIN_MENU,
	SETUP,
	PLAYING,
	RESULT,
	ONLINE
}


const PHASE_41_SCENE: PackedScene = preload(
	"res://scenes/ui/phase_41_human_setup_prototype.tscn"
)
const SHELL_MATCH_HUD_SCENE: PackedScene = preload(
	"res://scenes/app/shell_match_hud.tscn"
)
const DEFAULT_AUTOMATION_WATCHDOG: int = 96


@onready var match_host: Node3D = $MatchHost
@onready var app_ui: CanvasLayer = $AppUi

var app_state: int = AppState.MAIN_MENU
var current_seed: int = 0
var final_result: Dictionary = {}
var completed_match_count: int = 0
var last_error: String = ""

var active_match_root: KarmanyPhase41HumanSetupBridge = null
var active_human_setup: KarmanyHumanSetupFlow = null
var active_full_session: KarmanyFullMatchSession = null
var active_match_hud: KarmanyPhase46AlphaHudController = null

# M2.6: partida en red local.
const LAN_STATE_PATH: String = "user://karmany_lan_host_state.json"
var lan_lobby: KarmanyLanLobby = null
var lan_server: KarmanyMatchServer = null
var online_client: KarmanyNetClient = null
var online_screen: KarmanyOnlineMatchScreen = null
var lan_button: Button = null
# M3.4: juego en línea (Supabase + servidor de partida).
var online_button: Button = null
var online_backend: KarmanyOnlineBackend = null
var online_lobby: KarmanyOnlineLobby = null

var menu_overlay: Control = null
var result_overlay: Control = null
var result_label: Label = null
var new_match_button: Button = null
var quit_button: Button = null
var result_new_match_button: Button = null
var result_menu_button: Button = null

var _seed_counter: int = 0


func _ready() -> void:
	# Binario de servidor dedicado (preset "Linux Server"): arranca el servidor
	# de partidas en lugar del menú.
	if OS.has_feature("dedicated_server"):
		get_tree().change_scene_to_file.call_deferred("res://server/match_server.tscn")
		return
	_build_app_ui()
	_show_main_menu()
	print("FASE 42 GAME SHELL - MAIN_MENU listo.")


func start_new_match(seed_value: int = 0) -> bool:
	last_error = ""
	_destroy_active_match()
	final_result.clear()
	current_seed = seed_value if seed_value != 0 else _generate_match_seed()

	var instance := PHASE_41_SCENE.instantiate() as KarmanyPhase41HumanSetupBridge
	if instance == null:
		return _fail("No se pudo instanciar el setup F41.")
	if not _inject_match_seed(instance, current_seed):
		instance.free()
		return _fail("No se encontro KarmanyPhase34MultiAiBridge para inyectar la seed.")

	active_match_root = instance
	match_host.add_child(active_match_root)
	if not active_match_root.setup_ok:
		var setup_error: String = "F41 no completo su inicializacion dentro del Game Shell."
		_destroy_active_match()
		return _fail(setup_error)

	active_human_setup = active_match_root.get_human_setup()
	if active_human_setup == null or active_human_setup.runtime == null:
		_destroy_active_match()
		return _fail("F41 no expuso HumanSetupFlow/runtime.")
	if active_human_setup.runtime.match_seed != current_seed:
		_destroy_active_match()
		return _fail("La seed del runtime no coincide con la seed creada por Game Shell.")

	_connect_setup_signals()
	match_host.visible = true
	_set_app_state(AppState.SETUP)
	match_created.emit(current_seed)
	return true


func select_starting_karmany(candidate_index: int) -> bool:
	if app_state != AppState.SETUP or active_match_root == null or active_human_setup == null:
		return false
	if candidate_index < 0 or candidate_index >= active_match_root.candidate_select_buttons.size():
		return false
	var button: Button = active_match_root.candidate_select_buttons[candidate_index]
	if button == null or button.disabled:
		return false
	button.pressed.emit()
	return active_human_setup.selected_candidate_index == candidate_index


func confirm_starting_karmany() -> bool:
	if app_state != AppState.SETUP or active_match_root == null or active_human_setup == null:
		return false
	if active_match_root.confirm_button == null or active_match_root.confirm_button.disabled:
		return false
	active_match_root.confirm_button.pressed.emit()
	_bind_full_session()
	return active_human_setup.is_ready_to_play() and active_full_session != null


func start_current_match() -> bool:
	if app_state != AppState.SETUP or active_match_root == null or active_human_setup == null:
		return false
	if not active_human_setup.is_ready_to_play():
		return false
	if active_match_root.start_button == null or active_match_root.start_button.disabled:
		return false
	active_match_root.start_button.pressed.emit()
	return app_state == AppState.PLAYING


func auto_complete_active_match(
	max_turns: int = DEFAULT_AUTOMATION_WATCHDOG
) -> bool:
	if app_state != AppState.PLAYING or active_full_session == null:
		return false
	return active_full_session.auto_complete_match(max_turns)


func return_to_main_menu() -> void:
	_destroy_active_match()
	current_seed = 0
	final_result.clear()
	_show_main_menu()


func get_active_runtime() -> KarmanyMultiAiAlphaRuntime:
	if active_human_setup == null:
		return null
	return active_human_setup.runtime


func get_active_human_setup() -> KarmanyHumanSetupFlow:
	return active_human_setup


func get_active_full_session() -> KarmanyFullMatchSession:
	return active_full_session


func get_match_host_child_count() -> int:
	return match_host.get_child_count() if match_host != null else 0


func has_active_match() -> bool:
	return active_match_root != null and is_instance_valid(active_match_root)


func _connect_setup_signals() -> void:
	if active_human_setup == null:
		return
	var confirmed_cb := Callable(self, "_on_human_setup_confirmed")
	var playing_cb := Callable(self, "_on_playing_started")
	if not active_human_setup.human_setup_confirmed.is_connected(confirmed_cb):
		active_human_setup.human_setup_confirmed.connect(confirmed_cb)
	if not active_human_setup.playing_started.is_connected(playing_cb):
		active_human_setup.playing_started.connect(playing_cb)


func _bind_full_session() -> void:
	if active_human_setup == null:
		return
	var session := active_human_setup.get_full_session()
	if session == null:
		return
	active_full_session = session
	var result_cb := Callable(self, "_on_match_result_ready")
	if not active_full_session.result_ready.is_connected(result_cb):
		active_full_session.result_ready.connect(result_cb)


func _disconnect_active_shell_signals() -> void:
	if active_human_setup != null:
		var confirmed_cb := Callable(self, "_on_human_setup_confirmed")
		var playing_cb := Callable(self, "_on_playing_started")
		if active_human_setup.human_setup_confirmed.is_connected(confirmed_cb):
			active_human_setup.human_setup_confirmed.disconnect(confirmed_cb)
		if active_human_setup.playing_started.is_connected(playing_cb):
			active_human_setup.playing_started.disconnect(playing_cb)
	if active_full_session != null:
		var result_cb := Callable(self, "_on_match_result_ready")
		if active_full_session.result_ready.is_connected(result_cb):
			active_full_session.result_ready.disconnect(result_cb)


func _on_human_setup_confirmed() -> void:
	_bind_full_session()


func _on_playing_started() -> void:
	_bind_full_session()
	_set_app_state(AppState.PLAYING)
	# F41 termina de mostrar sus controles Alpha despues de emitir la senal;
	# el HUD F46 se monta al cierre del frame para ocultarlos de forma estable.
	call_deferred("_mount_match_hud")


func _mount_match_hud() -> void:
	if app_state != AppState.PLAYING or active_match_root == null:
		return
	if not is_instance_valid(active_match_root) or active_match_hud != null:
		return
	if active_match_root.full_session == null:
		_fail("PLAYING sin FullMatchSession para montar el HUD F46.")
		return
	var hud := SHELL_MATCH_HUD_SCENE.instantiate() as KarmanyPhase46AlphaHudController
	if hud == null:
		_fail("No se pudo instanciar el HUD F46 del Game Shell.")
		return
	hud.attach_to_bridge(active_match_root)
	# Hijo de la raiz de partida: comparte su teardown y su process_mode.
	active_match_root.add_child(hud)
	active_match_hud = hud


func get_active_match_hud() -> KarmanyPhase46AlphaHudController:
	return active_match_hud


func _on_match_result_ready(result: Dictionary) -> void:
	if app_state == AppState.RESULT:
		return
	final_result = result.duplicate(true)
	completed_match_count += 1
	_render_result(final_result)
	_set_app_state(AppState.RESULT)
	# El runtime ya esta FINISHED y TurnManager detenido. Se conserva unicamente
	# mientras el jugador ve RESULT para no invalidar callbacks/coroutines del
	# frame final. NUEVA PARTIDA o MENÚ destruyen la raiz completa antes de seguir.
	result_presented.emit(final_result.duplicate(true))


func _destroy_active_match() -> void:
	_disconnect_active_shell_signals()
	if active_human_setup != null and active_human_setup.runtime != null:
		var runtime := active_human_setup.runtime
		if runtime.local_session != null:
			var manager := runtime.local_session.turn_manager
			if manager != null and manager.is_running:
				manager.stop_match()

	var old_root := active_match_root
	if old_root != null and is_instance_valid(old_root):
		# F42 lifecycle: primero se cancela la presentacion asíncrona y luego se
		# agenda la liberacion manteniendo la raiz dentro del SceneTree. No usamos
		# remove_child(): eso convertia F35/F38 en [Orphan] mientras sus awaits
		# pendientes todavia podian reanudarse.
		old_root.begin_teardown()
		old_root.visible = false
		old_root.process_mode = Node.PROCESS_MODE_DISABLED
		old_root.queue_free()
		match_destroyed.emit()

	active_match_root = null
	active_match_hud = null
	active_human_setup = null
	active_full_session = null
	if match_host != null:
		match_host.visible = false


func _inject_match_seed(node: Node, seed_value: int) -> bool:
	if node is KarmanyPhase34MultiAiBridge:
		var phase_34 := node as KarmanyPhase34MultiAiBridge
		phase_34.requested_match_seed = seed_value
		return true
	for child in node.get_children():
		if _inject_match_seed(child, seed_value):
			return true
	return false


func _generate_match_seed() -> int:
	_seed_counter += 1
	var unix_ms: int = int(Time.get_unix_time_from_system() * 1000.0)
	var ticks: int = Time.get_ticks_msec()
	var generated: int = abs(unix_ms ^ (ticks << 1) ^ (_seed_counter * 1000003))
	if generated == 0:
		generated = 42001 + _seed_counter
	return generated


func _set_app_state(next_state: int) -> void:
	app_state = next_state
	if menu_overlay != null:
		menu_overlay.visible = app_state == AppState.MAIN_MENU
	if result_overlay != null:
		result_overlay.visible = app_state == AppState.RESULT
	if match_host != null:
		match_host.visible = app_state == AppState.SETUP or app_state == AppState.PLAYING
	app_state_changed.emit(app_state)


func _show_main_menu() -> void:
	_set_app_state(AppState.MAIN_MENU)


func _build_app_ui() -> void:
	menu_overlay = _build_fullscreen_overlay("MainMenuOverlay")
	var menu_center := CenterContainer.new()
	menu_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_overlay.add_child(menu_center)
	var menu_panel := PanelContainer.new()
	menu_panel.custom_minimum_size = Vector2(460, 300)
	menu_center.add_child(menu_panel)
	var menu_box := VBoxContainer.new()
	menu_box.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_box.add_theme_constant_override("separation", 18)
	menu_panel.add_child(menu_box)
	var title := Label.new()
	title.text = "KARMANY MONSTA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	menu_box.add_child(title)
	var alpha := Label.new()
	alpha.text = "ALPHA v0.74 · FASE 42"
	alpha.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alpha.add_theme_font_size_override("font_size", 14)
	menu_box.add_child(alpha)
	new_match_button = Button.new()
	new_match_button.text = "NUEVA PARTIDA"
	new_match_button.custom_minimum_size = Vector2(320, 52)
	new_match_button.pressed.connect(_on_new_match_pressed)
	menu_box.add_child(new_match_button)
	online_button = Button.new()
	online_button.text = "JUGAR EN LÍNEA"
	online_button.custom_minimum_size = Vector2(320, 46)
	online_button.pressed.connect(func() -> void: open_online_lobby())
	if not KarmanyOnlineConfig.is_configured():
		online_button.text = "EN LÍNEA: SERVICIO SIN CONFIGURAR"
		online_button.disabled = true
	menu_box.add_child(online_button)
	lan_button = Button.new()
	lan_button.text = "PARTIDA EN RED LOCAL"
	lan_button.custom_minimum_size = Vector2(320, 46)
	lan_button.pressed.connect(open_lan_lobby)
	if OS.has_feature("web"):
		# El navegador no puede alojar ni abrir ws:// desde una página https.
		lan_button.text = "RED LOCAL: SOLO EN WINDOWS (WEB EN M4)"
		lan_button.disabled = true
	menu_box.add_child(lan_button)
	quit_button = Button.new()
	quit_button.text = "SALIR"
	quit_button.custom_minimum_size = Vector2(320, 46)
	quit_button.pressed.connect(_on_quit_pressed)
	menu_box.add_child(quit_button)

	result_overlay = _build_fullscreen_overlay("ResultOverlay")
	var result_center := CenterContainer.new()
	result_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result_overlay.add_child(result_center)
	var result_panel := PanelContainer.new()
	result_panel.custom_minimum_size = Vector2(620, 500)
	result_center.add_child(result_panel)
	var result_box := VBoxContainer.new()
	result_box.alignment = BoxContainer.ALIGNMENT_CENTER
	result_box.add_theme_constant_override("separation", 14)
	result_panel.add_child(result_box)
	result_label = Label.new()
	result_label.custom_minimum_size = Vector2(560, 330)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_label.add_theme_font_size_override("font_size", 18)
	result_box.add_child(result_label)
	result_new_match_button = Button.new()
	result_new_match_button.text = "NUEVA PARTIDA"
	result_new_match_button.custom_minimum_size = Vector2(320, 48)
	result_new_match_button.pressed.connect(_on_result_new_match_pressed)
	result_box.add_child(result_new_match_button)
	result_menu_button = Button.new()
	result_menu_button.text = "MENÚ PRINCIPAL"
	result_menu_button.custom_minimum_size = Vector2(320, 46)
	result_menu_button.pressed.connect(_on_result_menu_pressed)
	result_box.add_child(result_menu_button)


# --- Partida en red local (M2.6) -------------------------------------------

func open_lan_lobby() -> void:
	if lan_lobby != null:
		return
	lan_lobby = KarmanyLanLobby.new()
	add_child(lan_lobby)
	lan_lobby.host_requested.connect(func(humans: int, port: int) -> void: host_lan_match(humans, port))
	lan_lobby.enter_as_host_requested.connect(func() -> void:
		if lan_server != null:
			join_online("127.0.0.1", lan_server.get_port(), &"player_1", lan_server.get_seat_code(&"player_1")))
	lan_lobby.join_requested.connect(func(host: String, port: int, seat: StringName, code: String) -> void: join_online(host, port, seat, code))
	lan_lobby.back_requested.connect(leave_online)


# Aloja el servidor dentro de la app. Devuelve false si el puerto está ocupado.
func host_lan_match(humans: int, port: int, seed_value: int = 0) -> bool:
	if lan_server != null:
		return true
	var extra: Array[StringName] = []
	for i in range(2, clampi(humans, 1, 4) + 1):
		extra.append(StringName("player_%d" % i))
	lan_server = KarmanyMatchServer.new()
	add_child(lan_server)
	if not lan_server.start_new(port, seed_value if seed_value != 0 else _generate_match_seed(), &"player_1", extra, LAN_STATE_PATH):
		var message := lan_server.last_error
		lan_server.queue_free()
		lan_server = null
		if lan_lobby != null:
			lan_lobby.show_status(message)
		return _fail(message)
	if lan_lobby != null:
		var addresses := PackedStringArray()
		for address in IP.get_local_addresses():
			if address.count(".") == 3 and not address.begins_with("127.") and not address.begins_with("169.254."):
				addresses.append(address)
		lan_lobby.show_host_info(addresses, lan_server.get_port(), lan_server.seat_codes)
	return true


# Abre el lobby en línea. Los tests pueden inyectar un backend ya configurado.
func open_online_lobby(p_backend: KarmanyOnlineBackend = null) -> void:
	if online_lobby != null:
		return
	if p_backend == null:
		p_backend = KarmanyOnlineBackend.new()
		add_child(p_backend)
		if not p_backend.configure_from_project():
			p_backend.queue_free()
			_fail("El servicio en línea no está configurado.")
			return
	elif p_backend.get_parent() == null:
		add_child(p_backend)
	online_backend = p_backend
	online_lobby = KarmanyOnlineLobby.new()
	add_child(online_lobby)
	online_lobby.match_ready.connect(func(url: String, seat: StringName, code: String, room_id: String) -> void: join_online_url(url, seat, code, room_id))
	online_lobby.back_requested.connect(leave_online)
	online_lobby.start(online_backend)
	_set_app_state(AppState.ONLINE)


func join_online(host: String, port: int, seat: StringName, code: String) -> void:
	join_online_url("ws://%s:%d" % [host, port], seat, code, "")


func join_online_url(url: String, seat: StringName, code: String, room_id: String) -> void:
	_close_online_screen()
	online_client = KarmanyNetClient.new()
	add_child(online_client)
	online_screen = KarmanyOnlineMatchScreen.new()
	add_child(online_screen)
	online_screen.connect_client(online_client)
	online_screen.leave_requested.connect(leave_online)
	online_client.connect_to(url, seat, code, room_id)
	if lan_lobby != null:
		lan_lobby.visible = false
	if online_lobby != null:
		online_lobby.visible = false
	_set_app_state(AppState.ONLINE)


func leave_online() -> void:
	_close_online_screen()
	if lan_server != null:
		lan_server.stop()
		lan_server.queue_free()
		lan_server = null
	if lan_lobby != null:
		lan_lobby.queue_free()
		lan_lobby = null
	if online_lobby != null:
		online_lobby.queue_free()
		online_lobby = null
	if online_backend != null:
		online_backend.queue_free()
		online_backend = null
	_show_main_menu()


func _close_online_screen() -> void:
	if online_client != null:
		online_client.disconnect_from_server()
		online_client.queue_free()
		online_client = null
	if online_screen != null:
		online_screen.queue_free()
		online_screen = null


func _build_fullscreen_overlay(node_name: String) -> Control:
	var overlay := Control.new()
	overlay.name = node_name
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	app_ui.add_child(overlay)
	var background := ColorRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = Color(0.025, 0.035, 0.055, 1.0)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(background)
	return overlay


func _render_result(result: Dictionary) -> void:
	if result_label == null:
		return
	var lines: PackedStringArray = PackedStringArray()
	lines.append("PARTIDA FINALIZADA")
	lines.append("")
	var winners: Array = result.get("winner_ids", [])
	var winner_names: PackedStringArray = PackedStringArray()
	for winner_value in winners:
		winner_names.append(String(winner_value).to_upper())
	lines.append("Ganador: %s" % (", ".join(winner_names) if not winner_names.is_empty() else "SIN GANADOR"))
	lines.append("Seed: %d · Rondas: %d" % [
		int(result.get("seed", current_seed)),
		int(result.get("rounds", 0))
	])
	lines.append("")
	lines.append("PUNTOS DE LEGADO")
	var points_by_player: Dictionary = {}
	var ranking: Array = result.get("ranking", [])
	for row_value in ranking:
		if row_value is Dictionary:
			var row: Dictionary = row_value
			points_by_player[String(row.get("player_id", ""))] = int(row.get("legacy_points", 0))
	for player_id in ["player_1", "player_2", "player_3", "player_4"]:
		lines.append("%s · %d PL" % [player_id.to_upper(), int(points_by_player.get(player_id, 0))])
	result_label.text = "\n".join(lines)


func _on_new_match_pressed() -> void:
	if not start_new_match():
		push_error("FASE 42 ERROR: %s" % last_error)


func _on_result_new_match_pressed() -> void:
	if not start_new_match():
		push_error("FASE 42 ERROR: %s" % last_error)


func _on_result_menu_pressed() -> void:
	return_to_main_menu()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _fail(message: String) -> bool:
	last_error = message
	push_error("FASE 42 ERROR: %s" % message)
	return false
