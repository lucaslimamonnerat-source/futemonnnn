extends Node2D

@export_file("*.tscn") var cena_destino: String = ""
@export var animacao: String = "default"

@onready var area_aparece: Area2D = $apareceseta
@onready var area_saida: Area2D = $pontoSaida
@onready var seta: AnimatedSprite2D = $AnimatedSprite2D

var saindo = false

func _ready() -> void:
	print("SETA PRONTA | destino: ", cena_destino)
	seta.visible = false
	area_aparece.body_entered.connect(_on_aparece_entrou)
	area_aparece.body_exited.connect(_on_aparece_saiu)
	area_saida.body_entered.connect(_on_saida_entrou)

func _on_aparece_entrou(body: Node2D) -> void:
	print("entrou na apareceseta: ", body.name, " | grupo player? ", body.is_in_group("player"))
	if body.is_in_group("player"):
		seta.visible = true
		seta.play(animacao)

func _on_aparece_saiu(body: Node2D) -> void:
	if body.is_in_group("player"):
		seta.visible = false
		seta.stop()

func _on_saida_entrou(body: Node2D) -> void:
	print("entrou no pontoSaida: ", body.name, " | grupo player? ", body.is_in_group("player"))
	if saindo or not body.is_in_group("player"):
		return
	if cena_destino == "":
		print("ERRO: cena_destino não definida na seta de saída!")
		return
	saindo = true
	print("tem podeAndar? ", "podeAndar" in body)
	body.podeAndar = 0
	print("chamando SceneTransition...")
	SceneTransition.change_scene(cena_destino)
