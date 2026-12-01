extends CanvasLayer
## Balão de diálogo estilo Pokémon (pixel art) para o Dialogue Manager.
## Mesma API do example_balloon do addon, só que com visual próprio.

## O recurso de diálogo (.dialogue)
@export var dialogue_resource: DialogueResource

## Começar de um cue específico quando o balão é usado como nó numa cena
@export var start_from_cue: String = ""

## Se estiver rodando como nó numa cena, inicia o diálogo sozinho
@export var auto_start: bool = false

## Bloqueia os outros inputs enquanto o balão estiver aberto
@export var will_block_other_input: bool = true

## Ação usada para avançar o diálogo
@export var next_action: StringName = &"ui_accept"

## Ação usada para pular a digitação do texto (no seu projeto, "voltar" = tecla X).
## Se a ação não existir, só o botão de avançar (e o clique) pulam a digitação.
@export var skip_action: StringName = &"voltar"

## Trava o movimento do player (player.podeAndar) enquanto o balão está aberto
@export var freeze_player: bool = true

@onready var audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer
@onready var sfx_cursor: AudioStreamPlayer = %SfxCursor
@onready var sfx_confirm: AudioStreamPlayer = %SfxConfirm

## A base do balão
@onready var balloon: Control = %Balloon

## A caixinha com o nome de quem está falando
@onready var name_panel: Control = %NamePanel
@onready var character_label: Label = %CharacterLabel

## O texto do diálogo (com efeito de digitação)
@onready var dialogue_label: DialogueLabel = %DialogueLabel

## O menu de respostas (estilo caixa SIM/NÃO do Pokémon)
@onready var responses_panel: Control = %ResponsesPanel
@onready var responses_menu: DialogueResponsesMenu = %ResponsesMenu

## A setinha ▼ que indica que dá pra avançar
@onready var progress: Control = %Progress

## Estados temporários do jogo
var temporary_game_states: Array = []

## Está esperando o jogador apertar o botão?
var is_waiting_for_input: bool = false

## Está rodando uma mutação longa e o balão deve esconder?
var will_hide_balloon: bool = false

## Variáveis efêmeras
var locals: Dictionary = {}

var _locale: String = TranslationServer.get_locale()
var _player: Node = null
var _froze_player: bool = false

## A linha atual
var dialogue_line: DialogueLine:
	set(value):
		if value:
			dialogue_line = value
			apply_dialogue_line()
		else:
			# O diálogo acabou, então fecha o balão
			_release_player()
			if owner == null:
				queue_free()
			else:
				hide()
	get:
		return dialogue_line

## Timer para atrasar o esconder do balão durante uma mutação
var mutation_cooldown: Timer = Timer.new()


func _ready() -> void:
	balloon.hide()
	Engine.get_singleton("DialogueManager").mutated.connect(_on_mutated)

	# Se o menu de respostas não tiver uma ação definida, usa a do balão
	if responses_menu.next_action.is_empty():
		responses_menu.next_action = next_action
	responses_menu.response_focused.connect(_on_responses_menu_response_focused)

	mutation_cooldown.timeout.connect(_on_mutation_cooldown_timeout)
	add_child(mutation_cooldown)

	if auto_start:
		if not is_instance_valid(dialogue_resource):
			assert(false, DMConstants.get_error_message(DMConstants.ERR_MISSING_RESOURCE_FOR_AUTOSTART))
		start()


func _process(_delta: float) -> void:
	if is_instance_valid(dialogue_line):
		progress.visible = not dialogue_label.is_typing and dialogue_line.responses.size() == 0 and not dialogue_line.has_tag("voice")
		# A setinha ▼ pula 1 "pixel" (4px) de tempos em tempos, igual nos jogos
		progress.position.y = 4.0 if int(Time.get_ticks_msec() / 350) % 2 == 0 else 0.0


func _unhandled_input(_event: InputEvent) -> void:
	# Só o balão pode tratar input enquanto estiver aparecendo
	if will_block_other_input:
		get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	_release_player()


func _notification(what: int) -> void:
	## Detecta mudança de idioma e atualiza a linha atual
	if what == NOTIFICATION_TRANSLATION_CHANGED and _locale != TranslationServer.get_locale() and is_instance_valid(dialogue_label):
		_locale = TranslationServer.get_locale()
		var visible_ratio: float = dialogue_label.visible_ratio
		await dialogue_line.refresh()
		if visible_ratio < 1:
			dialogue_label.skip_typing()


