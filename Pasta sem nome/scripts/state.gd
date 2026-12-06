extends Node

var destino_onibus := ""
var chegou_de_onibus := false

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
