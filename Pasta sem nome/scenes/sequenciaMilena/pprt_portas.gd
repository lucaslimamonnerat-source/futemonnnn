extends Area2D

# ===== Configure no Inspetor =====
@export_file("*.tscn") var cena_destino: String = ""   # cena para onde a porta leva
@export var nome_animacao: String = "abrir"           # nome da animação na SpriteFrames
@export var tecla_interagir: String = "ui_accept"     # ação do Mapa de Entrada (a do Z)
@export var porta_controla_entrada: bool = true       # true = a própria porta detecta a tecla

var marker_saida: Marker2D = null
var player_perto: bool = false
var abrindo: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready():
	var cena_atual = get_tree().current_scene.scene_file_path
	print(">>> Porta de fora _ready. Cena: ", cena_atual, " | nome: ", name)

	if has_node("frentedaporta"):
		marker_saida = $frentedaporta
	elif has_node("Marker2D"):
		marker_saida = $Marker2D
	if marker_saida == null:
		print("   AVISO: nenhum Marker2D encontrado!")

	if cena_destino == "":
		print("   AVISO: cena_destino vazia! Preencha no Inspetor.")

	# Porta começa fechada
	if sprite:
		sprite.stop()
		sprite.frame = 0
		if sprite.sprite_frames and not sprite.sprite_frames.has_animation(nome_animacao):
			print("   ERRO: animação '", nome_animacao, "' não existe! Disponíveis: ",
				sprite.sprite_frames.get_animation_names())

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

	# Voltando do prédio por ESTA porta? Coloca o player no marker
	if Game.vindo_da_casa and Game.porta_retorno == name and Game.cena_anterior == cena_atual:
		call_deferred("_posicionar_player")


func _posicionar_player():
	var player = get_tree().get_first_node_in_group("player")
	if player == null or marker_saida == null:
		print("   Não consegui posicionar o player (player ou marker faltando).")
		return
	player.global_position = marker_saida.global_position
	# Evita a câmera "deslizar" do ponto antigo até o player
	for filho in player.get_children():
		if filho is Camera2D:
			filho.reset_smoothing()
	Game.vindo_da_casa = false
	Game.has_pending_position = false
	print("   Player colocado na frente da porta: ", marker_saida.global_position)


func _unhandled_input(event):
	if not porta_controla_entrada:
		return
	if player_perto and not abrindo and event.is_action_pressed(tecla_interagir):
		print(">>> Tecla de interação apertada perto da porta.")
		entrar()


func entrar():
	if cena_destino == "":
		print("   Não dá pra entrar: cena_destino vazia.")
		return
	abrindo = true
	await abrir_porta()
	preparar_transicao()
	print(">>> Trocando para: ", cena_destino)
	get_tree().change_scene_to_file(cena_destino)


func abrir_porta():
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(nome_animacao):
		sprite.sprite_frames.set_animation_loop(nome_animacao, false)
		sprite.play(nome_animacao)
		await sprite.animation_finished


func _on_body_entered(body):
	if body.is_in_group("player"):
		player_perto = true
		if "porta_proxima" in body:
			body.porta_proxima = self
		if "cena_destino" in body:
			body.cena_destino = cena_destino
		print("   Player vinculado à porta! Destino: ", cena_destino)


func _on_body_exited(body):
	if body.is_in_group("player"):
		player_perto = false
		if "porta_proxima" in body:
			body.porta_proxima = null


func preparar_transicao():
	# Guarda de onde viemos para voltar no lugar certo
	Game.cena_anterior = get_tree().current_scene.scene_file_path
	Game.porta_retorno = name
	Game.ponto_retorno = marker_saida.global_position if marker_saida else global_position
	Game.vindo_da_casa = false
	print("   Retorno salvo: cena=", Game.cena_anterior, " porta=", Game.porta_retorno)
