extends StaticBody2D
## Question mark block: gives an acorn when hit from below.

signal opened

var _full := true

@onready var _sprite: Sprite2D = $Sprite
@onready var _acorn: Sprite2D = $Acorn


func hit() -> void:
	if not _full:
		return
	_full = false
	_sprite.frame = 1
	opened.emit()
	_acorn.show()
	var bump := create_tween()
	bump.tween_property(_sprite, "position:y", -5.0, 0.06)
	bump.tween_property(_sprite, "position:y", 0.0, 0.1)
	var flight := create_tween()
	flight.tween_property(_acorn, "position:y", -30.0, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	flight.tween_property(_acorn, "modulate:a", 0.0, 0.2)
