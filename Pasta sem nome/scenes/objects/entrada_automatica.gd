extends Area2D

## Cena para onde vai. Na saída, pode deixar vazio para voltar à cena anterior.
@export_file("*.tscn") var cena_destino: String = ""
## Marque se esta área está DENTRO do prédio e leva de volta para fora.
@export var eh_saida: bool = false
## Onde o player reaparece ao sair (só para a entrada de fora).
@export var marker_saida: Marker2D

var ja_ativou := false

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if ja_ativou or not body.is_in_group("player"):
		return
	ja_ativou = true   # evita disparar duas vezes

	var destino := cena_destino

	if eh_saida:
		# Saindo do prédio: volta para o ponto guardado na entrada
		Game.pending_player_position = Game.ponto_retorno
		Game.has_pending_position = true
		Game.vindo_da_casa = true
		if destino == "":
			destino = Game.cena_anterior
	else:
		# Entrando no prédio: guarda para onde voltar depois
		Game.ponto_retorno = marker_saida.global_position if marker_saida else global_position
		Game.cena_anterior = get_tree().current_scene.scene_file_path
		Game.vindo_da_casa = false

	# Trava o player para ele não continuar andando durante a troca
	body.set_physics_process(false)

	get_tree().change_scene_to_file.call_deferred(destino)
