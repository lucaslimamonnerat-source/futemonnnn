extends Area2D

const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")
const MINIGAME_FOTO = preload("res://scripts/minigame_foto.gd")
const DIALOGO = "res://dialogue/corpoSeco.dialogue"

@export var player: CharacterBody2D
@export var corpo_seco: Node2D
## Altura de cada barra preta (fração da tela)
@export var altura_barra: float = 0.11
@export var zoom_cutscene: float = 3.5
## Opcional: cena para onde ir depois da fuga. Vazio = continua na floresta
@export_file("*.tscn") var cena_depois: String = "res://scenes/fuga.tscn"
## Cena aberta depois do game over
@export_file("*.tscn") var cena_game_over: String = "res://scenes/menu_start.tscn"

# static: continua valendo se a cena for recarregada
static var ja_aconteceu := false

var _barra_cima: ColorRect
var _barra_baixo: ColorRect
var _camada: CanvasLayer
var _camera: Camera2D
var _camera_player: Camera2D

func _ready() -> void:
	if ja_aconteceu:
		corpo_seco.queue_free()
		queue_free()
		return
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body != player or ja_aconteceu:
		return
	ja_aconteceu = true
	await player.iniciar_cutscene()
	player.cutscene_olhar(Vector2.UP)
	_criar_camera()
	await _mostrar_barras()

	var com_tocha: bool = State.tochaTenho
	var parte = "start" if com_tocha else "sem_tocha"
	DialogueManager.show_dialogue_balloon_scene(BALLOON, load(DIALOGO), parte, [self])
	await DialogueManager.dialogue_ended
	if com_tocha:
		await _encerrar()
	else:
		_game_over()

#region Ações chamadas pelo diálogo

func milena_aproximar() -> void:
	var destino = Vector2(corpo_seco.global_position.x, corpo_seco.global_position.y + 95)
	# a câmera enquadra os dois enquanto ela anda
	var foco = Vector2(destino.x, corpo_seco.global_position.y + 35)
	var tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_camera, "global_position", foco, 1.5)
	tween.tween_property(_camera, "zoom", Vector2.ONE * zoom_cutscene, 1.5)
	await player.cutscene_andar_ate(destino, 50.0)
	player.cutscene_olhar(Vector2.UP)
	if tween.is_running():
		await tween.finished

func corpo_seco_avancar() -> void:
	await corpo_seco.avancar_ate(player.global_position + Vector2(0, -60))

func usar_tocha() -> void:
	await player.cutscene_acender_tocha()

func corpo_seco_recuar() -> void:
	await corpo_seco.recuar_ate(corpo_seco.global_position + Vector2(0, -45))

# o corpo seco chega até ela enquanto a tela escurece (o balão fica por cima)
func ataque_final() -> void:
	var escuro = ColorRect.new()
	escuro.color = Color.BLACK
	escuro.modulate.a = 0.0
	escuro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camada.add_child(escuro)
	escuro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	create_tween().tween_property(escuro, "modulate:a", 1.0, 2.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await corpo_seco.avancar_ate(player.global_position + Vector2(0, -15))

func tirar_foto() -> void:
	var minigame = MINIGAME_FOTO.new()
	minigame.alvo = corpo_seco.find_children("*", "AnimatedSprite2D", true, false).pop_front()
	if minigame.alvo == null:
		minigame.alvo = corpo_seco
	add_child(minigame)
	await minigame.terminou
	ItemAviso.mostrar("FOTO REGISTRADA")

func milena_fugir() -> void:
	await player.cutscene_andar_ate(player.global_position + Vector2(0, 190), 170.0)

#endregion

func _game_over() -> void:
	var texto = Label.new()
	texto.text = "GAME OVER"
	texto.add_theme_font_override("font", load("res://dialogue/balloon/PressStart2P-Regular.ttf"))
	texto.add_theme_font_size_override("font_size", 48)
	texto.add_theme_color_override("font_color", Color(0.8, 0.1, 0.1))
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_camada.add_child(texto)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await get_tree().create_timer(3.0).timeout
	# deixa a cutscene e os itens da tocha prontos para uma nova partida
	ja_aconteceu = false
	Game.tochaFeita = 0
	get_tree().change_scene_to_file(cena_game_over)

func _criar_camera() -> void:
	_camera_player = get_viewport().get_camera_2d()
	_camera = Camera2D.new()
	_camera.zoom = _camera_player.zoom
	_camera.limit_left = _camera_player.limit_left
	_camera.limit_top = _camera_player.limit_top
	_camera.limit_right = _camera_player.limit_right
	_camera.limit_bottom = _camera_player.limit_bottom
	get_parent().add_child(_camera)
	_camera.global_position = _camera_player.get_screen_center_position()
	_camera.make_current()

func _mostrar_barras() -> void:
	_camada = CanvasLayer.new()
	_camada.layer = 90 # abaixo do balão (100)
	add_child(_camada)
	_barra_cima = _nova_barra(0.0)
	_barra_baixo = _nova_barra(1.0)
	var tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_barra_cima, "anchor_bottom", altura_barra, 0.8)
	tween.tween_property(_barra_baixo, "anchor_top", 1.0 - altura_barra, 0.8)
	await tween.finished

func _nova_barra(y: float) -> ColorRect:
	var barra = ColorRect.new()
	barra.color = Color.BLACK
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.anchor_right = 1.0
	barra.anchor_top = y
	barra.anchor_bottom = y
	_camada.add_child(barra)
	return barra

func _encerrar() -> void:
	if cena_depois != "":
		SceneTransition.change_scene(cena_depois)
		return
	corpo_seco.queue_free()
	player.cutscene_apagar_tocha()
	var tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_camera, "global_position", player.global_position, 0.8)
	tween.tween_property(_camera, "zoom", _camera_player.zoom, 0.8)
	tween.tween_property(_barra_cima, "anchor_bottom", 0.0, 0.8)
	tween.tween_property(_barra_baixo, "anchor_top", 1.0, 0.8)
	await tween.finished
	_camera_player.make_current()
	_camera_player.reset_smoothing()
	_camera.queue_free()
	player.terminar_cutscene()
	queue_free()
