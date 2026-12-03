extends StaticBody2D

func _ready() -> void:
	# Ao carregar a cena (inclusive vindo de um save), já some se estiver liberado
	if DialogueState.validade == 1:
		queue_free()

func _process(_delta: float) -> void:
	# Some na hora em que o diálogo liberar
	if DialogueState.validade == 1:
		queue_free()
