class_name StatusEffectArea extends Area2D

@export var effects: Array[EffectData] = []
@export_range(0.05, 5.0, 0.05, "or_greater") var refresh_interval: float = 0.5

var creatures_inside: Array[Creature] = []
var refresh_timer: float = 0.0

func _ready() -> void:
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
	if not area_exited.is_connected(_on_area_exited):
		area_exited.connect(_on_area_exited)
	set_physics_process(false)

func _physics_process(delta: float) -> void:
	refresh_timer -= delta
	if refresh_timer > 0.0:
		return

	refresh_timer = refresh_interval
	for i in range(creatures_inside.size() - 1, -1, -1):
		var creature: Creature = creatures_inside[i]
		if is_instance_valid(creature):
			apply_effects(creature)
		else:
			creatures_inside.remove_at(i)

	if creatures_inside.is_empty():
		set_physics_process(false)

func disable() -> void:
	set_deferred("monitoring", false)
	creatures_inside.clear()
	set_physics_process(false)

func apply_effects(creature: Creature) -> void:
	if not creature or not creature.status_effects_component:
		return
	for effect_data in effects:
		if effect_data:
			creature.status_effects_component.add_effect(effect_data)

func _on_area_entered(area: Area2D) -> void:
	var hurtbox := area as Hurtbox
	if not hurtbox or not hurtbox.creature:
		return

	var creature: Creature = hurtbox.creature
	if not creature in creatures_inside:
		if creatures_inside.is_empty():
			refresh_timer = refresh_interval
			set_physics_process(true)
		creatures_inside.append(creature)

	apply_effects(creature)

func _on_area_exited(area: Area2D) -> void:
	var hurtbox := area as Hurtbox
	if not hurtbox or not hurtbox.creature:
		return
	
	if hurtbox.creature in creatures_inside:
		creatures_inside.erase(hurtbox.creature)
		if creatures_inside.is_empty():
			set_physics_process(false)
