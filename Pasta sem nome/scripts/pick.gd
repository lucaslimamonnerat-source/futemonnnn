extends Area2D

const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")
const MINIGAME = preload("res://scripts/minigame_tocha.gd")


@export var dialogue_resource: DialogueResource
@export var dialogue_start: String = "start"
var life = 0
@export var item_name: String = ""

func action() -> void:
	
	if item_name == "Machado":
		State.axe_state = 1
	elif item_name == "Graveto" or item_name == "Isqueiro" or item_name == "Trapo":
		ItemAviso.mostrar(item_name + " Adquirido")
		Game.tochaFeita += 1
		if Game.tochaFeita == 3:
			var minigame = MINIGAME.new()
			minigame.dialogo = dialogue_resource
			minigame.inicio = dialogue_start
			# vai na cena, porque este item é apagado logo em seguida
			get_tree().current_scene.add_child(minigame)

	elif item_name == "Bateria":
		if State.batteryLant >= 99:
			print("ababa")
			return
		else:
			State.batteryLant += 2
	
	if get_parent():
		get_parent().queue_free()
