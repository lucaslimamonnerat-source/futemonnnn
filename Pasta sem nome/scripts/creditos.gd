extends Control

const FONTE = preload("res://dialogue/balloon/PressStart2P-Regular.ttf")
const PROXIMA = "res://scenes/epilogo_iris.tscn"

# Deixe vazio para usar o nome do projeto, ou escreva o título aqui
const TITULO = "HISTORIETAS"

const VELOCIDADE = 60.0 # pixels por segundo
const PAUSA_AGRADECIMENTO = 6.0
const PAUSA_FINAL = 5.0

const AMARELO = Color(1.0, 0.85, 0.3)
const CINZA = Color(0.7, 0.7, 0.75)

const EQUIPE = [
	["Rafael Delforge", "Programador Principal\nRoteirista\nPlatinou Dark Souls"],
	["Lucas Monnerat", "Programador Auxiliar\nGame Designer\nJogador de Valorant"],
	["Luiz Gabriel", "Artista Principal\nGame Designer\nFã da Nintendo"],
]

var _saindo := false

func _ready() -> void:
	var fundo = ColorRect.new()
	fundo.color = Color.BLACK
	add_child(fundo)
	fundo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	var tela = get_viewport_rect().size
	var lista = VBoxContainer.new()
	lista.add_theme_constant_override("separation", 24)
	lista.custom_minimum_size.x = tela.x
	lista.position.y = tela.y # começa abaixo da tela
	add_child(lista)

	var titulo = TITULO if TITULO != "" else str(ProjectSettings.get_setting("application/config/name"))
	lista.add_child(_texto(titulo.to_upper(), 40, AMARELO))
	_espaco(lista, 100)
	lista.add_child(_texto("EQUIPE", 28, Color.WHITE))
	_espaco(lista, 40)
	for pessoa in EQUIPE:
		lista.add_child(_texto(pessoa[0], 24, AMARELO))
		lista.add_child(_texto(pessoa[1], 16, Color.WHITE))
		_espaco(lista, 60)
	lista.add_child(_texto("FEITO COM", 20, Color.WHITE))
	lista.add_child(_texto("Godot Engine\nDialogue Manager, de Nathan Hoad", 14, CINZA))

	# o agradecimento ocupa uma tela inteira, onde a rolagem para
	var obrigado = _texto("Obrigado por jogar!\n\nTrabalho feito como projeto\nde Jogos II do\nprofessor Victor Sassi", 24, Color.WHITE)
	obrigado.custom_minimum_size.y = tela.y
	obrigado.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_espaco(lista, 100)
	lista.add_child(obrigado)

	await get_tree().process_frame # espera o tamanho ser calculado
	await get_tree().process_frame
	var destino = -obrigado.position.y

	var tween = create_tween()
	tween.tween_property(lista, "position:y", destino, (tela.y - destino) / VELOCIDADE)
	tween.tween_interval(PAUSA_AGRADECIMENTO)
	tween.tween_property(lista, "modulate:a", 0.0, 2.0)
	tween.tween_interval(1.0)

	var final = _texto("Mas ainda tem outra história\npara contar...", 28, Color(0.8, 0.1, 0.1))
	final.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	final.modulate.a = 0.0
	add_child(final)
	final.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	tween.tween_property(final, "modulate:a", 1.0, 1.5)
	tween.tween_interval(PAUSA_FINAL)
	tween.tween_property(final, "modulate:a", 0.0, 1.5)
	await tween.finished
	_sair()

func _texto(conteudo: String, tamanho: int, cor: Color) -> Label:
	var l = Label.new()
	l.text = conteudo
	l.add_theme_font_override("font", FONTE)
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_constant_override("line_spacing", 14)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _espaco(lista: VBoxContainer, altura: float) -> void:
	var c = Control.new()
	c.custom_minimum_size.y = altura
	lista.add_child(c)

# ESC pula os créditos e vai direto para o epílogo
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_sair()

func _sair() -> void:
	if _saindo:
		return
	_saindo = true
	get_tree().change_scene_to_file(PROXIMA)
