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

func _process(delta: float) -> void:
	pulse += delta
	queue_redraw()

func _draw() -> void:
	match kind:
		"crate":
			draw_rect(Rect2(-13, -24, 26, 24), Color("#a97548"))
			draw_rect(Rect2(-10, -21, 20, 18), Color("#c18c58"), false, 2)
			draw_line(Vector2(-9, -21), Vector2(9, -3), Color("#74492f"), 2)
			draw_line(Vector2(9, -21), Vector2(-9, -3), Color("#74492f"), 2)
		"plate":
			draw_rect(Rect2(-17, -4, 34, 5), Color("#efd56f"))
			draw_circle(Vector2(0, -12), 5 + sin(pulse * 3.0) * 1.5, Color("#fff4b1"))
		"gate":
			draw_rect(Rect2(-12, -48, 24, 48), Color("#f3d87a"))
			draw_rect(Rect2(-7, -43, 14, 43), Color("#754e76"))
			draw_circle(Vector2(4, -24), 2, Color("#fff3c0"))
