extends Node2D

signal hearts_changed(count: int, total: int)
signal checkpoint_reached(position: Vector2)
signal stage_finished
signal player_fell
signal switched(name: String)
signal sound_requested(name: String)

const PlayerScript := preload("res://scripts/player.gd")
const LEVELS := [
	{
		"title": "O inicio da aventura",
		"theme": 0,
		"width": 1720,
		"start": Vector2(70, 190),
		"platforms": [[0, 230, 420, 40], [470, 230, 350, 40], [865, 230, 380, 40], [1300, 230, 420, 40],
			[180, 176, 90, 12], [335, 145, 95, 12], [565, 178, 90, 12], [730, 145, 90, 12], [970, 177, 95, 12], [1130, 145, 100, 12], [1400, 180, 100, 12]],
		"hearts": [[210, 154], [600, 154], [1000, 153], [1450, 155]],
		"checkpoints": [810],
		"crate": null
	},
	{
		"title": "Memorias de Campos",
		"theme": 1,
		"width": 1920,
		"start": Vector2(65, 190),
		"platforms": [[0, 230, 380, 40], [430, 230, 310, 40], [790, 230, 300, 40], [1140, 230, 330, 40], [1510, 230, 410, 40],
			[135, 174, 85, 12], [300, 140, 90, 12], [500, 177, 85, 12], [665, 140, 90, 12], [875, 175, 95, 12], [1040, 140, 95, 12], [1255, 175, 90, 12], [1415, 140, 95, 12], [1660, 175, 90, 12]],
		"hearts": [[160, 152], [535, 153], [920, 151], [1295, 151], [1695, 151]],
		"checkpoints": [740, 1470],
		"crate": [960, 230],
		"plate": [1080, 219]
	},
	{
		"title": "Nosso destino",
		"theme": 2,
		"width": 2050,
		"start": Vector2(65, 190),
		"platforms": [[0, 230, 350, 40], [400, 230, 320, 40], [770, 230, 300, 40], [1120, 230, 350, 40], [1520, 230, 530, 40],
			[100, 174, 100, 12], [260, 140, 90, 12], [470, 177, 100, 12], [630, 137, 95, 12], [835, 174, 100, 12], [1000, 137, 95, 12], [1200, 174, 100, 12], [1380, 138, 100, 12], [1600, 176, 100, 12], [1790, 140, 100, 12]],
		"hearts": [[130, 152], [500, 153], [875, 150], [1240, 150], [1640, 152], [1830, 116]],
		"checkpoints": [720, 1470],
		"crate": [1300, 230],
		"final": true
	}
]

var level_index := 0
var players: Array[CharacterBody2D] = []
var active_player := 0
var hearts := 0
var total_hearts := 0
var checkpoint := Vector2.ZERO
var gate_open := false
var crate: Node2D
var plate_x := -1.0
var gate: Node2D
var camera: Camera2D
var elapsed := 0.0

func start_level(index: int) -> void:
	level_index = clampi(index, 0, LEVELS.size() - 1)
	_build_level()

func _build_level() -> void:
	for child in get_children():
		child.queue_free()
	players.clear()
	hearts = 0
	gate_open = false
	elapsed = 0.0
	crate = null
	plate_x = -1.0
	var data: Dictionary = LEVELS[level_index]
	checkpoint = data.start
	for platform in data.platforms:
		_add_platform(platform[0], platform[1], platform[2], platform[3])
	for heart_position in data.hearts:
		total_hearts += 1
		_add_heart(Vector2(heart_position[0], heart_position[1]))
	for checkpoint_x in data.checkpoints:
		_add_checkpoint(float(checkpoint_x))
	if data.get("crate") != null:
		_add_crate(data.crate)
		plate_x = float(data.get("plate", [data.width - 420, 220])[0])
		_add_plate(plate_x)
	gate = _add_gate(float(data.width) - 100.0)
	for id in 2:
		var player: CharacterBody2D = PlayerScript.new()
		player.setup(id)
		player.global_position = data.start + Vector2(id * 25, 0)
		player.fell.connect(_on_player_fell)
		player.sound_requested.connect(_on_sound_requested)
		add_child(player)
		players.append(player)
	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.limit_left = 0
	camera.limit_right = data.width
	camera.limit_top = 0
	camera.limit_bottom = 270
	players[active_player].add_child(camera)
	camera.make_current()
	hearts_changed.emit(hearts, total_hearts)
	queue_redraw()

