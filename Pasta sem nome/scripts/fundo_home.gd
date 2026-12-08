extends Node2D
## Fundo da seleção: noite na floresta, com lua, estrelas, vaga-lumes e luz da fogueira

const TAM = Vector2(1280, 720)
const FOGO = Vector2(640, 470) # mesma posição do Fodareu

var _t := 0.0
var _estrelas := []
var _arvores := []
var _vagalumes := []

func _ready() -> void:
	z_index = -10
	var r = RandomNumberGenerator.new()
	r.seed = 7 # sempre o mesmo desenho
	for i in 110:
		_estrelas.append([Vector2(r.randf() * TAM.x, r.randf() * 360), r.randf() * TAU])
	# duas fileiras de pinheiros: a de trás mais clara
	for fileira in [[345.0, Color(0.07, 0.11, 0.17), 150.0], [385.0, Color(0.03, 0.06, 0.08), 200.0]]:
		for x in range(-40, 1360, 62):
			_arvores.append([x + r.randf_range(-20, 20), fileira[0], fileira[2] * r.randf_range(0.6, 1.2), fileira[1]])
	for i in 22:
		_vagalumes.append([Vector2(r.randf() * TAM.x, r.randf_range(330, 690)), r.randf() * TAU])

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	# céu em degradê
	draw_polygon(
		PackedVector2Array([Vector2.ZERO, Vector2(TAM.x, 0), Vector2(TAM.x, 380), Vector2(0, 380)]),
		PackedColorArray([Color(0.02, 0.03, 0.10), Color(0.02, 0.03, 0.10), Color(0.20, 0.10, 0.27), Color(0.20, 0.10, 0.27)]))
	for e in _estrelas:
		draw_rect(Rect2(e[0], Vector2(3, 3)), Color(1, 1, 1, 0.45 + 0.4 * sin(_t * 1.5 + e[1])))
	# lua
	for i in 4:
		draw_circle(Vector2(1070, 150), 60 + i * 18, Color(0.9, 0.9, 1.0, 0.04))
	draw_circle(Vector2(1070, 150), 55, Color(0.93, 0.92, 0.82))
	draw_circle(Vector2(1052, 136), 11, Color(0.80, 0.79, 0.72))
	draw_circle(Vector2(1088, 168), 7, Color(0.80, 0.79, 0.72))
	draw_rect(Rect2(0, 343, TAM.x, 40), Color(0.07, 0.11, 0.17))
	for a in _arvores:
		_pinheiro(a[0], a[1], a[2], a[3])
	# chão
	draw_rect(Rect2(0, 380, TAM.x, 340), Color(0.04, 0.08, 0.07))
	# brilho da fogueira, achatado no chão e tremendo
	var treme = 1.0 + 0.04 * sin(_t * 9.0) + 0.03 * sin(_t * 14.0)
	draw_set_transform(FOGO + Vector2(0, 20), 0.0, Vector2(1.0, 0.42))
	for i in 10:
		draw_circle(Vector2.ZERO, (330 - i * 28) * treme, Color(1.0, 0.5, 0.12, 0.035))
	draw_set_transform(Vector2.ZERO)
	for v in _vagalumes:
		var p = v[0] + Vector2(sin(_t * 0.6 + v[1]) * 25, cos(_t * 0.8 + v[1]) * 15)
		var brilho = 0.5 + 0.5 * sin(_t * 2.0 + v[1] * 3.0)
		draw_circle(p, 7, Color(0.8, 1.0, 0.4, 0.12 * brilho))
		draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), Color(0.9, 1.0, 0.5, brilho))

func _pinheiro(x: float, base: float, altura: float, cor: Color) -> void:
	for i in 3:
		var y = base - altura * 0.28 * i
		var largura = 48.0 - i * 10.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - largura, y), Vector2(x, y - altura * 0.45), Vector2(x + largura, y)]), cor)
