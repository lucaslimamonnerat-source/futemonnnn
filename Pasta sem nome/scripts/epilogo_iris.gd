extends Node2D
## Epílogo: a Iris perdida na floresta

const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")
const DIALOGO = "res://dialogue/epilogoIris.dialogue"
const FONTE = preload("res://dialogue/balloon/PressStart2P-Regular.ttf")
const SPRITES = "res://sprites/Iris/"
const MENU = "res://scenes/menu_start.tscn"
const LUGAR = Vector2(560, 700) # ponto do mapa onde a cena acontece

var _iris := AnimatedSprite2D.new()
var _lanterna := PointLight2D.new()
var _preto := ColorRect.new()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var fundo = Sprite2D.new()
	fundo.texture = load("res://sprites/novos/Floresta1.png")
	fundo.centered = false
	add_child(fundo)

	var noite = CanvasModulate.new()
	noite.color = Color(0.09, 0.1, 0.2)
	add_child(noite)

	_iris.sprite_frames = _criar_animacoes()
	_iris.position = LUGAR + Vector2(120, 0)
	add_child(_iris)

	# luz fraquinha em volta + facho da lanterna
	var halo = _nova_luz(_textura_halo(), 1.0)
	_iris.add_child(halo)
	_lanterna = _nova_luz(_textura_facho(), 1.6)
	_iris.add_child(_lanterna)

	var camera = Camera2D.new()
	camera.position = LUGAR + Vector2(0, 14)
	camera.zoom = Vector2.ONE * (get_viewport_rect().size.x / 213.0)
	add_child(camera)
	camera.make_current()

	var camada = CanvasLayer.new()
	camada.layer = 90 # abaixo do balão (100)
	add_child(camada)
	_preto.color = Color.BLACK
	_preto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(_preto)
	_preto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	await _cena(camada)

func _cena(camada: CanvasLayer) -> void:
	# anda para a esquerda e para
	_olhar("andar", Vector2.LEFT)
	create_tween().tween_property(_preto, "modulate:a", 0.0, 1.5)
	await _mover(LUGAR.x, 4.0)
	_olhar("parada", Vector2.LEFT)
	await _esperar(1.0)
	DialogueManager.show_dialogue_balloon_scene(BALLOON, load(DIALOGO), "perdida")
	await DialogueManager.dialogue_ended

	# ouve algo e olha pra trás
	await _esperar(1.2)
	_olhar("parada", Vector2.RIGHT)
	await _esperar(0.6)
	await _esperar(0.9)

	# susto: pulinho para trás
	var susto = _texto("!", 40, Color(1.0, 0.85, 0.3))
	camada.add_child(susto)
	susto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	susto.offset_top = -180
	susto.offset_bottom = -180
	var pulo = create_tween()
	pulo.tween_property(_iris, "position", LUGAR + Vector2(-5, -5), 0.1)
	pulo.tween_property(_iris, "position", LUGAR + Vector2(-10, 0), 0.1)
	await _esperar(0.9)
	susto.queue_free()

	# vira e corre
	_olhar("andar", Vector2.LEFT)
	_iris.speed_scale = 2.2
	await _mover(LUGAR.x - 130, 1.3)
	await _esperar(0.8)

	var tween = create_tween()
	tween.tween_property(_preto, "modulate:a", 1.0, 1.5)
	await tween.finished
	var fim = _texto("FIM", 48, Color.WHITE)
	camada.add_child(fim)
	fim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _esperar(4.0)
	get_tree().change_scene_to_file(MENU)

func _criar_animacoes() -> SpriteFrames:
	var frames = SpriteFrames.new()
	# nome, arquivo, quantidade de quadros, velocidade
	for d in [["andar_esq", "2IrisSideWalk.png", 4, 6.0], ["parada_esq", "2IrisSideIdle.png", 2, 2.0],
			["parada_dir", "2IrisSideIdle_rotated.png", 2, 2.0]]:
		frames.add_animation(d[0])
		frames.set_animation_speed(d[0], d[3])
		var folha = load(SPRITES + d[1])
		for i in d[2]:
			var quadro = AtlasTexture.new()
			quadro.atlas = folha
			quadro.region = Rect2(i * 16, 0, 16, 16)
			frames.add_frame(d[0], quadro)
	return frames

func _olhar(acao: String, direcao: Vector2) -> void:
	_iris.play(acao + ("_esq" if direcao.x < 0 else "_dir"))
	_lanterna.rotation = direcao.angle()

func _nova_luz(textura: Texture2D, energia: float) -> PointLight2D:
	var luz = PointLight2D.new()
	luz.texture = textura
	luz.energy = energia
	luz.color = Color(1.0, 0.9, 0.65)
	return luz

func _textura_halo() -> Texture2D:
	var img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for x in 64:
		for y in 64:
			var d = Vector2(x - 32, y - 32).length() / 32.0
			img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)

# cone de luz apontando para a direita a partir do centro
func _textura_facho() -> Texture2D:
	var img = Image.create(220, 220, false, Image.FORMAT_RGBA8)
	for x in 220:
		for y in 220:
			var v = Vector2(x - 110, y - 110)
			var distancia = clampf((1.0 - v.length() / 110.0) * 1.8, 0.0, 1.0)
			var abertura = clampf((0.55 - absf(v.angle())) * 5.0, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, distancia * abertura))
	return ImageTexture.create_from_image(img)

# olhos vermelhos no escuro (em outra camada para a noite não apagar)
func _criar_olhos(posicao: Vector2) -> CanvasLayer:
	var camada = CanvasLayer.new()
	camada.follow_viewport_enabled = true
	add_child(camada)
	for dx in [0, 6]:
		var olho = ColorRect.new()
		olho.color = Color(1.0, 0.1, 0.05)
		olho.position = posicao + Vector2(dx, 0)
		olho.size = Vector2(2, 2)
		camada.add_child(olho)
	return camada

func _mover(x: float, tempo: float) -> void:
	var tween = create_tween()
	tween.tween_property(_iris, "position:x", x, tempo)
	await tween.finished

func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout

func _texto(conteudo: String, tamanho: int, cor: Color) -> Label:
	var l = Label.new()
	l.text = conteudo
	l.add_theme_font_override("font", FONTE)
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
