extends Area2D

signal presa


func _on_body_entered(_corpo: Node2D) -> void:
	presa.emit()
	queue_free()
