extends CharacterBody2D

signal fell
signal sound_requested(name: String)

const GRAVITY := 1050.0
const RUN_SPEED := 155.0
const JUMP_SPEED := -400.0
const DOUBLE_JUMP_SPEED := -365.0

var character_id := 0
var is_controlled := false
var facing := 1
var jumps_used := 0
var invulnerable := false
var animation_clock := 0.0
var sprite: Sprite2D
var coyote_time := 0.0
var jump_buffer := 0.0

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
	sprite = Sprite2D.new()
	sprite.name = "CharacterSprite"
	sprite.texture = load("res://assets/sprites/vitor_frames.png" if character_id == 0 else "res://assets/sprites/lari_frames.png")
	sprite.hframes = 7
	sprite.vframes = 3 if character_id == 0 else 2
	sprite.scale = Vector2(0.36, 0.36)
	sprite.position.y = -23.4
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

func _physics_process(delta: float) -> void:
	animation_clock += delta
	var horizontal := Input.get_axis("move_left", "move_right") if is_controlled else 0.0
	velocity.x = horizontal * RUN_SPEED
	if horizontal != 0.0:
		facing = signi(horizontal)
	if is_on_floor():
		coyote_time = 0.12
		jumps_used = 0
	else:
		coyote_time = maxf(0.0, coyote_time - delta)
		velocity.y += GRAVITY * delta
	if is_controlled and Input.is_action_just_pressed("jump"):
		jump_buffer = 0.14
	else:
		jump_buffer = maxf(0.0, jump_buffer - delta)
	var can_ground_jump := is_on_floor() or coyote_time > 0.0
	var can_air_jump := character_id == 1 and jumps_used == 1
	if is_controlled and jump_buffer > 0.0 and (can_ground_jump or can_air_jump):
		velocity.y = JUMP_SPEED if jumps_used == 0 else DOUBLE_JUMP_SPEED
		jumps_used += 1
		coyote_time = 0.0
		jump_buffer = 0.0
		sound_requested.emit("jump")
	move_and_slide()
	if global_position.y > 410.0:
		fell.emit()
	queue_redraw()

func _draw() -> void:
	if sprite == null:
		return
	if invulnerable and int(animation_clock * 12.0) % 2 == 0:
		sprite.visible = false
	else:
		sprite.visible = true
	sprite.flip_h = facing < 0
	if not is_on_floor():
		sprite.frame = 5 if character_id == 0 else 5
	elif absf(velocity.x) > 8.0:
		sprite.frame = 7 + int(animation_clock * 9.0) % (6 if character_id == 0 else 5)
	else:
		sprite.frame = 0
