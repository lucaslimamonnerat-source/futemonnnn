extends Area2D

## Balão de diálogo estilo Pokémon
const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")


@export var dialogue_resource: DialogueResource
@export var dialogue_start: String = "start"

func _ready() -> void:
	# Cada diálogo de entrada toca uma vez só por partida
	var chave = "puxar:" + dialogue_resource.resource_path + ":" + dialogue_start
	if DialogueState.flags.get(chave, false):
		return
	DialogueState.flags[chave] = true
	DialogueManager.show_dialogue_balloon_scene(BALLOON, dialogue_resource, dialogue_start, [self])
