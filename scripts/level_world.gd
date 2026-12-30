extends Node2D

signal hearts_changed(count: int, total: int)
signal checkpoint_reached(position: Vector2)
signal stage_finished
signal player_fell
signal switched(name: String)
signal sound_requested(name: String)
signal objective_changed(text: String)
signal enemies_changed(defeated: int, total: int)
signal lives_changed(count: int)

const PlayerScript := preload("res://scripts/player.gd")
const EnemyScript := preload("res://scripts/enemy.gd")
const LEVELS := [
	{
		"title": "O início da aventura",
		"theme": 0,
		"width": 1720,
		"start": Vector2(145, 230),
		"platforms": [[0, 230, 1720, 40], [395, 170, 120, 10], [840, 158, 135, 10], [1260, 170, 120, 10]],
		"hearts": [[260, 196], [455, 163], [900, 148], [1315, 163], [1570, 196]],
		"checkpoints": [840],
		"crate": null,
		"enemies": [[510, 440, 590], [1010, 940, 1080], [1450, 1380, 1510]]
	},
	{
		"title": "Memórias de Campos",
		"theme": 1,
		"width": 1920,
		"start": Vector2(145, 230),
		"platforms": [[0, 230, 1920, 40], [300, 170, 125, 10], [720, 158, 140, 10], [1110, 170, 130, 10], [1510, 158, 145, 10]],
		"hearts": [[220, 196], [360, 163], [785, 150], [1160, 163], [1575, 150], [1775, 196]],
		"checkpoints": [720, 1450],
		"crate": [900, 230],
		"plate": [1040, 219],
		"enemies": [[540, 470, 610], [1190, 1120, 1260], [1570, 1500, 1640]]
	},
	{
		"title": "Nosso destino",
		"theme": 2,
		"width": 2050,
		"start": Vector2(145, 230),
		"platforms": [[0, 230, 2050, 40], [370, 170, 130, 10], [790, 158, 140, 10], [1220, 170, 130, 10], [1660, 158, 140, 10]],
		"hearts": [[210, 196], [435, 163], [850, 150], [1285, 163], [1730, 150], [1950, 196]],
		"checkpoints": [790, 1460],
		"crate": [1290, 230],
		"final": true,
		"plate": [1630, 219],
		"enemies": [[590, 520, 660], [1070, 1000, 1140], [1770, 1700, 1840]]
	}
]

var level_index := 0
var players: Array[CharacterBody2D] = []
var active_player := 0
var hearts := 0
var total_hearts := 0
var defeated_enemies := 0
var total_enemies := 0
var lives := 3
var checkpoint := Vector2.ZERO
var gate_open := false
var crate: Node2D
var plate: Node2D
var enemies: Array[Area2D] = []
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
	active_player = 0
	hearts = 0
	total_hearts = 0
	defeated_enemies = 0
	lives = 3
	gate_open = false
	elapsed = 0.0
	crate = null
	plate = null
	enemies.clear()
	plate_x = -1.0
	var data: Dictionary = LEVELS[level_index]
	checkpoint = data.start
	_add_scenery()
	for platform in data.platforms:
		_add_platform(platform[0], platform[1], platform[2], platform[3])
	for heart_position in data.hearts:
		total_hearts += 1
		_add_heart(Vector2(heart_position[0], heart_position[1]))
	for checkpoint_x in data.checkpoints:
		_add_checkpoint(float(checkpoint_x))
	total_enemies = data.enemies.size()
	for enemy_data in data.enemies:
		_add_enemy(enemy_data)
	if data.get("crate") != null:
		_add_crate(data.crate)
		plate_x = float(data.get("plate", [data.width - 420, 220])[0])
		_add_plate(plate_x)
	gate = _add_gate(float(data.width) - 100.0)
	gate_open = crate == null
	gate.call("set_open", gate_open)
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
	enemies_changed.emit(defeated_enemies, total_enemies)
	lives_changed.emit(lives)
	objective_changed.emit(get_objective())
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
		var was_open := gate_open
		gate_open = gate_open or absf(crate.position.x - plate_x) < 26.0
		plate.call("set_active", gate_open)
		gate.call("set_open", gate_open)
		if gate_open and not was_open:
			sound_requested.emit("checkpoint")
			objective_changed.emit(get_objective())
	else:
		gate_open = true
		gate.call("set_open", true)
	var goal_x := float(LEVELS[level_index].width) - 100.0
	if players[active_player].global_position.x >= goal_x and gate_open:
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
	visual.color = Color("#263b38") if LEVELS[level_index].theme == 2 else Color("#4b4038")
	body.add_child(visual)
	var tile_name := "grass_block.png"
	if LEVELS[level_index].theme == 1:
		tile_name = "stone_block.png"
	elif LEVELS[level_index].theme == 2:
		tile_name = "snow_block.png"
	var tile_texture := load("res://assets/sprites/" + tile_name)
	var render_height := maxf(height, 24.0)
	var tile_x := 0.0
	while tile_x < width:
		var tile := Sprite2D.new()
		tile.texture = tile_texture
		tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tile.scale = Vector2(32.0 / float(tile_texture.get_width()), render_height / float(tile_texture.get_height()))
		tile.position = Vector2(tile_x + 16.0, render_height / 2.0)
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
	var art := Sprite2D.new()
	art.texture = load("res://assets/sprites/heart_sprite.png")
	art.scale = Vector2(0.42, 0.42)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	heart.add_child(art)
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
	var flag := Sprite2D.new()
	flag.texture = load("res://assets/sprites/checkpoint_flag.png")
	flag.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	flag.scale = Vector2(0.34, 0.34)
	marker.add_child(flag)
	marker.body_entered.connect(_on_checkpoint.bind(marker))
	add_child(marker)

