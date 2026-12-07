extends Area2D

const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")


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
			DialogueManager.show_dialogue_balloon_scene(BALLOON, dialogue_resource, dialogue_start, [self])

	elif item_name == "Bateria":
		if State.batteryLant >= 99:
			print("ababa")
			return
		else:
			State.batteryLant += 2
	
	if get_parent():
		get_parent().queue_free()
