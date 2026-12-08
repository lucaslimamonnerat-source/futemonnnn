extends Node2D

@export var escala_destaque: float = 0.42
@export var escala_canto: float = 0.18
@export var aumento_foco: float = 1.1

const FONTE = preload("res://dialogue/balloon/PressStart2P-Regular.ttf")
var aviso: CanvasLayer
@export var tempo_animacao: float = 0.15

const selecionoupersonagem = "res://efeitosonoros/personagemselecionado.mp3"
const menumudandodefoco = "res://efeitosonoros/menumudandodefoco.wav"

var personagens: Array = []
var indice_selecionado: int = 0

var audio_foco: AudioStreamPlayer
var audio_selecao: AudioStreamPlayer

var tree_ref: SceneTree

# Menu Continuar / Novo jogo
var menu: CanvasLayer
var caixa_menu: VBoxContainer
var personagem_menu: Area2D

func _ready() -> void:
	MusicManager.tocar_musica("res://musics/menustartmusic.mp3")
	tree_ref = get_tree()

	audio_foco = AudioStreamPlayer.new()
	audio_foco.stream = load(menumudandodefoco)
	add_child(audio_foco)

	audio_selecao = AudioStreamPlayer.new()
	audio_selecao.stream = load(selecionoupersonagem)
	add_child(audio_selecao)

	add_child(preload("res://scripts/fundo_home.gd").new())
	carregar_personagens(self)

	criar_textos()
	if personagens.size() > 0:
		atualizar_selecao(0)

func carregar_personagens(node: Node) -> void:
	for child in node.get_children():
		if child.name.begins_with("ShadowPlayer") and child is Area2D:
			personagens.append(child)
			child.scale = escala_de(child, false)
			if not child.disponivel:
				child.modulate = Color(0.3, 0.3, 0.38)
			child.mouse_entered.connect(_on_personagem_mouse_entered.bind(child))
			if not child.input_event.is_connected(_on_personagem_input_event.bind(child)):
				child.input_event.connect(_on_personagem_input_event.bind(child))
		if child.get_child_count() > 0:
			carregar_personagens(child)

func _unhandled_input(event: InputEvent) -> void:
	# Com o menu aberto, só X / Backspace / Esc (fecha). Setas e Enter vão para os botões.
	if menu:
		if event is InputEventKey and event.pressed and not event.echo \
				and event.physical_keycode in [KEY_X, KEY_BACKSPACE, KEY_ESCAPE]:
			fechar_menu()
			get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_X or event.physical_keycode == KEY_BACKSPACE:
			_on_voltar_pressed()
			get_viewport().set_input_as_handled()
			return

	if personagens.is_empty():
		return

	var direcao = Vector2.ZERO
	if event.is_action_pressed("ui_up") or (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_W):
		direcao = Vector2.UP
	elif event.is_action_pressed("ui_down") or (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_S):
		direcao = Vector2.DOWN
	elif event.is_action_pressed("ui_left") or (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_A):
		direcao = Vector2.LEFT
	elif event.is_action_pressed("ui_right") or (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_D):
		direcao = Vector2.RIGHT

	if direcao != Vector2.ZERO:
		encontrar_proximo_por_direcao(direcao)
		get_viewport().set_input_as_handled()

	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		ativar_personagem(personagens[indice_selecionado])

func encontrar_proximo_por_direcao(dir: Vector2) -> void:
	var atual = personagens[indice_selecionado]
	var melhor_indice = indice_selecionado
	var menor_distancia = INF
	for i in range(personagens.size()):
		if i == indice_selecionado:
			continue
		var vetor_diff = personagens[i].global_position - atual.global_position
		if vetor_diff.normalized().dot(dir) > 0.3:
			var distancia = vetor_diff.length()
			if distancia < menor_distancia:
				menor_distancia = distancia
				melhor_indice = i
	if melhor_indice != indice_selecionado:
		atualizar_selecao(melhor_indice)

func atualizar_selecao(novo_indice: int) -> void:
	if novo_indice != indice_selecionado and audio_foco.stream:
		audio_foco.play()
	if personagens.size() > indice_selecionado:
		animar_personagem(personagens[indice_selecionado], escala_de(personagens[indice_selecionado], false))
	indice_selecionado = novo_indice
	animar_personagem(personagens[indice_selecionado], escala_de(personagens[indice_selecionado], true))

func animar_personagem(personagem: Area2D, escala_alvo: Vector2) -> void:
	var tween = create_tween()
	tween.tween_property(personagem, "scale", escala_alvo, tempo_animacao).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_personagem_input_event(_viewport: Node, event: InputEvent, _shape_idx: int, personagem: Area2D) -> void:
	if menu: return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var index = personagens.find(personagem)
		if index != -1:
			atualizar_selecao(index)
			ativar_personagem(personagem)

# Agora "ativar" só abre o menu; a troca de cena acontece nos botões
func ativar_personagem(personagem: Area2D) -> void:
	if not personagem.disponivel:
		mostrar_indisponivel()
		return
	if not ("ir" in personagem) or personagem.ir == "":
		return
	personagem_menu = personagem
	State.playerAtual = personagem.personagem   # antes do has_save()!
	abrir_menu()
