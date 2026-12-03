extends Node

# Todas as variáveis que seus diálogos leem ou alteram ficam aqui
var falou_com_professor: bool = false
var missao_iniciada: bool = false
var vezes_que_conversou: int = 0
var validade = 0
var chefeFala = 0
var flags: Dictionary = {}   # coringa para flags avulsas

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
