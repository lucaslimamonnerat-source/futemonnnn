extends Area2D

## Balão de diálogo estilo Pokémon
const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")


@export var dialogue_resource: DialogueResource
@export var dialogue_start: String = "start"

func _ready() -> void:
	DialogueManager.show_dialogue_balloon_scene(BALLOON, dialogue_resource, dialogue_start, [self])
