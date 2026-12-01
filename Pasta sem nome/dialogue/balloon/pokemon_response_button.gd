extends Button
## Item de resposta estilo Pokémon: mostra o cursor ▶ quando está em foco.
##
## O texto é desenhado por um Label filho (em vez do próprio Button) só para
## ele receber a mesma sombrinha cinza do texto do diálogo.

@onready var cursor: TextureRect = $Cursor
@onready var label: Label = $Text


func _ready() -> void:
	# O Dialogue Manager define `text` antes de adicionar o botão na cena
	label.text = text
	text = ""
	custom_minimum_size = label.get_minimum_size() + Vector2(60, 20)
	if disabled:
		label.modulate = Color(1, 1, 1, 0.45)

	focus_entered.connect(_update_cursor)
	focus_exited.connect(_update_cursor)
	_update_cursor()


func _update_cursor() -> void:
	cursor.visible = has_focus() and not disabled
