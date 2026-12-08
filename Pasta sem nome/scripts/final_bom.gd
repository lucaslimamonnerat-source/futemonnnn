extends CanvasLayer

const FONTE = preload("res://dialogue/balloon/PressStart2P-Regular.ttf")

func _ready() -> void:
	layer = 110
	var fundo = ColorRect.new()
	fundo.color = Color.BLACK
	add_child(fundo)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var texto = Label.new()
	texto.text = "FINAL BOM\n\nA matéria da Milena\nvirou capa do jornal."
	texto.add_theme_font_override("font", FONTE)
	texto.add_theme_font_size_override("font_size", 24)
	texto.add_theme_constant_override("line_spacing", 16)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fundo.add_child(texto)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	fundo.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(fundo, "modulate:a", 1.0, 1.5)
	tween.tween_interval(6.0)
	await tween.finished

	# limpa o que não é zerado pelo "Novo jogo"
	DialogueState.fugiu = false
	State.tochaTenho = false
	Game.tochaFeita = 0
	load("res://scripts/cutscene_corpo_seco.gd").ja_aconteceu = false
	get_tree().change_scene_to_file("res://scenes/menu_start.tscn")
	queue_free()
