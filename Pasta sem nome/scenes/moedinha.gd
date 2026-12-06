extends RichTextLabel

func _process(_delta: float) -> void:
	visible = DialogueState.mostramoeda
	text = "Moedas: " + str(State.coins_state)
