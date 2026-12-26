extends CharacterBody2D
## Il riccio: corre, salta, schiaccia le lumache. I numeri si cambiano anche dall'Ispettore.

signal saltato
signal ferito(cuori: int)
signal finiti_i_cuori

@export var velocita := 110.0
@export var accelerazione := 700.0
## Spinta del salto. Con questi numeri sale poco piu' di 3 mattonelle.
@export var spinta_salto := 310.0
@export var gravita_su := 900.0
@export var gravita_giu := 1200.0
## Secondi in cui si puo' ancora saltare dopo aver lasciato il bordo.
@export var tolleranza_bordo := 0.09
## Secondi per cui un salto premuto in anticipo resta valido.
@export var salto_in_anticipo := 0.1

const CADUTA_MASSIMA := 330.0
const TEMPO_INTOCCABILE := 1.5

var cuori := 3
var fermo := false  # a fine livello i comandi non rispondono
var _da_terra := 1.0  # secondi da quando ha toccato terra
var _da_premuto := 1.0  # secondi da quando e' stato premuto il salto
var _intoccabile := 0.0
var _strada := 0.0

@onready var _disegno: Sprite2D = $Disegno


func _physics_process(delta: float) -> void:
	_intoccabile = maxf(_intoccabile - delta, 0.0)
	_da_terra = 0.0 if is_on_floor() else _da_terra + delta
	_da_premuto = 0.0 if Input.is_action_just_pressed("salta") and not fermo else _da_premuto + delta

	var direzione := 0.0 if fermo else signf(Input.get_axis("sinistra", "destra"))
	velocity.x = move_toward(velocity.x, direzione * velocita, accelerazione * delta)
	if direzione != 0.0:
		_disegno.flip_h = direzione < 0.0

	velocity.y += (gravita_su if velocity.y < 0.0 else gravita_giu) * delta
	velocity.y = minf(velocity.y, CADUTA_MASSIMA)
	if _da_premuto < salto_in_anticipo and _da_terra < tolleranza_bordo:
		velocity.y = -spinta_salto
		_da_premuto = 1.0
		_da_terra = 1.0
		saltato.emit()
	# Lasciando il tasto il salto si accorcia.
	if Input.is_action_just_released("salta") and not Input.is_action_pressed("salta") and velocity.y < 0.0:
		velocity.y *= 0.45

	move_and_slide()
	for i in get_slide_collision_count():
		var urto := get_slide_collision(i)
		if urto.get_normal().y > 0.7 and urto.get_collider().has_method("colpisci"):
			urto.get_collider().colpisci()
	_anima(delta)


func rimbalza() -> void:
	velocity.y = -spinta_salto * 0.75


func fatti_male() -> void:
	if _intoccabile > 0.0 or fermo:
		return
	_intoccabile = TEMPO_INTOCCABILE
	cuori -= 1
	ferito.emit(cuori)
	if cuori <= 0:
		finiti_i_cuori.emit()
	else:
		velocity.y = -spinta_salto * 0.6


## Dopo una caduta nel vuoto: toglie un cuore e lo rimette in un punto sicuro.
func caduto(ritorno: Vector2) -> void:
	_intoccabile = 0.0
	fatti_male()
	position = ritorno
	velocity = Vector2.ZERO


func _anima(delta: float) -> void:
	_strada += absf(velocity.x) * delta
	if not is_on_floor():
		_disegno.frame = 3
	elif absf(velocity.x) > 5.0:
		_disegno.frame = 1 + int(_strada / 10.0) % 2
	else:
		_disegno.frame = 0
	# Mezzo trasparente, senza lampeggiare, finche' e' intoccabile.
	_disegno.modulate.a = 0.5 if _intoccabile > 0.0 else 1.0
