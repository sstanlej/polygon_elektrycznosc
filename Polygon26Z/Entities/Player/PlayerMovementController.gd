class_name PlayerMovementController extends BaseMovementController

func _physics_process(delta: float) -> void:
	if not body:
		return
		
	var input_direction: Vector2 = Input.get_vector("Left", "Right", "Up", "Down").normalized()
	var move_velocity: Vector2 = input_direction * current_speed
	
	body.velocity = move_velocity + external_velocity
	body.move_and_slide()
	
	super(delta)
	
	if input_direction.x != 0:
		body.set_sprite_flip_h(input_direction.x > 0)
		
	if body.animation_player:
		if input_direction == Vector2.ZERO:
			body.animation_player.play("Idle")
		else:
			body.animation_player.play("Walk")
