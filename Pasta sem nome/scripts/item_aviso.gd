extends CanvasLayer
## Aviso de item coletado, na parte de baixo da tela (autoload "ItemAviso").
## Uso: ItemAviso.mostrar("Pilha coletada")   |   num diálogo: do ItemAviso.mostrar("Pilha coletada")

@onready var label: Label = $Label

var tween: Tween
var fila: Array[String] = []
var tocando := false

func _ready() -> void:
	layer = 50
	label.modulate.a = 0.0

func mostrar(texto: String) -> void:
	fila.append(texto)
	if not tocando:
		_tocar_proximo()

func _tocar_proximo() -> void:
	if fila.is_empty():
		tocando = false
		return
	tocando = true
	label.text = fila.pop_front()
	label.modulate.a = 0.0
	if tween and tween.is_valid():
		tween.kill()
	tween = create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.25)
	tween.tween_interval(2.0)
	tween.tween_property(label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(_tocar_proximo)
