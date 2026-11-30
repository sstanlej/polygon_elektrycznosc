class_name WindArea extends StatusEffectArea

@export var launch_force: float = 1000
var is_triggered: bool = false

func _physics_process(_delta: float) -> void:
	pass

func _on_area_entered(area: Area2D) -> void:
	var hurtbox := area as Hurtbox
	if not hurtbox or not hurtbox.creature or is_triggered:
		return

	var creature: Creature = hurtbox.creature
	is_triggered = true

	creatures_inside.append(creature)
	apply_effects(creature)
	if creature.movement_controller:
		var dir: Vector2 = [Vector2.UP, Vector2.DOWN, Vector2.RIGHT, Vector2.LEFT].pick_random()
		creature.movement_controller.apply_impulse(dir * launch_force)
	var world_effect := get_parent() as WorldEffect
	if world_effect:
		world_effect.expire()