# ---------------- Visual ----------------

func escala_de(personagem: Area2D, focado: bool) -> Vector2:
	var base = escala_destaque if personagem.disponivel else escala_canto
	return Vector2.ONE * base * (aumento_foco if focado else 1.0)

func _on_personagem_mouse_entered(personagem: Area2D) -> void:
	if not menu:
		atualizar_selecao(personagens.find(personagem))

func criar_textos() -> void:
	criar_texto("Escolha sua história", Vector2(640, 80), 28, Color.WHITE)
	for p in personagens:
		if p.disponivel:
			criar_texto(p.personagem.to_upper(), Vector2(p.position.x, 560), 28, Color(1.0, 0.85, 0.3))
			criar_texto("Clique ou aperte ESPAÇO", Vector2(p.position.x, 610), 12, Color.WHITE)
		else:
			var cinza = Color(0.6, 0.6, 0.65)
			criar_texto(p.personagem + "\nEm breve", Vector2(p.position.x, p.position.y + 55), 12, cinza)

func criar_texto(texto: String, centro: Vector2, tamanho: int, cor: Color) -> void:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_override("font", FONTE)
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size.x = 600
	l.position = centro - Vector2(300, 0)
	add_child(l)

func mostrar_indisponivel() -> void:
	if aviso:
		return
	if audio_foco.stream:
		audio_foco.play()
	aviso = CanvasLayer.new()
	aviso.layer = 5
	add_child(aviso)
	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aviso.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var painel := PanelContainer.new()
	painel.theme = load("res://menu_tema.tres")
	centro.add_child(painel)
	var l := Label.new()
	l.text = "Indisponível por enquanto...\nMas em breve terá novidade!"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	painel.add_child(l)
	var tween = create_tween()
	tween.tween_interval(2.0)
	tween.tween_property(centro, "modulate:a", 0.0, 0.4)
	await tween.finished
	aviso.queue_free()
	aviso = null

# ---------------- Menu ----------------

func abrir_menu() -> void:
	menu = CanvasLayer.new()
	menu.layer = 10
	add_child(menu)

	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.6)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_STOP   # bloqueia cliques nos personagens
	menu.add_child(fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(centro)

	var painel := PanelContainer.new()
	painel.theme = load("res://menu_tema.tres")
	centro.add_child(painel)

	caixa_menu = VBoxContainer.new()
	caixa_menu.add_theme_constant_override("separation", 10)
	painel.add_child(caixa_menu)

	mostrar_opcoes()

func mostrar_opcoes() -> void:
	limpar_menu()
	criar_titulo(personagem_menu.personagem)
	if SistemadeSave.has_save():
		criar_botao("Continuar historia", continuar)
	criar_botao("Novo jogo", pedir_novo_jogo)
	criar_botao("Voltar", fechar_menu)
	focar_primeiro_botao()

func pedir_novo_jogo() -> void:
	if not SistemadeSave.has_save():
		novo_jogo()
		return
	limpar_menu()
	criar_titulo("Começar do zero?\nO progresso salvo de %s será apagado." % personagem_menu.personagem)
	criar_botao("Cancelar", mostrar_opcoes)
	criar_botao("Sim, novo jogo", novo_jogo)
	focar_primeiro_botao()   # foco em "Cancelar" por segurança

func continuar() -> void:
	tocar_som_de_entrada()
	SistemadeSave.load_game()

func novo_jogo() -> void:
	tocar_som_de_entrada()
	if SistemadeSave.has_save():
		DirAccess.remove_absolute(SistemadeSave.get_save_path())
	var dialogue_state = get_node_or_null("/root/DialogueState")
	if dialogue_state:
		dialogue_state.reset()
	Game.is_loading_save = false
	tree_ref.change_scene_to_file("res://scenes/" + personagem_menu.ir)

func fechar_menu() -> void:
	if menu:
		menu.queue_free()
	menu = null

func tocar_som_de_entrada() -> void:
	MusicManager.parar_musica_com_fadeout(2.0)
	if audio_selecao.stream:
		var temp_player = AudioStreamPlayer.new()
		temp_player.stream = audio_selecao.stream
		temp_player.volume_db = -4.5
		tree_ref.root.add_child(temp_player)
		temp_player.play()
		temp_player.finished.connect(temp_player.queue_free)

func limpar_menu() -> void:
	for c in caixa_menu.get_children():
		caixa_menu.remove_child(c)
		c.queue_free()

func criar_titulo(texto: String) -> void:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa_menu.add_child(l)

func criar_botao(texto: String, acao: Callable) -> void:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(240, 40)
	b.pressed.connect(acao)
	caixa_menu.add_child(b)

func focar_primeiro_botao() -> void:
	for c in caixa_menu.get_children():
		if c is Button:
			c.call_deferred("grab_focus")
			return

func _on_voltar_pressed() -> void:
	tree_ref.change_scene_to_file("res://scenes/menu_start.tscn")