func _physics_process(delta: float) -> void:
	elapsed += delta
	if Input.is_action_just_pressed("switch"):
		_switch_player()
	if Input.is_action_just_pressed("interact"):
		_interact()
	if crate != null and active_player == 0 and Input.is_action_pressed("interact"):
		var p := players[active_player]
		if absf(p.global_position.y - crate.global_position.y) < 30.0 and absf(p.global_position.x - crate.global_position.x) < 38.0:
			crate.position.x = clampf(crate.position.x + p.facing * 85.0 * delta, 40.0, float(LEVELS[level_index].width) - 120.0)
	if crate != null:
		gate_open = absf(crate.position.x - plate_x) < 25.0
		gate.visible = not gate_open
		if gate_open:
			gate.queue_redraw()
	else:
		gate_open = hearts >= total_hearts
		gate.visible = not gate_open
	var goal_x := float(LEVELS[level_index].width) - 100.0
	if gate_open or crate == null:
		if players[active_player].global_position.x >= goal_x and hearts >= total_hearts:
			if LEVELS[level_index].get("final", false):
				var other := players[1 - active_player]
				if other.global_position.x >= goal_x - 135.0:
					stage_finished.emit()
			else:
				stage_finished.emit()

func _switch_player() -> void:
	if players.is_empty():
		return
	var old_camera := camera
	players[active_player].is_controlled = false
	active_player = 1 - active_player
	players[active_player].is_controlled = true
	if old_camera != null:
		old_camera.reparent(players[active_player], false)
		old_camera.position = Vector2.ZERO
		old_camera.make_current()
	switched.emit("Vitor" if active_player == 0 else "Lari")

func _interact() -> void:
	if crate == null or active_player != 0:
		return
	if absf(players[active_player].global_position.x - crate.global_position.x) < 42.0 and absf(players[active_player].global_position.y - crate.global_position.y) < 40.0:
		crate.position.x += players[active_player].facing * 22.0

func _add_platform(x: float, y: float, width: float, height: float) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(x, y)
	body.collision_layer = 1
	body.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, height)
	shape_node.shape = shape
	shape_node.position = shape.size / 2.0
	body.add_child(shape_node)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([Vector2.ZERO, Vector2(width, 0), Vector2(width, height), Vector2(0, height)])
	visual.color = Color("#477b54") if LEVELS[level_index].theme != 1 else Color("#80594f")
	body.add_child(visual)
	var top := Polygon2D.new()
	top.polygon = PackedVector2Array([Vector2(0, 0), Vector2(width, 0), Vector2(width, 5), Vector2(0, 5)])
	top.color = Color("#87bd69") if LEVELS[level_index].theme != 1 else Color("#d7978c")
	body.add_child(top)
	var tile_name := "grass_tile.png"
	if LEVELS[level_index].theme == 1:
		tile_name = "stone_tile.png"
	elif LEVELS[level_index].theme == 2:
		tile_name = "snow_tile.png"
	var tile_texture := load("res://assets/sprites/" + tile_name)
	var tile_x := 0.0
	while tile_x < width:
		var tile := Sprite2D.new()
		tile.texture = tile_texture
		tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tile.scale = Vector2(32.0 / 115.0, 40.0 / 55.0)
		tile.position = Vector2(tile_x + 16.0, 20.0)
		body.add_child(tile)
		tile_x += 32.0
	add_child(body)

