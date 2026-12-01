extends StaticBody2D



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if State.validade == 1:
		queue_free()
