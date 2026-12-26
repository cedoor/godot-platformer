extends CharacterBody2D
## Lumaca: va avanti e indietro, si gira davanti ai muri e ai bordi.

signal schiacciata

@export var velocita := 22.0

var _verso := -1.0
var _viva := true
var _tempo := 0.0

@onready var _disegno: Sprite2D = $Disegno
@onready var _bordo: RayCast2D = $Bordo
@onready var _zona: Area2D = $Zona


func _physics_process(delta: float) -> void:
	if not _viva:
		return
	_tempo += delta
	velocity.x = _verso * velocita
	velocity += get_gravity() * delta
	move_and_slide()
	_bordo.force_raycast_update()
	if is_on_floor() and (is_on_wall() or not _bordo.is_colliding()):
		_verso = -_verso
	_bordo.position.x = _verso * 8.0
	_disegno.flip_h = _verso < 0.0
	_disegno.frame = int(_tempo * 4.0) % 2
	for corpo in _zona.get_overlapping_bodies():
		_tocca(corpo)


func _tocca(riccio: Node2D) -> void:
	if riccio.fermo:
		return
	# Basta che stia scendendo: a terra la velocita' verticale e' zero.
	if riccio.velocity.y > 0.0:
		riccio.rimbalza()
		_schiaccia()
	else:
		riccio.fatti_male()


func _schiaccia() -> void:
	_viva = false
	_disegno.frame = 2
	schiacciata.emit()
	await get_tree().create_timer(0.5).timeout
	queue_free()
