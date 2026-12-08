extends CanvasLayer
## Fotografar o Corpo Seco. Não tem como errar: a mira sempre acaba parando nele.

signal terminou

const FONTE = preload("res://dialogue/balloon/PressStart2P-Regular.ttf")
const FOTOS = 3 # quantas fotos precisa tirar
const SEGUNDOS_ATE_PARAR = 5.0
const TOLERANCIA = 45.0 # distância (em pixels) que ainda conta como enquadrado
const QUADRO = Vector2(240, 260)

var alvo: Node2D

var _tela := Control.new()
var _mira := Vector2.ZERO
var _tempo := 0.0
var _tiradas := 0
var _pausa := 0.6 # evita que o ESPAÇO do diálogo já tire a foto
var _flash := 0.0
var _aviso := ""

func _ready() -> void:
	layer = 95 # acima das barras (90), abaixo do balão (100)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela.draw.connect(_desenhar)
	add_child(_tela)
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# centro do corpo agachado, na posição dele na tela
func _centro_alvo() -> Vector2:
	return alvo.get_global_transform_with_canvas() * Vector2(0, 45)

func _enquadrado() -> bool:
	return _mira.distance_to(_centro_alvo()) <= TOLERANCIA

func _process(delta: float) -> void:
	_tempo += delta
	_pausa -= delta
	_flash = maxf(_flash - delta * 2.0, 0.0)
	var forca = maxf(1.0 - _tempo / SEGUNDOS_ATE_PARAR, 0.0)
	_mira = _centro_alvo() + Vector2(sin(_tempo * 2.6) * 230.0, cos(_tempo * 1.9) * 110.0) * forca
	_tela.queue_redraw()

func _input(event: InputEvent) -> void:
	var clique = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not (clique or event.is_action_pressed("ui_accept")):
		return
	get_viewport().set_input_as_handled()
	if _pausa > 0.0 or _tiradas >= FOTOS:
		return
	if not _enquadrado():
		_aviso = "Calma, foca!"
		return
	_tiradas += 1
	_flash = 1.0
	_pausa = 0.8
	_tempo = 0.0
	_aviso = "Boa!" if _tiradas < FOTOS else "Consegui!"
	if _tiradas == FOTOS:
		await get_tree().create_timer(1.0).timeout
		terminou.emit()
		queue_free()

func _desenhar() -> void:
	var cor = Color(0.3, 1.0, 0.4) if _enquadrado() else Color.WHITE
	# cantos do visor
	for lado in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var canto = _mira + QUADRO / 2.0 * lado
		_tela.draw_line(canto, canto - Vector2(40 * lado.x, 0), cor, 5.0)
		_tela.draw_line(canto, canto - Vector2(0, 40 * lado.y), cor, 5.0)
	_tela.draw_line(_mira - Vector2(14, 0), _mira + Vector2(14, 0), cor, 3.0)
	_tela.draw_line(_mira - Vector2(0, 14), _mira + Vector2(0, 14), cor, 3.0)

	var tamanho = _tela.size
	_escrever("FOTOS %d/%d" % [_tiradas, FOTOS], 40, 18, Color.WHITE)
	_escrever(_aviso, tamanho.y - 80, 18, Color(1.0, 0.85, 0.2))
	_escrever("ESPAÇO quando ficar verde", tamanho.y - 30, 14, Color.WHITE)
	if _flash > 0.0:
		_tela.draw_rect(Rect2(Vector2.ZERO, tamanho), Color(1, 1, 1, _flash))

func _escrever(texto: String, y: float, tamanho: int, cor: Color) -> void:
	_tela.draw_string(FONTE, Vector2(0, y), texto, HORIZONTAL_ALIGNMENT_CENTER, _tela.size.x, tamanho, cor)
