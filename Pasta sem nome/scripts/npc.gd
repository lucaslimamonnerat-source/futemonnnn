extends CharacterBody2D

const speed = 30
var perm = 1

enum {
	IDLE,
	NEW_DIR,
	MOVE
}

var current_state = IDLE
var dir = Vector2.RIGHT
var start_pos

var is_roaming = true
var is_chatting = false

var player
var player_in_chat_zone = false

func _ready():
	randomize()
	start_pos = position
	$Dialogue.dialogue_finished.connect(_on_dialogue_dialogue_finished)

func _process(_delta):
	if current_state == IDLE or current_state == NEW_DIR or is_chatting:
		$AnimatedSprite2D.play("idle")
	elif current_state == MOVE:
		if dir.x == -1:
			$AnimatedSprite2D.play("walk_w")
		elif dir.x == 1:
			$AnimatedSprite2D.play("walk_e")
		elif dir.y == -1:
			$AnimatedSprite2D.play("walk_n")
		elif dir.y == 1:
			$AnimatedSprite2D.play("walk_s")

	# Só inicia diálogo se o jogador estiver na área E não houver diálogo em andamento
	if Input.is_action_just_pressed("ui_accept") and perm and player_in_chat_zone and not is_chatting and not $Dialogue.d_active:
		print("chatting with npc")
		velocity = Vector2.ZERO
		$Dialogue.start()
		is_roaming = false
		is_chatting = true
		$AnimatedSprite2D.play("idle")
		perm = 0

func _physics_process(_delta):
	if is_roaming and not is_chatting:
		match current_state:
			IDLE:
				velocity = Vector2.ZERO
			NEW_DIR:
				dir = choose([Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN])
				velocity = Vector2.ZERO
				current_state = MOVE
			MOVE:
				velocity = dir * speed
	else:
		velocity = Vector2.ZERO

	move_and_slide()

func choose(array):
	array.shuffle()
	return array.front()

func _on_chat_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body
		player_in_chat_zone = true

func _on_chat_detection_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_chat_zone = false

func _on_timer_timeout() -> void:
	if is_chatting:
		return
	$Timer.wait_time = choose([0.5, 1, 1.5])
	current_state = choose([IDLE, NEW_DIR, MOVE])

func _on_dialogue_dialogue_finished():
	is_chatting = false
	is_roaming = true
	perm = 1
