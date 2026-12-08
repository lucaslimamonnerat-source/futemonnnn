extends CanvasLayer
## Minigame de fabricar a tocha. Não tem como errar: tecla errada é ignorada.

const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")
const FONTE = preload("res://dialogue/balloon/PressStart2P-Regular.ttf")

# Aumente estes valores para o minigame durar mais
const APERTOS_ENROLAR = 15
const APERTOS_AMARRAR = 12
const SEGUNDOS_ACENDER = 4.0

var dialogo: DialogueResource
var inicio: String = "start"

var etapa := 0 # 0 enrolar, 1 amarrar, 2 acender, 3 pronto
var progresso := 0.0 # de 0 a 1
var _lado := "esquerda"
var _liberado := false
var _player: Node

var _titulo: Label
var _dica: Label
var _desenho: Control
var _barra: ProgressBar

func _ready() -> void:
	layer = 40 # abaixo do ItemAviso (50) e do balão (100)
	_montar_tela()
	_atualizar_textos()
	_player = get_tree().get_first_node_in_group("player")
	if _player:
		await _player.iniciar_cutscene()
	_liberado = true

func _montar_tela() -> void:
	var fundo = ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.85)
	add_child(fundo)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro = CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var caixa = VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 20)
	centro.add_child(caixa)

	_titulo = _novo_texto(24)
	caixa.add_child(_titulo)

	_desenho = Control.new()
	_desenho.custom_minimum_size = Vector2(320, 260)
	_desenho.draw.connect(_desenhar)
	caixa.add_child(_desenho)

	_barra = ProgressBar.new()
	_barra.max_value = 1.0
	_barra.step = 0.001
	_barra.show_percentage = false
	_barra.custom_minimum_size = Vector2(320, 24)
	_barra.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	caixa.add_child(_barra)

	_dica = _novo_texto(14)
	caixa.add_child(_dica)

func _novo_texto(tamanho: int) -> Label:
	var texto = Label.new()
	texto.add_theme_font_override("font", FONTE)
	texto.add_theme_font_size_override("font_size", tamanho)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return texto

func _atualizar_textos() -> void:
	match etapa:
		0:
			_titulo.text = "Enrole o trapo"
			_dica.text = "Aperte ESPAÇO várias vezes"
		1:
			_titulo.text = "Amarre bem"
			_dica.text = "Aperte ESQUERDA" if _lado == "esquerda" else "Aperte DIREITA"
		2:
			_titulo.text = "Acenda com o isqueiro"
			_dica.text = "Segure ESPAÇO"
		3:
			_titulo.text = "Tocha pronta!"
			_dica.text = ""

func _input(event: InputEvent) -> void:
	if not _liberado or etapa >= 2:
		return
	if etapa == 0 and event.is_action_pressed("ui_accept"):
		_avancar(1.0 / APERTOS_ENROLAR)
	elif etapa == 1 and event.is_action_pressed(_lado):
		_lado = "direita" if _lado == "esquerda" else "esquerda"
		_avancar(1.0 / APERTOS_AMARRAR)

func _process(delta: float) -> void:
	# soltar o botão só pausa, nunca volta
	if _liberado and etapa == 2 and Input.is_action_pressed("ui_accept"):
		_avancar(delta / SEGUNDOS_ACENDER)
	_desenho.queue_redraw()

func _avancar(quanto: float) -> void:
	progresso += quanto
	if progresso >= 0.999:
		etapa += 1
		progresso = 0.0
	_barra.value = 1.0 if etapa == 3 else progresso
	_atualizar_textos()
	if etapa == 3:
		_terminar()

func _desenhar() -> void:
	# graveto
	_desenho.draw_rect(Rect2(148, 90, 24, 170), Color(0.45, 0.28, 0.14))
	# trapo: as voltas vão aparecendo
	var voltas = 6 if etapa > 0 else int(progresso * 6)
	for i in voltas:
		_desenho.draw_rect(Rect2(132, 150 - i * 12, 56, 10), Color(0.75, 0.7, 0.58))
	# nós
	var nos = 3 if etapa > 1 else (int(progresso * 3) if etapa == 1 else 0)
	for i in nos:
		_desenho.draw_rect(Rect2(128, 98 + i * 24, 64, 4), Color(0.3, 0.18, 0.08))
	# fogo
	var fogo = 1.0 if etapa == 3 else (progresso if etapa == 2 else 0.0)
	if fogo > 0.02:
		var treme = sin(Time.get_ticks_msec() / 70.0) * 6.0
		_chama(Color(0.95, 0.4, 0.05), 44.0 * fogo, 90.0 * fogo, treme)
		_chama(Color(1.0, 0.85, 0.2), 22.0 * fogo, 50.0 * fogo, -treme)

func _chama(cor: Color, largura: float, altura: float, treme: float) -> void:
	_desenho.draw_colored_polygon(PackedVector2Array([
		Vector2(160 - largura, 92), Vector2(160 + treme, 92 - altura),
		Vector2(160 + largura, 92), Vector2(160, 104)]), cor)

func _terminar() -> void:
	_liberado = false
	State.tochaTenho = true
	await get_tree().create_timer(1.5).timeout
	if _player:
		_player.terminar_cutscene()
	if dialogo:
		DialogueManager.show_dialogue_balloon_scene(BALLOON, dialogo, inicio)
	queue_free()
