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
var sprite: Sprite2D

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
	sprite.texture = load("res://assets/sprites/01_vitor.png" if character_id == 0 else "res://assets/sprites/02_lari.png")
	sprite.hframes = 7
	sprite.vframes = 3
	sprite.scale = Vector2(0.46, 0.46)
	sprite.position.y = -12.0
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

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
	if sprite == null:
		return
	if invulnerable and int(animation_clock * 12.0) % 2 == 0:
		sprite.visible = false
	else:
		sprite.visible = true
	sprite.flip_h = facing < 0
	if not is_on_floor():
		sprite.frame = 14
	elif absf(velocity.x) > 8.0:
		sprite.frame = 7 + int(animation_clock * 8.0) % 7
	else:
		sprite.frame = 0
