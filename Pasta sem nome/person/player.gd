extends CharacterBody2D

@onready var ground_detector: RayCast2D = $GroundDetector
@onready var playerWalkingAudioStream = $playerandando
@onready var playerBatendoAudioStream = $playerbatendo
@export var atualPlayer = ""
const BALLOON = preload("res://dialogue/balloon/pokemon_balloon.tscn")


@export var dialogue_resource: DialogueResource
@export var dialogue_start: String = "start"

# Áudios dos terrenos
var grass_audio = preload("res://efeitosonoros/player_walking.mp3")
var concrete_audio = preload("res://efeitosonoros/12_Step_wood_03.wav")

@export var VELOCIDADE = 200
var situationAtual = "idle"
var title_size = 16
var moving = false
var input_dir
@export var podeAndar: int = 1
var matos = []
var porta_proxima = null
var interagindo = false
var batata = load("res://sprites/Inventory/Axe.png")
var cena_destino = ""

@onready var flash_light: PointLight2D = $flashLight
@onready var tocha_light = $PointLight2D
var inventory = Inv.items
@onready var actionable_finder: Area2D = $Direction/ActionableFinger
@onready var marcado: Marker2D = $Direction
var targetPosition: Vector2
var pescando = false

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	podeAndar = 1

func _ready():
	if tocha_light:
		if State.tochaTenho == false:
			tocha_light.visible = false
		else: 
			tocha_light.visible = true
	State.playerAtual = atualPlayer
	add_to_group("player")
	randomize()
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	print(">>> chegou_de_onibus = ", State.chegou_de_onibus)
	if State.chegou_de_onibus:
		State.chegou_de_onibus = false
		# deferred: roda no fim do frame, depois de qualquer outro script
		# da cena que mexa na posição do player
		_ir_para_ponto_onibus.call_deferred()

func cimaOlhar():
	$animaco.play("idleC")

func _ir_para_ponto_onibus() -> void:
	var marker = get_tree().get_first_node_in_group("spawn_onibus")
	print(">>> marker do onibus encontrado: ", marker)
	if marker:
		global_position = marker.global_position
		var cam = get_viewport().get_camera_2d()
		if cam:
			cam.reset_smoothing()

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		var actionables = actionable_finder.get_overlapping_areas()
		if actionables.is_empty():
			return
		if actionables[0].has_method("action"):
			actionables[0].action()
			if actionables[0].life == 0:
				Inv.picked(actionables[0].item_name)
				inventory = Inv.items
			return

func entrou_no_mato(mato):
	matos.append(mato)

func saiu_do_mato(mato):
	matos.erase(mato)

func tentar_encontro():
	if matos.is_empty():
		return
	for mato in matos:
		var roll = randi() % 100
		if roll < mato.chance_encontro:
			Game.player_position = global_position
			podeAndar = 0
			SceneTransition.change_scene("res://scenes/battle.tscn")
			return

func interagir_com_porta():
	interagindo = true
	podeAndar = 0
	print("Interagindo com porta: ", porta_proxima)

	if porta_proxima:
		porta_proxima.abrir_porta()
		porta_proxima.preparar_transicao()

	await get_tree().create_timer(0.3).timeout

	var destino_final = cena_destino
	if destino_final == "" and porta_proxima:
		destino_final = porta_proxima.cena_destino

	print("Trocando para cena: ", destino_final)
	if destino_final != "":
		SceneTransition.change_scene(destino_final)
	else:
		print("ERRO: Nenhuma cena de destino definida para a porta!")

