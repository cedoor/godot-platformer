extends SceneTree
## Automated test. From the project folder:
## godot --headless --fixed-fps 60 --script res://tests/test_game.gd
## With "-- shots=FOLDER" (and without --headless) it also saves some screenshots.

var _errors := 0
var _shots := ""
var game: Node2D
var hedgehog: CharacterBody2D


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("shots="):
			_shots = arg.trim_prefix("shots=")
	_run()


func _run() -> void:
	await _new_game()
	await _wait(0.5)
	_check("stands on the ground", hedgehog.is_on_floor() and absf(hedgehog.position.y - 144.0) < 0.5)
	await _shoot("start")
	var feet := hedgehog.position.y
	Input.action_press("jump")
	var rise := 0.0
	for i in 40:
		await physics_frame
		rise = maxf(rise, feet - hedgehog.position.y)
	Input.action_release("jump")
	_check("jumps higher than 3 tiles", rise > 48.0 and rise < 64.0)

	hedgehog.position = Vector2(14 * 16 + 8, 144)
	await _wait(0.1)
	Input.action_press("jump")
	await _wait(0.5)
	Input.action_release("jump")
	_check("the block gives an acorn", game.acorns == 1)
	await _wait(0.5)
	Input.action_press("jump")
	await _wait(0.5)
	Input.action_release("jump")
	_check("the block gives only one acorn", game.acorns == 1)

	var snail := _first_snail()
	var before := _snails().size()
	hedgehog.position = snail.position + Vector2(0, -40)
	hedgehog.velocity = Vector2.ZERO
	await _wait(1.0)
	_check("squashes the snail from above", _snails().size() == before - 1 and hedgehog.hearts == 3)
	snail = _first_snail()
	hedgehog.position = snail.position
	hedgehog.velocity = Vector2.ZERO
	await _wait(0.2)
	_check("gets hurt from the side, only once", hedgehog.hearts == 2)

	hedgehog.position = Vector2(82 * 16, 250)
	await _wait(0.2)
	_check("returns to the right checkpoint after a fall", hedgehog.hearts == 1 and absf(hedgehog.position.x - (52 * 16 + 8)) < 1.0)
	hedgehog.position = Vector2(82 * 16, 250)
	await _wait(0.2)
	_check("the game stops when hearts run out", game.finished and hedgehog.frozen)

	await _new_game()
	await _autoplay()
	_check("the level can be completed", game.finished and hedgehog.hearts > 0)
	print("        acorns %d/%d, hearts %d" % [game.acorns, game.total_acorns, hedgehog.hearts])
	await _wait(0.3)
	await _shoot("goal")
	print("All good" if _errors == 0 else "Errors: %d" % _errors)
	quit(_errors)


## Runs right and jumps at walls, gaps and snails.
func _autoplay() -> void:
	var map: TileMapLayer = game.get_node("Map")
	var shot_columns := {25: "blocks", 58: "snails", 97: "platforms"}
	Input.action_press("right")
	for i in 60 * 60:
		await physics_frame
		if game.finished:
			break
		var cell := map.local_to_map(hedgehog.position + Vector2(0, -8))
		if shot_columns.has(cell.x):
			await _shoot(shot_columns[cell.x])
			shot_columns.erase(cell.x)
		if not hedgehog.is_on_floor():
			if hedgehog.velocity.y > 0.0:
				Input.action_release("jump")
			continue
		var ahead := map.local_to_map(hedgehog.position + Vector2(14, -8))
		var wall := map.get_cell_source_id(ahead) != -1
		var below := map.local_to_map(hedgehog.position + Vector2(8, 8))
		var gap := true
		for y in range(below.y, 12):
			gap = gap and map.get_cell_source_id(Vector2i(below.x, y)) == -1
		var snail := false
		for l in _snails():
			var offset: Vector2 = l.position - hedgehog.position
			snail = snail or (offset.x > 0.0 and offset.x < 34.0 and absf(offset.y) < 20.0)
		if wall or gap or snail:
			Input.action_release("jump")
			await physics_frame
			Input.action_press("jump")
	Input.action_release("right")
	Input.action_release("jump")


func _new_game() -> void:
	if game:
		game.queue_free()
		await process_frame
	game = load("res://scenes/game.tscn").instantiate()
	root.add_child(game)
	hedgehog = game.get_node("Hedgehog")


func _snails() -> Array:
	return game.get_node("Objects").get_children().filter(func(n: Node) -> bool: return n.has_signal("squashed"))


func _first_snail() -> Node2D:
	return _snails()[0]


func _shoot(shot_name: String) -> void:
	if _shots == "":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_shots.path_join(shot_name + ".png"))


func _wait(seconds: float) -> void:
	for i in int(seconds * 60.0):
		await physics_frame


func _check(what: String, passed: bool) -> void:
	print(("ok      " if passed else "FAILED  ") + what)
	if not passed:
		_errors += 1