func _on_checkpoint(body: Node2D, marker: Area2D) -> void:
	if body is CharacterBody2D:
		checkpoint = marker.global_position + Vector2(25, 25)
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
	plate = Node2D.new()
	plate.position = Vector2(x, 230)
	plate.set_script(load("res://scripts/props.gd"))
	plate.kind = "plate"
	add_child(plate)

func _add_enemy(data: Array) -> void:
	var enemy: Area2D = EnemyScript.new()
	enemy.position = Vector2(data[0], 230)
	enemy.configure(float(data[1]), float(data[2]), int(LEVELS[level_index].theme))
	enemy.touched.connect(_on_enemy_touched)
	add_child(enemy)
	enemies.append(enemy)

func _add_gate(x: float) -> Node2D:
	var result := Node2D.new()
	result.position = Vector2(x, 230)
	result.set_script(load("res://scripts/props.gd"))
	result.kind = "portal" if LEVELS[level_index].get("final", false) else "gate"
	add_child(result)
	return result

func _on_enemy_touched(body: Node2D, enemy: Area2D) -> void:
	if not (body is CharacterBody2D) or not is_instance_valid(enemy):
		return
	var player := body as CharacterBody2D
	if player.velocity.y > 20.0 and player.global_position.y < enemy.global_position.y - 5.0:
		defeated_enemies += 1
		player.velocity.y = -250.0
		enemy.queue_free()
		sound_requested.emit("collect")
		enemies_changed.emit(defeated_enemies, total_enemies)
		return
	if player.invulnerable:
		return
	lives = maxi(lives - 1, 0)
	lives_changed.emit(lives)
	player.velocity = Vector2.ZERO
	player.global_position = checkpoint
	player.invulnerable = true
	sound_requested.emit("jump")
	if lives == 0:
		_build_level()
		return
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(player):
		player.invulnerable = false

func _add_scenery() -> void:
	var theme := int(LEVELS[level_index].theme)
	var width := float(LEVELS[level_index].width)
	var background_name: String = ["mountain_backdrop.png", "campos_backdrop.png", "sunset_backdrop.png"][theme]
	var background := load("res://assets/sprites/" + background_name)
	for x in range(0, int(width), 480):
		var sky := Sprite2D.new()
		sky.texture = background
		sky.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sky.position = Vector2(x + 240.0, 135.0)
		add_child(sky)

func _on_player_fell() -> void:
	for player in players:
		player.global_position = checkpoint
		player.velocity = Vector2.ZERO
		player.invulnerable = true
	await get_tree().create_timer(1.0).timeout
	for player in players:
		if is_instance_valid(player):
			player.invulnerable = false

func get_title() -> String:
	return str(LEVELS[level_index].title)

func get_active_name() -> String:
	return "Vitor" if active_player == 0 else "Lari"

func get_objective() -> String:
	if crate != null and not gate_open:
		return "Meta: Vitor segure E e leve a caixa à placa."
	if LEVELS[level_index].get("final", false):
		return "Meta: leve Vitor e Lari até o portal."
	return "Meta: alcance a saída no fim da fase."
