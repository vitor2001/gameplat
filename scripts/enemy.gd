extends Area2D

signal touched(body: Node2D, enemy: Area2D)

var patrol_left := 0.0
var patrol_right := 0.0
var move_speed := 32.0
var direction := 1.0
var palette := 0
var anim_time := 0.0

const COLORS := [
	["#315b42", "#78a85b", "#e6c46b"],
	["#604568", "#b17aaa", "#f0cf75"],
	["#40556b", "#83a9bf", "#f3d37e"]
]

var shadow_color := Color("#315b42")
var body_color := Color("#78a85b")
var accent_color := Color("#e6c46b")

func configure(left: float, right: float, theme: int) -> void:
	patrol_left = left
	patrol_right = right
	palette = clampi(theme, 0, COLORS.size() - 1)
	shadow_color = Color(COLORS[palette][0])
	body_color = Color(COLORS[palette][1])
	accent_color = Color(COLORS[palette][2])

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(22, 18)
	shape_node.shape = shape
	shape_node.position.y = -9
	add_child(shape_node)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	anim_time += delta
	position.x += direction * move_speed * delta
	if position.x <= patrol_left:
		position.x = patrol_left
		direction = 1.0
	elif position.x >= patrol_right:
		position.x = patrol_right
		direction = -1.0
	queue_redraw()

func _draw() -> void:
	var bob := sin(anim_time * 7.0) * 1.5
	draw_rect(Rect2(-9, -11 + bob, 18, 9), shadow_color)
	draw_rect(Rect2(-7, -15 + bob, 14, 5), body_color)
	draw_rect(Rect2(-5, -17 + bob, 10, 3), body_color)
	draw_rect(Rect2(-11, -7 + bob, 4, 5), shadow_color)
	draw_rect(Rect2(7, -7 + bob, 4, 5), shadow_color)
	draw_rect(Rect2(-5, -9 + bob, 3, 3), Color("#fff4d2"))
	draw_rect(Rect2(2, -9 + bob, 3, 3), Color("#fff4d2"))
	draw_rect(Rect2(-4, -9 + bob, 2, 2), Color("#26303b"))
	draw_rect(Rect2(3, -9 + bob, 2, 2), Color("#26303b"))
	draw_rect(Rect2(-3, -3 + bob, 6, 2), accent_color)

func _on_body_entered(body: Node2D) -> void:
	touched.emit(body, self)
