class_name BaseMovementController extends Node

@export var base_movement_speed: float = 600.0:
	set(value):
		base_movement_speed = value
		_update_current_speed()
@export var knockback_friction: float = 3000.0

@onready var body: Creature = get_parent() as Creature

var external_velocity: Vector2 = Vector2.ZERO
var current_speed: float = base_movement_speed
var _speed_multiplier: float = 1.0

func _ready() -> void:
	if body and body.status_effects_component:
		var effects_component: StatusEffectsComponent = body.status_effects_component
		_speed_multiplier = effects_component.get_stat_multiplier(StatusEffectsComponent.StatType.MOVEMENT_SPEED)
		effects_component.stat_multiplier_changed.connect(_on_stat_multiplier_changed)
	_update_current_speed()

func apply_impulse(impulse: Vector2) -> void:
	external_velocity += impulse

func _physics_process(delta: float) -> void:
	if external_velocity != Vector2.ZERO:
		external_velocity = external_velocity.move_toward(Vector2.ZERO, knockback_friction * delta)

func _on_stat_multiplier_changed(stat_type: StatusEffectsComponent.StatType, new_multiplier: float) -> void:
	if stat_type == StatusEffectsComponent.StatType.MOVEMENT_SPEED:
		_speed_multiplier = new_multiplier
		_update_current_speed()

func _update_current_speed() -> void:
	current_speed = base_movement_speed * _speed_multiplier