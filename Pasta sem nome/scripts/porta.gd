extends Area2D

# Usada só se o jogo começar dentro do escritório (sem cena anterior salva)
@export_file("*.tscn") var cena_padrao: String = "res://scenes/sequenciaMilena/cidadelaDoMal.tscn"

var cena_destino: String = ""
var player_perto = false


func _ready():
	var cena_atual = get_tree().current_scene.scene_file_path
	print(">>> Porta de dentro _ready. Cena atual: ", cena_atual)

	# Volta para a cena de onde o player veio
	if Game.cena_anterior != "":
		cena_destino = Game.cena_anterior
	else:
		cena_destino = cena_padrao
	print("   cena_destino = ", cena_destino, " | porta de retorno = ", Game.porta_retorno)

	# Sprite da porta começa invisível
	if has_node("CasaWip"):
		$CasaWip.visible = false

	# Garante que as conexões não sejam duplicadas
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func abrir_porta():
	# Mostra o sprite só quando o player interage
	if has_node("CasaWip"):
		$CasaWip.visible = true
		if $CasaWip is AnimatedSprite2D:
			$CasaWip.play()
		print("Sprite da porta ativado/exibido.")


func _on_body_entered(body):
	print(">>> Corpo detectado na área da porta: ", body.name)
	if body.is_in_group("player"):
		player_perto = true
		body.porta_proxima = self
		body.cena_destino = cena_destino
		print("   Player vinculado à porta com sucesso! Destino: ", cena_destino)
	else:
		print("   Ignorado: O corpo não é o player.")


func _on_body_exited(body):
	if body.is_in_group("player"):
		player_perto = false
		body.porta_proxima = null
		print("   Player afastou-se da porta.")


func preparar_transicao():
	print(">>> Porta de dentro.preparar_transicao")
	# SAINDO do prédio: a porta de fora (pelo Game.porta_retorno)
	# coloca o player em cima do Marker2D dela quando a cena carregar
	Game.vindo_da_casa = true
	Game.has_pending_position = false
	print("   Voltando para ", cena_destino, " pela porta ", Game.porta_retorno)
