extends StaticBody2D
## Blocco con il punto di domanda: colpito da sotto, regala una ghianda.

signal aperto

var _pieno := true

@onready var _disegno: Sprite2D = $Disegno
@onready var _ghianda: Sprite2D = $Ghianda


func colpisci() -> void:
	if not _pieno:
		return
	_pieno = false
	_disegno.frame = 1
	aperto.emit()
	_ghianda.show()
	var salto := create_tween()
	salto.tween_property(_disegno, "position:y", -5.0, 0.06)
	salto.tween_property(_disegno, "position:y", 0.0, 0.1)
	var volo := create_tween()
	volo.tween_property(_ghianda, "position:y", -30.0, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	volo.tween_property(_ghianda, "modulate:a", 0.0, 0.2)
