extends Node2D

var kind := "crate"
var pulse := 0.0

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

func set_open(value: bool) -> void:
	if kind == "gate" or kind == "portal":
		visible = not value
		var barrier := get_node_or_null("Barrier") as StaticBody2D
		if barrier != null:
			barrier.collision_layer = 0 if value else 1

func _process(delta: float) -> void:
	pulse += delta
	queue_redraw()

func _draw() -> void:
	match kind:
		"crate":
			pass
		"plate":
			draw_rect(Rect2(-17, -4, 34, 5), Color("#efd56f"))
			draw_circle(Vector2(0, -12), 5 + sin(pulse * 3.0) * 1.5, Color("#fff4b1"))
		"gate":
			pass
		"portal":
			pass
