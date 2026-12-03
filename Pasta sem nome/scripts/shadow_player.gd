extends Area2D

@export var ir = ""                 # primeira cena da história
@export var personagem: String = "" # "Milena" ou "Iris" (igual ao match do save)

func _mouse_enter() -> void:
	scale = Vector2(0.22, 0.22)

func _mouse_exit() -> void:
	scale = Vector2(0.182, 0.182)
