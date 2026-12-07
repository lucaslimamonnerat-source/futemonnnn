extends CharacterBody2D
## NPC controlado pelo Dialogue Manager.
## No .dialogue use:  do ir()   e   do voltar()

@export var tamanho_bloco: float = 16.0   # 1 bloco = 1 tile (16px)
@export var blocos_cima: int = 13       # quantos blocos sobe
@export var blocos_lado: int = 4          # quantos blocos anda pro lado
@export_enum("Direita:1", "Esquerda:-1") var lado: int = -1
@export var velocidade: float = 60.0      # pixels por segundo

var posicao_inicial: Vector2

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	posicao_inicial = global_position
	sprite.play("idle")

	# Registra este NPC no Dialogue Manager para o "do ir()" funcionar
	# em qualquer .dialogue enquanto a cena estiver aberta.
	if DialogueManager.has_method("_load_autoloads"):
		DialogueManager._load_autoloads() # garante que a lista já foi montada antes de adicionarmos
	if not DialogueManager.game_states.has(self):
		DialogueManager.game_states.append(self)


func _exit_tree() -> void:
	DialogueManager.game_states.erase(self)


# ---------- Chamadas do diálogo ----------

func ir() -> void:
	# Sobe e depois vai pro lado
	await _andar(Vector2.UP, blocos_cima)
	await _andar(Vector2.RIGHT * lado, blocos_lado)
	sprite.play("walk_w")
	sprite.stop()
	sprite.frame = 0


func voltar() -> void:
	# Faz o caminho inverso: volta pro lado e depois desce
	await _andar(Vector2.LEFT * lado, blocos_lado)
	await _andar(Vector2.DOWN, blocos_cima)
	global_position = posicao_inicial # garante o mesmo lugar exato
	sprite.play("idle")


# ---------- Movimento ----------

func _andar(direcao: Vector2, blocos: int) -> void:
	if blocos <= 0:
		return

	_tocar_animacao(direcao)

	var distancia := blocos * tamanho_bloco
	var destino := global_position + direcao * distancia
	var duracao := distancia / velocidade

	var tween := create_tween()
	tween.tween_property(self, "global_position", destino, duracao)
	await tween.finished


func _tocar_animacao(direcao: Vector2) -> void:
	if direcao.x > 0:
		sprite.play("walk_e")
		sprite.flip_h = true
	elif direcao.x < 0:
		sprite.play("walk_w")
	elif direcao.y < 0:
		sprite.play("walk_n")
		sprite.flip_h = false
		
	else:
		sprite.play("walk_s")
