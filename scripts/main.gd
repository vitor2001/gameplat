extends Node2D

const WorldScript := preload("res://scripts/level_world.gd")
const HudScript := preload("res://scripts/hud.gd")
const AudioScript := preload("res://scripts/audio_manager.gd")
const SAVE_PATH := "user://progress.cfg"

var world: Node2D
var hud: CanvasLayer
var mode := "menu"
var stage := 0
var best_stage := 0
var overlay: Control
var overlay_layer: CanvasLayer
var save_config := ConfigFile.new()
var audio: Node

func _ready() -> void:
	_setup_input()
	save_config.load(SAVE_PATH)
	best_stage = int(save_config.get_value("game", "best_stage", 0))
	hud = HudScript.new()
	add_child(hud)
	audio = AudioScript.new()
	add_child(audio)
	hud.pause_requested.connect(_pause)
	hud.resume_requested.connect(_resume)
	hud.restart_requested.connect(_restart)
	hud.show_menu()
	_show_menu_overlay()

func _setup_input() -> void:
	_add_key("move_left", KEY_LEFT)
	_add_key("move_left", KEY_A)
	_add_key("move_right", KEY_RIGHT)
	_add_key("move_right", KEY_D)
	_add_key("jump", KEY_SPACE)
	_add_key("jump", KEY_UP)
	_add_key("interact", KEY_E)
	_add_key("interact", KEY_ENTER)
	_add_key("switch", KEY_TAB)
	_add_key("ui_cancel", KEY_ESCAPE)

