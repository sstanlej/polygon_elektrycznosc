class_name StatusEffectArea extends Area2D

@export var effects: Array[EffectData] = []
@export_range(0.05, 5.0, 0.05, "or_greater") var refresh_interval: float = 0.5

var bodies_inside: Array[Node2D] = []
var refresh_timer: float = 0.0

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)
	set_physics_process(false)

func _physics_process(delta: float) -> void:
	refresh_timer -= delta
	if refresh_timer > 0.0:
		return

	refresh_timer = refresh_interval
	for i in range(bodies_inside.size() - 1, -1, -1):
		var body: Node2D = bodies_inside[i]
		if is_instance_valid(body):
			apply_effects(body)
		else:
			bodies_inside.remove_at(i)

	if bodies_inside.is_empty():
		set_physics_process(false)

func apply_effects(body: Node2D) -> void:
	var effects_component := body.get_node_or_null("StatusEffectsComponent") as StatusEffectsComponent
	if not effects_component:
		return
	for effect_data in effects:
		if effect_data:
			effects_component.add_effect(effect_data)

func _on_body_entered(body: Node2D) -> void:
	if body is not Creature:
		return

	if not body in bodies_inside:
		if bodies_inside.is_empty():
			refresh_timer = refresh_interval
			set_physics_process(true)
		bodies_inside.append(body)

	apply_effects(body)

func _on_body_exited(body: Node2D) -> void:
	if body in bodies_inside:
		bodies_inside.erase(body)
		if bodies_inside.is_empty():
			set_physics_process(false)
