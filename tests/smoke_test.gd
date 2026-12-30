extends SceneTree

const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main: Node2D = MainScript.new()
	get_root().add_child(main)
	await process_frame
	main.call("_start_game")
	await process_frame
	var world: Node2D = main.get("world")
	if not _expect(world.players.size() == 2, "Both playable characters should spawn"):
		return
	if not _expect(world.total_hearts > 0, "Level one should contain collectible hearts"):
		return
	await create_timer(0.6).timeout
	var vitor: CharacterBody2D = world.players[0]
	var start_x := vitor.global_position.x
	Input.action_press("move_right")
	await create_timer(0.3).timeout
	Input.action_release("move_right")
	if not _expect(vitor.global_position.x > start_x + 20.0, "The active character should move (start=%s end=%s controlled=%s)" % [start_x, vitor.global_position.x, vitor.is_controlled]):
		return
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	Input.action_release("jump")
	if not _expect(vitor.velocity.y < 0.0, "The active character should jump (y=%s, floor=%s)" % [vitor.velocity.y, vitor.is_on_floor()]):
		return
	world.call("_switch_player")
	var lari: CharacterBody2D = world.players[1]
	lari.global_position = Vector2(200, 230)
	await create_timer(0.1).timeout
	var vitor_x := vitor.global_position.x
	Input.action_press("move_right")
	await create_timer(0.2).timeout
	Input.action_release("move_right")
	if not _expect(absf(vitor.global_position.x - vitor_x) < 1.0, "The inactive character should not follow shared input"):
		return
	if not _expect(lari.global_position.x > 220.0, "The switched character should receive movement input"):
		return
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	Input.action_release("jump")
	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")
	if not _expect(lari.velocity.y < -250.0, "Lari should be able to use her second jump"):
		return
	var heart: Area2D = world.get_tree().get_nodes_in_group("collectibles")[0]
	lari.global_position = heart.global_position
	await physics_frame
	await physics_frame
	if not _expect(world.hearts == 1, "Touching a heart should collect it"):
		return

	world.hearts = world.total_hearts
	vitor.global_position = Vector2(1680, 230)
	world.players[world.active_player].global_position = Vector2(1680, 230)
	await create_timer(0.12).timeout
	if not _expect(main.get("stage") == 1, "The first portal should advance to level two"):
		return

	world = main.get("world")
	if not _expect(world.level_index == 1, "Level two should load"):
		return
	var crate: Node2D = world.crate
	var original_crate_x := crate.position.x
	world.players[0].global_position = crate.global_position + Vector2(-24, 0)
	world.call("_interact")
	if not _expect(crate.position.x > original_crate_x, "Vitor should be able to push the crate"):
		return
	world.hearts = world.total_hearts
	crate.position.x = world.plate_x
	world.players[0].global_position = Vector2(1850, 230)
	await create_timer(0.12).timeout
	if not _expect(main.get("stage") == 2, "The second portal should advance to level three"):
		return

	world = main.get("world")
	if not _expect(world.level_index == 2, "Level three should load"):
		return
	world.hearts = world.total_hearts
	world.crate.position.x = world.plate_x
	world.players[0].global_position = Vector2(2000, 230)
	world.players[1].global_position = Vector2(1900, 230)
	await create_timer(0.12).timeout
	if not _expect(main.get("mode") == "letter", "The final cooperative portal should show the letter"):
		return
	if not _expect(main.get("best_stage") == 3, "The completed campaign should be recorded locally"):
		return
	main.queue_free()
	await process_frame
	print("PASS: movement, character switching, double jump, heart collection, crate interaction, three-level progression, final scene")
	quit(0)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("FAIL: " + message)
	quit(1)
	return false
