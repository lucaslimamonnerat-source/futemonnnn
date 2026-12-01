extends Area2D

## Balão de diálogo estilo Pokémon
const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")


@export var dialogue_resource: DialogueResource
@export var dialogue_start: String = "start"
@export var life = 1

#que saudades da minha prima

func _process(delta: float) -> void:
	if life != 1:
		if get_parent():
			get_parent().queue_free()

func action() -> void:
	DialogueManager.show_dialogue_balloon_scene(BALLOON, dialogue_resource, dialogue_start, [self])
