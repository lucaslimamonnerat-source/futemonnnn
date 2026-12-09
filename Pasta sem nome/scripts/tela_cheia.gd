extends Node
## Autoload: F11 liga e desliga a tela cheia

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # funciona mesmo com o jogo pausado

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var cheia = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_FULLSCREEN)
		get_viewport().set_input_as_handled()
