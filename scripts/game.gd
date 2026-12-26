extends Node2D
## Builds the level from a text file and keeps track of acorns and hearts.
##
## # ground   = bricks   ? block with an acorn   o acorn   s snail
## P start   C checkpoint to return to after a fall (invisible)   F flag

const TILE := 16
const GRASS := Vector2i(0, 0)
const DIRT := Vector2i(1, 0)
const BRICKS := Vector2i(2, 0)
const ACORN := preload("res://scenes/acorn.tscn")
const SNAIL := preload("res://scenes/snail.tscn")
const BLOCK := preload("res://scenes/block.tscn")
const FLAG := preload("res://scenes/flag.tscn")

@export_file("*.txt") var level := "res://levels/level1.txt"

var acorns := 0
var total_acorns := 0
var finished := false
var width := 0.0
var height := 0.0
var _checkpoints: Array[Vector2] = []
var _time := 0.0
var _can_restart := false

@onready var _map: TileMapLayer = $Map
@onready var _objects: Node2D = $Objects
@onready var _hedgehog: CharacterBody2D = $Hedgehog
@onready var _sounds: Node = $Sounds
@onready var _counter: Label = $HUD/Counter
@onready var _message: Label = $HUD/Message
@onready var _hearts: TextureRect = $HUD/Hearts


func _ready() -> void:
	_build_level(FileAccess.get_file_as_string(level).strip_edges().split("\n"))
	_hedgehog.jumped.connect(_sounds.play.bind("jump"))
	_hedgehog.hurt.connect(_on_hurt)
	_hedgehog.out_of_hearts.connect(_on_out_of_hearts)
	_update_counter()


func _physics_process(delta: float) -> void:
	if finished:
		if _can_restart and Input.is_action_just_pressed("jump"):
			get_tree().reload_current_scene()
		return
	_time += delta
	_hedgehog.position.x = clampf(_hedgehog.position.x, 6.0, width - 6.0)
	if _hedgehog.position.y > height + 40.0:
		_hedgehog.fall_out(_respawn_point())


func _build_level(rows: PackedStringArray) -> void:
	width = rows[0].length() * TILE
	height = rows.size() * TILE
	for y in rows.size():
		for x in rows[y].length():
			var cell := Vector2i(x, y)
			# Bottom center of the cell: where the feet go.
			var feet := Vector2(x * TILE + TILE / 2.0, (y + 1) * TILE)
			match rows[y][x]:
				"#":
					var covered := y > 0 and rows[y - 1][x] == "#"
					_map.set_cell(cell, 0, DIRT if covered else GRASS)
				"=":
					_map.set_cell(cell, 0, BRICKS)
				"?":
					_add(BLOCK, feet).opened.connect(_on_acorn)
					total_acorns += 1
				"o":
					_add(ACORN, feet).collected.connect(_on_acorn)
					total_acorns += 1
				"s":
					_add(SNAIL, feet).squashed.connect(_sounds.play.bind("squash"))
				"F":
					_add(FLAG, feet).body_entered.connect(_on_flag)
				"P":
					_hedgehog.position = feet
					_checkpoints.append(feet)
				"C":
					_checkpoints.append(feet)
	$Hedgehog/Camera.limit_right = int(width)


func _add(scene: PackedScene, at: Vector2) -> Node2D:
	var object: Node2D = scene.instantiate()
	object.position = at
	_objects.add_child(object)
	return object


## The last checkpoint already passed.
func _respawn_point() -> Vector2:
	var best := Vector2.INF
	for point in _checkpoints:
		if best == Vector2.INF or (point.x <= _hedgehog.position.x and point.x > best.x):
			best = point
	return best


func _on_acorn() -> void:
	acorns += 1
	_sounds.play("acorn")
	_update_counter()


func _on_hurt(hearts: int) -> void:
	_sounds.play("hurt")
	_hearts.visible = hearts > 0
	_hearts.size.x = 8.0 * hearts


func _on_out_of_hearts() -> void:
	_finish("Try again?")


func _on_flag(_body: Node2D) -> void:
	if finished:
		return
	_sounds.play("win")
	_finish("You made it!\n%d of %d acorns in %d seconds" % [acorns, total_acorns, int(_time)])


func _finish(text: String) -> void:
	finished = true
	_hedgehog.frozen = true
	_message.text = text + "\nJump to restart"
	_message.show()
	# A short pause, so a jump already in progress does not restart the game.
	await get_tree().create_timer(0.8).timeout
	_can_restart = true


func _update_counter() -> void:
	_counter.text = "Acorns %d/%d" % [acorns, total_acorns]
