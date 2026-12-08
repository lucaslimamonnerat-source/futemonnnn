extends Node2D
## Montagem da fuga: cemitério -> floresta -> cidadela

const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")
const DIALOGO = "res://dialogue/fuga.dialogue"
const SPRITES = "res://sprites/novos/"
const MILENA = "res://sprites/Milena2.0/"
const CIDADES = ["res://scenes/sequenciaMilena/cidadelaDoMal.tscn", "res://scenes/cidadeladomal.tscn"]
const NOITE = Color(0.42, 0.45, 0.72)

var _fundo := Sprite2D.new()
var _milena := AnimatedSprite2D.new()
var _camera := Camera2D.new()
var _preto := ColorRect.new()

func _ready() -> void:
	_fundo.centered = false
	_fundo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_milena.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_milena.scale = Vector2.ONE * 0.187
	_milena.sprite_frames = _criar_animacoes()
	add_child(_fundo)
	add_child(_milena)
	add_child(_camera)
	_camera.make_current()

	var camada = CanvasLayer.new()
	camada.layer = 90 # abaixo do balão (100)
	add_child(camada)
	_preto.color = Color.BLACK
	_preto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(_preto)
	_preto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# imagem, centro da câmera, largura visível, altura do caminho, cor, parte do diálogo
	await _passar_por("Cemiterio.png", Vector2(160, 230), 320, 231, NOITE, "cemiterio")
	await _passar_por("CorredorFloresta.png", Vector2(160, 96), 320, 90, NOITE, "floresta")
	await _chegar_na_cidade()

func _criar_animacoes() -> SpriteFrames:
	var frames = SpriteFrames.new()
	for dados in [["run", "MilenaRightWalk.png", 4, 6.0], ["idle", "MilenaIdleRight.png", 2, 2.0]]:
		frames.add_animation(dados[0])
		frames.set_animation_speed(dados[0], dados[3])
		var folha = load(MILENA + dados[1])
		for i in dados[2]:
			var pedaco = AtlasTexture.new()
			pedaco.atlas = folha
			pedaco.region = Rect2(i * 96, 0, 96, 192)
			frames.add_frame(dados[0], pedaco)
	return frames

func _montar(imagem: String, centro: Vector2, largura: float, caminho_y: float, cor: Color) -> void:
	_fundo.texture = load(SPRITES + imagem)
	_fundo.modulate = cor
	_milena.modulate = cor.lerp(Color.WHITE, 0.4)
	_camera.position = centro
	_camera.zoom = Vector2.ONE * (get_viewport_rect().size.x / largura)
	_milena.position = Vector2(centro.x - largura / 2.0, caminho_y - 14)
	_milena.play("run")

func _escurecer(alfa: float) -> void:
	var tween = create_tween()
	tween.tween_property(_preto, "modulate:a", alfa, 0.7)
	await tween.finished

func _falar(parte: String) -> void:
	DialogueManager.show_dialogue_balloon_scene(BALLOON, load(DIALOGO), parte)
	await DialogueManager.dialogue_ended

func _correr_ate(x: float, tempo: float) -> void:
	var tween = create_tween()
	tween.tween_property(_milena, "position:x", x, tempo)
	await tween.finished

func _passar_por(imagem: String, centro: Vector2, largura: float, caminho_y: float, cor: Color, parte: String) -> void:
	_montar(imagem, centro, largura, caminho_y, cor)
	_escurecer(0.0)
	await _correr_ate(centro.x, 2.5)
	await _falar(parte)
	_escurecer(1.0)
	await _correr_ate(centro.x + largura / 2.0, 1.6)

func _chegar_na_cidade() -> void:
	_montar("cidade.png", Vector2(200, 250), 400, 232, Color.WHITE)
	_escurecer(0.0)
	await _correr_ate(200, 3.0)
	_milena.play("idle")
	await _falar("cidade")
	await _escurecer(1.0)

	DialogueState.fugiu = true
	DialogueState.objetivo_atual = "> Entregue as provas no escritório."
	for cena in CIDADES:
		if ResourceLoader.exists(cena):
			get_tree().change_scene_to_file(cena)
			return
	push_error("Fuga: não achei a cena da cidade, ajuste a lista CIDADES")
