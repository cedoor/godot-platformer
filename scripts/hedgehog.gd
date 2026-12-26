extends CharacterBody2D
## The hedgehog: runs, jumps, squashes snails. The numbers can also be tuned in the Inspector.

signal jumped
signal hurt(hearts: int)
signal out_of_hearts

@export var speed := 110.0
@export var acceleration := 700.0
## Initial jump speed. With these numbers it rises a little over 3 tiles.
@export var jump_speed := 310.0
@export var gravity_up := 900.0
@export var gravity_down := 1200.0
## Seconds during which a jump still works after leaving an edge.
@export var coyote_time := 0.09
## Seconds a jump pressed too early stays valid.
@export var jump_buffer := 0.1

const MAX_FALL_SPEED := 330.0
const INVINCIBLE_TIME := 1.5

var hearts := 3
var frozen := false  # controls are ignored once the level is over
var _since_floor := 1.0  # seconds since it last touched the floor
var _since_pressed := 1.0  # seconds since jump was last pressed
var _invincible := 0.0
var _distance := 0.0

@onready var _sprite: Sprite2D = $Sprite


func _physics_process(delta: float) -> void:
	_invincible = maxf(_invincible - delta, 0.0)
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_pressed = 0.0 if Input.is_action_just_pressed("jump") and not frozen else _since_pressed + delta

	var direction := 0.0 if frozen else signf(Input.get_axis("left", "right"))
	velocity.x = move_toward(velocity.x, direction * speed, acceleration * delta)
	if direction != 0.0:
		_sprite.flip_h = direction < 0.0

	velocity.y += (gravity_up if velocity.y < 0.0 else gravity_down) * delta
	velocity.y = minf(velocity.y, MAX_FALL_SPEED)
	if _since_pressed < jump_buffer and _since_floor < coyote_time:
		velocity.y = -jump_speed
		_since_pressed = 1.0
		_since_floor = 1.0
		jumped.emit()
	# Releasing the button early makes the jump shorter.
	if Input.is_action_just_released("jump") and not Input.is_action_pressed("jump") and velocity.y < 0.0:
		velocity.y *= 0.45

	move_and_slide()
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		if collision.get_normal().y > 0.7 and collision.get_collider().has_method("hit"):
			collision.get_collider().hit()
	_animate(delta)


func bounce() -> void:
	velocity.y = -jump_speed * 0.75


func take_damage() -> void:
	if _invincible > 0.0 or frozen:
		return
	_invincible = INVINCIBLE_TIME
	hearts -= 1
	hurt.emit(hearts)
	if hearts <= 0:
		out_of_hearts.emit()
	else:
		velocity.y = -jump_speed * 0.6


## After falling into a pit: takes a heart and moves it back to a safe spot.
func fall_out(respawn_point: Vector2) -> void:
	_invincible = 0.0
	take_damage()
	position = respawn_point
	velocity = Vector2.ZERO


func _animate(delta: float) -> void:
	_distance += absf(velocity.x) * delta
	if not is_on_floor():
		_sprite.frame = 3
	elif absf(velocity.x) > 5.0:
		_sprite.frame = 1 + int(_distance / 10.0) % 2
	else:
		_sprite.frame = 0
	# Half transparent, without flashing, while invincible.
	_sprite.modulate.a = 0.5 if _invincible > 0.0 else 1.0
