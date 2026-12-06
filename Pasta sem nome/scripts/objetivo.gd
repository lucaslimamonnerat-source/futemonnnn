extends CanvasLayer

@onready var label_objetivo: Label = $Control/Panel/Label
@onready var label_aviso: Label = $Control/Panel/Label2

var tween: Tween

func _ready() -> void:
	label_aviso.modulate.a = 0.0
	label_objetivo.text = DialogueState.objetivo_atual
	DialogueState.objetivo_mudou.connect(_on_objetivo_mudou)

func _on_objetivo_mudou(novo_objetivo: String) -> void:
	label_objetivo.text = novo_objetivo
	mostrar_aviso()

func mostrar_aviso() -> void:
	# cancela o tween anterior se o objetivo mudar de novo rápido
	if tween and tween.is_valid():
		tween.kill()

	label_aviso.modulate.a = 0.0
	tween = create_tween()
	tween.tween_property(label_aviso, "modulate:a", 1.0, 0.3)  # aparece
	tween.tween_interval(2.0)                                   # fica na tela
	tween.tween_property(label_aviso, "modulate:a", 0.0, 0.5)  # some