func _add_key(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.keycode == key:
			return
	var input := InputEventKey.new()
	input.keycode = key
	InputMap.action_add_event(action, input)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and mode == "playing":
		_pause()
	elif event.is_action_pressed("ui_cancel") and mode == "paused":
		_resume()

func _show_menu_overlay() -> void:
	_clear_overlay()
	overlay = _make_overlay()
	var backdrop := TextureRect.new()
	backdrop.texture = load("res://assets/sprites/mountain_backdrop.png")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(backdrop)
	_add_overlay_shade(overlay, Color("#15243a99"))
	var panel := _panel(overlay, Vector2(135, 72), Vector2(210, 126))
	_text(panel, "NOSSA AVENTURA", Vector2(20, 13), 19)
	_text(panel, "Uma jornada em dupla", Vector2(42, 39), 12)
	if best_stage > 0:
		var resume := _button(panel, "CONTINUAR", Vector2(57, 65), Vector2(96, 25))
		resume.pressed.connect(_resume_progress)
		var fresh := _button(panel, "NOVA AVENTURA", Vector2(48, 94), Vector2(114, 22))
		fresh.pressed.connect(_start_game)
	else:
		var start := _button(panel, "INICIAR", Vector2(57, 75), Vector2(96, 27))
		start.pressed.connect(_start_game)

func _resume_progress() -> void:
	stage = mini(best_stage, 2)
	_start_stage(stage)

func _start_game() -> void:
	stage = 0
	_start_stage(stage)

func _start_stage(index: int) -> void:
	_clear_overlay()
	if world != null:
		world.queue_free()
	world = WorldScript.new()
	add_child(world)
	world.start_level(index)
	world.hearts_changed.connect(_on_hearts_changed)
	world.enemies_changed.connect(_on_enemies_changed)
	world.lives_changed.connect(_on_lives_changed)
	world.objective_changed.connect(hud.update_objective)
	world.stage_finished.connect(_on_stage_finished)
	world.switched.connect(_on_switched)
	world.sound_requested.connect(audio.play_effect)
	mode = "playing"
	get_tree().paused = false
	hud.show_game(world.get_title(), world.hearts, world.total_hearts, world.get_active_name(), world.defeated_enemies, world.total_enemies, world.lives, world.get_objective())

func _on_hearts_changed(count: int, total: int) -> void:
	_refresh_hud()

func _on_enemies_changed(_defeated: int, _total: int) -> void:
	_refresh_hud()

func _on_lives_changed(_count: int) -> void:
	_refresh_hud()

func _on_switched(active_name: String) -> void:
	_refresh_hud(active_name)

func _refresh_hud(active_name: String = "") -> void:
	if not is_instance_valid(world):
		return
	var name_to_show: String = active_name if not active_name.is_empty() else str(world.get_active_name())
	hud.update_status(world.hearts, world.total_hearts, name_to_show, world.defeated_enemies, world.total_enemies, world.lives)

func _on_stage_finished() -> void:
	if mode != "playing":
		return
	audio.play_effect("checkpoint")
	stage += 1
	if stage >= 3:
		best_stage = maxi(best_stage, 3)
		_save_progress()
		_show_letter()
	else:
		best_stage = maxi(best_stage, stage)
		_save_progress()
		_start_stage(stage)

func _pause() -> void:
	if mode != "playing":
		return
	mode = "paused"
	get_tree().paused = true
	overlay = _make_overlay()
	_add_overlay_shade(overlay, Color("#10182aa8"))
	var panel := _panel(overlay, Vector2(155, 91), Vector2(170, 100))
	_text(panel, "PAUSADO", Vector2(48, 15), 19)
	var resume := _button(panel, "CONTINUAR", Vector2(36, 44), Vector2(98, 25))
	resume.pressed.connect(_resume)
	var restart := _button(panel, "REINICIAR FASE", Vector2(28, 72), Vector2(115, 22))
	restart.pressed.connect(_restart)

func _resume() -> void:
	if mode != "paused":
		return
	mode = "playing"
	get_tree().paused = false
	_clear_overlay()

func _restart() -> void:
	if mode == "playing" or mode == "paused":
		get_tree().paused = false
		_start_stage(stage)

func _show_letter() -> void:
	get_tree().paused = false
	if world != null:
		world.queue_free()
	world = null
	mode = "letter"
	hud.visible = false
	hud.show_menu()
	overlay = _make_overlay()
	var portrait := TextureRect.new()
	portrait.texture = load("res://assets/sprites/07_final_romantico.png")
	portrait.position = Vector2(0, 19)
	portrait.size = Vector2(480, 213)
	portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	overlay.add_child(portrait)
	var finish := _button(overlay, "JOGAR DE NOVO", Vector2(181, 238), Vector2(118, 25))
	finish.pressed.connect(_start_game)

func _make_overlay() -> Control:
	overlay_layer = CanvasLayer.new()
	overlay_layer.layer = 2
	add_child(overlay_layer)
	var result := Control.new()
	result.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result.process_mode = Node.PROCESS_MODE_ALWAYS
	overlay_layer.add_child(result)
	return result

func _add_overlay_shade(parent: Control, shade: Color) -> void:
	var background := ColorRect.new()
	background.color = shade
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(background)

func _panel(parent: Control, at: Vector2, dimensions: Vector2) -> Panel:
	var result := Panel.new()
	result.position = at
	result.size = dimensions
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#263449ee")
	style.border_color = Color("#e8cb85")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	result.add_theme_stylebox_override("panel", style)
	parent.add_child(result)
	return result

func _text(parent: Control, content: String, at: Vector2, font_size: int) -> void:
	var label := Label.new()
	label.text = content
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#fff1cc"))
	parent.add_child(label)

func _button(parent: Control, caption: String, at: Vector2, dimensions: Vector2) -> Button:
	var result := Button.new()
	result.text = caption
	result.position = at
	result.size = dimensions
	result.add_theme_font_size_override("font_size", 12)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#405f70")
	normal.border_color = Color("#e6cf91")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(7)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#587f8d")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#2c465c")
	result.add_theme_stylebox_override("normal", normal)
	result.add_theme_stylebox_override("hover", hover)
	result.add_theme_stylebox_override("pressed", pressed)
	result.add_theme_stylebox_override("focus", normal)
	result.add_theme_color_override("font_color", Color("#fff3d4"))
	result.add_theme_color_override("font_hover_color", Color.WHITE)
	parent.add_child(result)
	return result

func _clear_overlay() -> void:
	if overlay_layer != null and is_instance_valid(overlay_layer):
		overlay_layer.queue_free()
	overlay = null
	overlay_layer = null

func _save_progress() -> void:
	save_config.set_value("game", "best_stage", best_stage)
	save_config.save(SAVE_PATH)
