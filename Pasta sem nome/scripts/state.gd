extends Node

var destino_onibus := ""
var chegou_de_onibus := false

func pescar() -> void:
	var player = get_tree().get_first_node_in_group("player")
	var ponto = get_tree().get_first_node_in_group("ponto_pesca")
	if player == null or ponto == null:
		push_warning("pescar(): player ou ponto_pesca não encontrado")
		return
	await player.pescar(ponto.global_position, 5.0)

func esta_em(caminho: String) -> bool:
	return get_tree().current_scene.scene_file_path == caminho

func viajar_onibus(caminho: String) -> void:
	chegou_de_onibus = true
	SceneTransition.change_scene(caminho)

var coins_state = 6
var axe_state = 0
var menu_aberto: bool = false
var audiomenu_aberto: bool = false
var amazon = 0
var playerAtual = ""
var batteryLant = 100
var batteryOn = false
var carregado = true
var tochaTenho = false