func _add_heart(at: Vector2) -> void:
	var heart := Area2D.new()
	heart.position = at
	heart.collision_layer = 0
	heart.collision_mask = 2
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 13.0
	shape_node.shape = shape
	heart.add_child(shape_node)
	heart.add_to_group("collectibles")
	heart.body_entered.connect(_collect_heart.bind(heart))
	add_child(heart)

func _collect_heart(body: Node2D, heart: Area2D) -> void:
	if body is CharacterBody2D and is_instance_valid(heart):
		heart.queue_free()
		hearts += 1
		sound_requested.emit("collect")
		hearts_changed.emit(hearts, total_hearts)

func _add_checkpoint(x: float) -> void:
	var marker := Area2D.new()
	marker.position = Vector2(x, 205)
	marker.collision_layer = 0
	marker.collision_mask = 2
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(25, 48)
	shape_node.shape = shape
	marker.add_child(shape_node)
	marker.body_entered.connect(_on_checkpoint.bind(marker))
	add_child(marker)

func _on_checkpoint(body: Node2D, marker: Area2D) -> void:
	if body is CharacterBody2D:
		checkpoint = marker.global_position + Vector2(25, -15)
		marker.queue_free()
		sound_requested.emit("checkpoint")
		checkpoint_reached.emit(checkpoint)

func _on_sound_requested(name: String) -> void:
	sound_requested.emit(name)

func _add_crate(at: Array) -> void:
	crate = Node2D.new()
	crate.position = Vector2(at[0], at[1])
	crate.set_script(load("res://scripts/props.gd"))
	crate.kind = "crate"
	add_child(crate)

func _add_plate(x: float) -> void:
	var marker := Node2D.new()
	marker.position = Vector2(x, 224)
	marker.set_script(load("res://scripts/props.gd"))
	marker.kind = "plate"
	add_child(marker)

func _add_gate(x: float) -> Node2D:
	var result := Node2D.new()
	result.position = Vector2(x, 180)
	result.set_script(load("res://scripts/props.gd"))
	result.kind = "gate"
	add_child(result)
	return result

func _on_player_fell() -> void:
	for player in players:
		player.global_position = checkpoint
		player.velocity = Vector2.ZERO
		player.invulnerable = true
	await get_tree().create_timer(1.0).timeout
	for player in players:
		if is_instance_valid(player):
			player.invulnerable = false

func _draw() -> void:
	var width := float(LEVELS[level_index].width)
	var theme := int(LEVELS[level_index].theme)
	var sky: Color = [Color("#8bc8d7"), Color("#b8cfe1"), Color("#263959")][theme]
	draw_rect(Rect2(0, -100, width, 500), sky)
	if theme == 0:
		for i in 12:
			var x := float(i * 170)
			draw_colored_polygon(PackedVector2Array([Vector2(x, 230), Vector2(x + 95, 72 + (i % 3) * 14), Vector2(x + 200, 230)]), Color("#6a9c92"))
			draw_colored_polygon(PackedVector2Array([Vector2(x + 63, 125), Vector2(x + 95, 72 + (i % 3) * 14), Vector2(x + 125, 125)]), Color("#e7f2e7"))
	elif theme == 1:
		for i in 7:
			var x := float(i * 300 + 80)
			draw_rect(Rect2(x, 110, 82, 72), Color("#dbc39c"))
			draw_colored_polygon(PackedVector2Array([Vector2(x - 10, 112), Vector2(x + 41, 65), Vector2(x + 92, 112)]), Color("#754d54"))
			for j in 3:
				draw_circle(Vector2(x - 25 + j * 24, 215), 8, Color("#bd78a7"))
	elif theme == 2:
		for i in 16:
			var x := float(i * 145)
			draw_circle(Vector2(x + 35, 155), 29, Color("#21364d"))
			draw_rect(Rect2(x + 21, 156, 28, 72), Color("#21364d"))
			draw_circle(Vector2(x + 34, 128), 30, Color("#d2a55f", 0.8))

func get_title() -> String:
	return str(LEVELS[level_index].title)

func get_active_name() -> String:
	return "Vitor" if active_player == 0 else "Lari"
