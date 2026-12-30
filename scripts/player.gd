extends CharacterBody2D

signal fell
signal sound_requested(name: String)

const GRAVITY := 1050.0
const RUN_SPEED := 155.0
const JUMP_SPEED := -350.0
const DOUBLE_JUMP_SPEED := -315.0

var character_id := 0
var is_controlled := false
var facing := 1
var jumps_used := 0
var invulnerable := false
var animation_clock := 0.0

func setup(id: int) -> void:
	character_id = id
	is_controlled = id == 0
	queue_redraw()

func _ready() -> void:
	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 7.0
	capsule.height = 24.0
	shape.shape = capsule
	shape.position.y = -12.0
	add_child(shape)
	collision_layer = 2
	collision_mask = 1

func _physics_process(delta: float) -> void:
	animation_clock += delta
	var horizontal := Input.get_axis("move_left", "move_right") if is_controlled else 0.0
	velocity.x = horizontal * RUN_SPEED
	if horizontal != 0.0:
		facing = signi(horizontal)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		jumps_used = 0
	if is_controlled and Input.is_action_just_pressed("jump") and (is_on_floor() or (character_id == 1 and jumps_used < 2)):
		velocity.y = JUMP_SPEED if jumps_used == 0 else DOUBLE_JUMP_SPEED
		jumps_used += 1
		sound_requested.emit("jump")
	move_and_slide()
	if global_position.y > 410.0:
		fell.emit()
	queue_redraw()

func _draw() -> void:
	var bob := 0.0 if is_on_floor() else -1.0
	var coat := Color("#3973c6") if character_id == 0 else Color("#dc6f9d")
	var hair := Color("#362b38") if character_id == 0 else Color("#573b42")
	if invulnerable and int(animation_clock * 12.0) % 2 == 0:
		return
	draw_rect(Rect2(-8, -18 + bob, 16, 16), coat)
	draw_rect(Rect2(-7, -27 + bob, 14, 11), Color("#f0c49d"))
	draw_rect(Rect2(-8, -28 + bob, 16, 5), hair)
	draw_rect(Rect2(facing * 2, -23 + bob, 2, 2), Color("#25243a"))
	draw_rect(Rect2(-7, -2, 5, 2), Color("#2d2b3c"))
	draw_rect(Rect2(2, -2, 5, 2), Color("#2d2b3c"))
	if character_id == 0:
		draw_rect(Rect2(-7, -16 + bob, 4, 3), Color("#f2d663"))
	else:
		draw_rect(Rect2(-2, -29 + bob, 5, 3), Color("#f5d166"))
