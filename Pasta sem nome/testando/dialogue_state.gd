extends Node

# Todas as variáveis que seus diálogos leem ou alteram ficam aqui
var falou_com_professor: bool = false
var missao_iniciada: bool = false
var vezes_que_conversou: int = 0
var validade = 0
var chefeFala = 0
var aparece = false
var flags: Dictionary = {}   # coringa para flags avulsas
var mostramoeda = false
var onibusPago = false
var onibusFala = 0
var aposta = 0
var ganhou = false
var entradaCidade = 0
var objetivoAtual = ""
var casaLiberada = 0
var npcLiberado = 0
var fugiu = false # escapou do corpo seco com a foto

signal objetivo_mudou(novo_objetivo: String)

var objetivo_atual: String = "":
	set(valor):
		if valor == objetivo_atual:
			return
		objetivo_atual = valor
		objetivo_mudou.emit(valor)

func apostar(valor: int) -> void:
	# garante que aposta pelo menos 1 e no máximo o que tem
	aposta = clamp(valor, 1, State.coins_state)
	ganhou = randi() % 2 == 0   # 50% de chance
	if ganhou:
		State.coins_state += aposta
	else:
		State.coins_state -= aposta

var _defaults: Dictionary = {}

func _ready() -> void:
	# Guarda os valores iniciais para poder resetar (novo jogo / troca de personagem)
	_defaults = get_save_data()

func get_save_data() -> Dictionary:
	var data: Dictionary = {}
	for p in get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not p.name.begins_with("_"):
			data[p.name] = get(p.name)
	return data.duplicate(true)

func load_save_data(data: Dictionary) -> void:
	reset()
	for key in data:
		if key in self:
			set(key, data[key])

func reset() -> void:
	for key in _defaults:
		set(key, _defaults[key].duplicate(true) if _defaults[key] is Dictionary or _defaults[key] is Array else _defaults[key])

func mostrar_final() -> void:
	get_tree().root.add_child(load("res://scripts/final_bom.gd").new())