## Começa um diálogo
func start(with_dialogue_resource: DialogueResource = null, cue: String = "", extra_game_states: Array = []) -> void:
	temporary_game_states = [self] + extra_game_states
	is_waiting_for_input = false
	if is_instance_valid(with_dialogue_resource):
		dialogue_resource = with_dialogue_resource
	if not cue.is_empty():
		start_from_cue = cue
	_freeze_player()
	dialogue_line = await dialogue_resource.get_next_dialogue_line(start_from_cue, temporary_game_states)
	show()


## Aplica a nova [DialogueLine] no balão
func apply_dialogue_line() -> void:
	mutation_cooldown.stop()

	progress.hide()
	is_waiting_for_input = false
	balloon.focus_mode = Control.FOCUS_ALL
	balloon.grab_focus()

	# A caixinha de nome só aparece se tiver alguém falando
	name_panel.visible = not dialogue_line.character.is_empty()
	character_label.text = tr(dialogue_line.character, "dialogue")

	dialogue_label.hide()
	dialogue_label.dialogue_line = dialogue_line

	responses_panel.hide()
	responses_menu.hide()
	responses_menu.responses = dialogue_line.responses

	# Mostra o balão
	balloon.show()
	will_hide_balloon = false

	dialogue_label.show()
	if not dialogue_line.text.is_empty():
		dialogue_label.type_out()
		await dialogue_label.finished_typing

	# Espera a próxima linha
	if dialogue_line.has_tag("voice"):
		audio_stream_player.stream = load(dialogue_line.get_tag_value("voice"))
		audio_stream_player.play()
		await audio_stream_player.finished
		next(dialogue_line.next_id)
	elif dialogue_line.responses.size() > 0:
		balloon.focus_mode = Control.FOCUS_NONE
		responses_panel.show()
		responses_menu.show()
	elif dialogue_line.time != "":
		var time: float = dialogue_line.text.length() * 0.02 if dialogue_line.time == "auto" else dialogue_line.time.to_float()
		await get_tree().create_timer(time).timeout
		next(dialogue_line.next_id)
	else:
		is_waiting_for_input = true
		balloon.focus_mode = Control.FOCUS_ALL
		balloon.grab_focus()


## Vai para a próxima linha
func next(next_id: String) -> void:
	dialogue_line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)


#region Player

func _freeze_player() -> void:
	if not freeze_player or _froze_player:
		return
	_player = get_tree().get_first_node_in_group("player")
	# Só trava se o player estava livre (assim não destrava quem já estava travado por outro motivo)
	if is_instance_valid(_player) and "podeAndar" in _player and _player.podeAndar == 1:
		_player.podeAndar = 0
		_froze_player = true


func _release_player() -> void:
	if not _froze_player:
		return
	_froze_player = false
	if is_instance_valid(_player):
		_player.podeAndar = 1

#endregion


#region Signals

func _on_mutation_cooldown_timeout() -> void:
	if will_hide_balloon:
		will_hide_balloon = false
		balloon.hide()


func _on_mutated(mutation: Dictionary) -> void:
	if not mutation.is_inline:
		is_waiting_for_input = false
		will_hide_balloon = true
		mutation_cooldown.start(0.1)


func _on_balloon_gui_input(event: InputEvent) -> void:
	# Pula a digitação do texto (clique, botão de pular ou o próprio botão de avançar)
	if dialogue_label.is_typing:
		var mouse_was_clicked: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()
		var skip_button_was_pressed: bool = (InputMap.has_action(skip_action) and event.is_action_pressed(skip_action)) or event.is_action_pressed(next_action)
		if mouse_was_clicked or skip_button_was_pressed:
			get_viewport().set_input_as_handled()
			dialogue_label.skip_typing()
			return

	if not is_waiting_for_input: return
	if dialogue_line.responses.size() > 0: return

	# Sem opções de resposta, o próprio balão é o que se clica
	get_viewport().set_input_as_handled()

	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		next(dialogue_line.next_id)
	elif event.is_action_pressed(next_action) and get_viewport().gui_get_focus_owner() == balloon:
		next(dialogue_line.next_id)


func _on_responses_menu_response_focused(_response: Variant) -> void:
	sfx_cursor.play()


func _on_responses_menu_response_selected(response: DialogueResponse) -> void:
	sfx_confirm.play()
	next(response.next_id)

#endregion
