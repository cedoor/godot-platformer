extends CharacterBody2D
## Snail: walks back and forth, turning at walls and edges.

signal squashed

@export var speed := 22.0

var _direction := -1.0
var _alive := true
var _time := 0.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _edge: RayCast2D = $Edge
@onready var _zone: Area2D = $Zone


func _physics_process(delta: float) -> void:
	if not _alive:
		return
	_time += delta
	velocity.x = _direction * speed
	velocity += get_gravity() * delta
	move_and_slide()
	_edge.force_raycast_update()
	if is_on_floor() and (is_on_wall() or not _edge.is_colliding()):
		_direction = -_direction
	_edge.position.x = _direction * 8.0
	_sprite.flip_h = _direction < 0.0
	_sprite.frame = int(_time * 4.0) % 2
	for body in _zone.get_overlapping_bodies():
		_touch(body)


func _touch(hedgehog: Node2D) -> void:
	if hedgehog.frozen:
		return
	# Moving down is enough: on the floor the vertical speed is zero.
	if hedgehog.velocity.y > 0.0:
		hedgehog.bounce()
		_squash()
	else:
		hedgehog.take_damage()


func _squash() -> void:
	_alive = false
	_sprite.frame = 2
	squashed.emit()
	await get_tree().create_timer(0.5).timeout
	queue_free()
