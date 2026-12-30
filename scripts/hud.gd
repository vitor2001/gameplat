extends CanvasLayer

signal pause_requested
signal resume_requested
signal restart_requested

class PadButton extends Control:
	var action_name := ""
	var label_text := ""
	var active := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _gui_input(event: InputEvent) -> void:
		var pressed := false
		var released := false
		if event is InputEventScreenTouch:
			pressed = event.pressed
			released = not event.pressed
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			pressed = event.pressed
			released = not event.pressed
		if pressed and not active:
			active = true
			Input.action_press(action_name)
			queue_redraw()
			accept_event()
		elif released and active:
			active = false
			Input.action_release(action_name)
			queue_redraw()
			accept_event()

	func _draw() -> void:
		var center := size / 2.0
		draw_circle(center, minf(size.x, size.y) * 0.46, Color("#283247d9") if not active else Color("#52647ddd"))
		draw_arc(center, minf(size.x, size.y) * 0.46, 0.0, TAU, 28, Color("#f4e4b7aa"), 2.0)
		var font := ThemeDB.fallback_font
		draw_string(font, center + Vector2(-font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x / 2.0, 6), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)

var title_label: Label
var heart_label: Label
var hint_label: Label
var objective_label: Label
var current_defeated := 0
var current_enemy_total := 0
var pause_button: Button
var information_panel: Panel
var pads: Array[PadButton] = []
var is_paused := false
var is_menu := true

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.resized.connect(_layout)
	add_child(root)
	information_panel = Panel.new()
	information_panel.position = Vector2(8, 7)
	information_panel.size = Vector2(378, 78)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#19243ddd")
	panel_style.border_color = Color("#d6b66f")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(7)
	information_panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(information_panel)
	title_label = _label(root, Vector2(17, 9), 18, Color("#fff1cc"))
	heart_label = _label(root, Vector2(19, 31), 11, Color("#ffd978"))
	hint_label = _label(root, Vector2(19, 47), 9, Color("#d4e5e9"))
	objective_label = _label(root, Vector2(19, 62), 9, Color("#fff1cc"))
	pause_button = Button.new()
	pause_button.text = "||"
	pause_button.position = Vector2(434, 10)
	pause_button.size = Vector2(34, 26)
	var pause_style := StyleBoxFlat.new()
	pause_style.bg_color = Color("#19243ddd")
	pause_style.border_color = Color("#d6b66f")
	pause_style.set_border_width_all(1)
	pause_style.set_corner_radius_all(7)
	var pause_hover := pause_style.duplicate() as StyleBoxFlat
	pause_hover.bg_color = Color("#405f70")
	pause_button.add_theme_stylebox_override("normal", pause_style)
	pause_button.add_theme_stylebox_override("hover", pause_hover)
	pause_button.add_theme_stylebox_override("pressed", pause_hover)
	pause_button.add_theme_color_override("font_color", Color("#fff1cc"))
	pause_button.pressed.connect(_on_pause_pressed)
	root.add_child(pause_button)
	_add_pad(root, "move_left", "<", Vector2(18, 188), Vector2(44, 44))
	_add_pad(root, "move_right", ">", Vector2(70, 188), Vector2(44, 44))
	_add_pad(root, "jump", "^", Vector2(410, 183), Vector2(52, 52))
	_add_pad(root, "switch", "V/L", Vector2(348, 198), Vector2(48, 40))
	_add_pad(root, "interact", "E", Vector2(290, 200), Vector2(42, 38))
	_layout.call_deferred()

func _layout() -> void:
	if not is_inside_tree():
		return
	var viewport := get_viewport().get_visible_rect().size
	if pause_button:
		pause_button.position = Vector2(viewport.x - 46, 10)
	if pads.size() == 5:
		pads[0].position = Vector2(18, viewport.y - 62)
		pads[1].position = Vector2(70, viewport.y - 62)
		pads[2].position = Vector2(viewport.x - 70, viewport.y - 68)
		pads[3].position = Vector2(viewport.x - 132, viewport.y - 58)
		pads[4].position = Vector2(viewport.x - 184, viewport.y - 56)

func _label(parent: Control, at: Vector2, font_size: int, color: Color) -> Label:
	var result := Label.new()
	result.position = at
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	parent.add_child(result)
	return result

func _add_pad(parent: Control, action_name: String, caption: String, at: Vector2, dimensions: Vector2) -> void:
	var pad := PadButton.new()
	pad.action_name = action_name
	pad.label_text = caption
	pad.position = at
	pad.size = dimensions
	parent.add_child(pad)
	pads.append(pad)

func show_menu() -> void:
	is_menu = true
	title_label.text = "NOSSA AVENTURA"
	heart_label.text = "Vitor + Lari"
	hint_label.text = "Vitor + Lari  |  aventura em Campos do Jordão"
	information_panel.visible = false
	_set_controls_visible(false)

func show_game(title: String, hearts: int, total: int, active_name: String, defeated: int, enemies: int, lives: int, objective: String) -> void:
	visible = true
	is_menu = false
	title_label.text = title
	heart_label.text = "♥ %d/%d   |   Vidas %d   |   %s" % [hearts, total, lives, active_name]
	hint_label.text = "A/D mover  •  Espaço pular  •  Tab alternar"
	current_defeated = defeated
	current_enemy_total = enemies
	objective_label.set_meta("objective", objective)
	_refresh_objective_line()
	information_panel.visible = true
	_set_controls_visible(true)

func update_status(count: int, total: int, active_name: String, defeated: int, enemies: int, lives: int) -> void:
	heart_label.text = "♥ %d/%d   |   Vidas %d   |   %s" % [count, total, lives, active_name]
	current_defeated = defeated
	current_enemy_total = enemies
	_refresh_objective_line()

func update_objective(text: String) -> void:
	objective_label.set_meta("objective", text)
	_refresh_objective_line()

func _refresh_objective_line() -> void:
	objective_label.text = "%s  |  Inimigos %d/%d" % [
		str(objective_label.get_meta("objective", "")),
		current_defeated,
		current_enemy_total
	]

func _set_controls_visible(value: bool) -> void:
	for pad in pads:
		pad.visible = value
	pause_button.visible = value

func _on_pause_pressed() -> void:
	if is_paused:
		resume_requested.emit()
	else:
		pause_requested.emit()