func _process(delta: float) -> void:
	if tocha_light:
		if State.tochaTenho == false:
			tocha_light.visible = false
		else: 
			tocha_light.visible = true
		
	targetPosition = get_global_mouse_position()

	if Input.is_action_pressed("sair"):
		get_tree().change_scene_to_file("res://scenes/menu_start.tscn")

	if Input.is_action_just_pressed("ataque") and porta_proxima != null and not interagindo:
		interagir_com_porta()

	check_ground_type()

	if flash_light and targetPosition:
		flash_light.look_at(targetPosition)

	if pescando:
		return # não deixa nada trocar a animação de pesca

	if podeAndar == 1:
		if moving:
			return
		input_dir = Vector2.ZERO
		if Input.is_action_pressed("direita"):
			input_dir = Vector2(1,0)
			situationAtual = "idleL"
			$animaco.flip_h = false
			$animaco.play("run")
			marcado.position.x = 5
			marcado.position.y = -5
			move()
		elif Input.is_action_pressed("esquerda"):
			input_dir = Vector2(-1,0)
			situationAtual = "idleL"
			$animaco.flip_h = true
			$animaco.play("run")
			marcado.position.x = -5
			marcado.position.y = -5
			move()
		elif Input.is_action_pressed("cima"):
			input_dir = Vector2(0,-1)
			situationAtual = "idleC"
			$animaco.flip_h = false
			$animaco.play("runC")
			marcado.position.x = 0
			marcado.position.y = -12
			move()
		elif Input.is_action_pressed("baixo"):
			input_dir = Vector2(0,1)
			situationAtual = "idle"
			$animaco.flip_h = false
			$animaco.play("runB")
			marcado.position.x = 0
			marcado.position.y = 0
			move()
		else:
			if playerWalkingAudioStream.playing:
				playerWalkingAudioStream.stop()
			$animaco.play(situationAtual)
	else:
		if playerWalkingAudioStream.playing:
			playerWalkingAudioStream.stop()
		$animaco.play("idle")

	if Input.is_action_pressed("batata"):
		print(inventory)
		print(Inv.items)

func move():
	if input_dir != Vector2.ZERO:
		var colisao = move_and_collide(input_dir * title_size, true)
		if colisao:
			moving = false
			return
		moving = true

		if !playerWalkingAudioStream.playing:
			playerWalkingAudioStream.play()

		var destino = position + input_dir * title_size
		var duracao = float(title_size) / float(VELOCIDADE)

		var tween = create_tween()
		tween.tween_property(self, "position", destino, duracao)
		tween.tween_callback(move_false)
		tentar_encontro()

func move_false():
	moving = false

# Chamado pelo State.pescar() (vindo do diálogo)
func pescar(posicao: Vector2, duracao: float) -> void:
	pescando = true
	podeAndar = 0
	if playerWalkingAudioStream.playing:
		playerWalkingAudioStream.stop()
	global_position = posicao
	$animaco.flip_h = false
	$animaco.play("pesca")
	await get_tree().create_timer(duracao).timeout
	pescando = false
	$animaco.play(situationAtual)

func check_ground_type():
	if not ground_detector.is_colliding():
		return
	var collider = ground_detector.get_collider()
	if collider is TileMapLayer:
		var cell = collider.local_to_map(collider.to_local(ground_detector.get_collision_point()))
		var tile_data = collider.get_cell_tile_data(cell)
		if tile_data:
			var terrain = tile_data.get_custom_data("terrain_type")
			match terrain:
				"grass":
					update_walking_audio(grass_audio)
				"concrete":
					update_walking_audio(concrete_audio)
				_:
					pass

func update_walking_audio(new_audio):
	if playerWalkingAudioStream.stream != new_audio:
		var was_playing = playerWalkingAudioStream.playing
		playerWalkingAudioStream.stream = new_audio
		if was_playing:
			playerWalkingAudioStream.stop()
			playerWalkingAudioStream.play()

func voltar() -> void:
	podeAndar = 0 # Bloqueia o controle manual do jogador

	# Configura direção e animação para a esquerda (1 tile = title_size)
	input_dir = Vector2(-1, 0)
	situationAtual = "idleL"
	$animaco.flip_h = true
	$animaco.play("run")
	marcado.position.x = -5
	marcado.position.y = -5

	# Verifica colisão antes de mover (igual na sua função move)
	var colisao = move_and_collide(input_dir * title_size, true)
	if not colisao:
		moving = true
		if !playerWalkingAudioStream.playing:
			playerWalkingAudioStream.play()

		var destino = position + input_dir * title_size
		var duracao = float(title_size) / float(VELOCIDADE)

		var tween = create_tween()
		tween.tween_property(self, "position", destino, duracao)
		await tween.finished # Espera o passo terminar antes de seguir o diálogo

		moving = false
		if playerWalkingAudioStream.playing:
			playerWalkingAudioStream.stop()

	$animaco.play(situationAtual)


func _on_area_2d_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
