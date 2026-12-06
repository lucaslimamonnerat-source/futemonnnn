extends Node2D

# Usada só se não tiver cena anterior salva (ex.: jogo começou dentro do escritório)
@export_file("*.tscn") var cena_destino: String = ""
# Porta de fora onde o player deve aparecer nesse caso
@export var porta_retorno_padrao: String = "pprtPortas"
@export var animacao: String = "default"

@onready var area_aparece: Area2D = $apareceseta
@onready var area_saida: Area2D = $pontoSaida
@onready var seta: AnimatedSprite2D = $AnimatedSprite2D

var saindo = false

func _ready() -> void:
	seta.visible = false
	area_aparece.body_entered.connect(_on_aparece_entrou)
	area_aparece.body_exited.connect(_on_aparece_saiu)
	area_saida.body_entered.connect(_on_saida_entrou)

func _on_aparece_entrou(body: Node2D) -> void:
	if body.is_in_group("player"):
		seta.visible = true
		seta.play(animacao)

func _on_aparece_saiu(body: Node2D) -> void:
	if body.is_in_group("player"):
		seta.visible = false
		seta.stop()

func _on_saida_entrou(body: Node2D) -> void:
	if saindo or not body.is_in_group("player"):
		return

	# Volta pra cena de onde veio (igual à porta de dentro)
	var destino = Game.cena_anterior
	if destino == "":
		destino = cena_destino
		Game.cena_anterior = cena_destino
		Game.porta_retorno = porta_retorno_padrao

	if destino == "":
		print("ERRO: seta de saída sem cena de destino!")
		return

	saindo = true
	body.podeAndar = 0

	# A porta de fora (Game.porta_retorno) põe o player no Marker2D dela
	Game.vindo_da_casa = true
	Game.has_pending_position = false
	print(">>> Saindo pela seta. Voltando para ", destino, " pela porta ", Game.porta_retorno)

	SceneTransition.change_scene(destino)
