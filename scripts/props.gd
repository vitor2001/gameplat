extends Node2D

var kind := "crate"
var pulse := 0.0
var active := false

func _ready() -> void:
	if kind == "crate":
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 1
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(26, 24)
		collision.shape = shape
		collision.position.y = -12
		body.add_child(collision)
		add_child(body)
		var art := Sprite2D.new()
		art.name = "CrateArt"
		art.texture = load("res://assets/sprites/crate_sprite.png")
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.scale = Vector2(0.42, 0.34)
		art.position.y = -14
		add_child(art)
	elif kind == "gate" or kind == "portal":
		var barrier := StaticBody2D.new()
		barrier.name = "Barrier"
		barrier.collision_layer = 1
		barrier.collision_mask = 0
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(30, 58)
		collision.shape = shape
		collision.position.y = -29
		barrier.add_child(collision)
		add_child(barrier)
		var art := Sprite2D.new()
		art.name = "GateArt"
		art.texture = load("res://assets/sprites/portal_sprite.png" if kind == "portal" else "res://assets/sprites/door_sprite.png")
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.scale = Vector2(0.52, 0.52) if kind == "portal" else Vector2(0.58, 0.58)
		art.position.y = -art.texture.get_height() * art.scale.y / 2.0
		add_child(art)
		var caption := Label.new()
		caption.name = "ExitLabel"
		caption.text = "SAÍDA" if kind == "portal" else "PORTA FECHADA"
		caption.position = Vector2(-48, -78)
		caption.size = Vector2(96, 18)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.add_theme_font_size_override("font_size", 10)
		caption.add_theme_color_override("font_color", Color("#fff1cc"))
		caption.add_theme_color_override("font_outline_color", Color("#263449"))
		caption.add_theme_constant_override("outline_size", 3)
		add_child(caption)

func set_open(value: bool) -> void:
	if kind == "gate" or kind == "portal":
		visible = true
		var barrier := get_node_or_null("Barrier") as StaticBody2D
		if barrier != null:
			barrier.collision_layer = 0 if value else 1
		var caption := get_node_or_null("ExitLabel") as Label
		if caption != null:
			caption.text = "SAÍDA" if kind == "portal" else ("SAÍDA LIVRE" if value else "PORTA FECHADA")

func set_active(value: bool) -> void:
	active = value
	queue_redraw()

func _process(delta: float) -> void:
	pulse += delta
	queue_redraw()

func _draw() -> void:
	match kind:
		"crate":
			pass
		"plate":
			draw_rect(Rect2(-17, -4, 34, 5), Color("#a9e27f") if active else Color("#d28c55"))
			draw_circle(Vector2(0, -12), 5 + sin(pulse * 3.0) * 1.5, Color("#e7ffbd") if active else Color("#ffe4a0"))
		"gate":
			pass
		"portal":
			pass
