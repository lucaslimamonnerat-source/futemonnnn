extends Node2D

const EM_PE = 0
const AGACHADO = 1

var _sprite: AnimatedSprite2D

func _ready() -> void:
	_sprite = (self as Node) as AnimatedSprite2D
	if _sprite == null:
		var achados = find_children("*", "AnimatedSprite2D", true, false)
		if achados.is_empty():
			push_error("Corpo Seco: não achei nenhum AnimatedSprite2D")
			return
		_sprite = achados[0]
	_mudar_pose(EM_PE)

func _mudar_pose(frame: int) -> void:
	if _sprite == null:
		return
	_sprite.animation = &"anim"
	_sprite.pause()
	_sprite.frame = frame

func avancar_ate(destino: Vector2) -> void:
	_mudar_pose(EM_PE)
	await _arrastar(destino, 6, 0.4)

func recuar_ate(destino: Vector2) -> void:
	_mudar_pose(AGACHADO)
	await _arrastar(destino, 6, 0.18)

# Como não há animação de andar, ele vai em "trancos", balançando de um lado pro outro
func _arrastar(destino: Vector2, passos: int, tempo_passo: float) -> void:
	var inicio = global_position
	for i in range(1, passos + 1):
		var ponto = inicio.lerp(destino, float(i) / passos)
		if i < passos:
			ponto.x += 2.0 if i % 2 == 0 else -2.0
		var tween = create_tween()
		tween.tween_property(self, "global_position", ponto, tempo_passo)
		await tween.finished
