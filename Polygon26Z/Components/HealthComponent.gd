class_name HealthComponent extends Node

signal health_initialized(max_health: int)
signal health_changed(current_health: int, max_health: int)
signal died

@export var max_health: int = 5

@onready var body: Node = get_parent()

var health: int

func _ready() -> void:
	health = max_health
	_emit_initial_health.call_deferred()

func take_damage(amount: int) -> void:
	if amount <= 0 or health <= 0:
		return

	health = maxi(0, health - amount)
	health_changed.emit(health, max_health)

	if health == 0:
		die()

func heal(amount: int) -> void:
	if amount <= 0 or health <= 0 or health >= max_health:
		return

	health = mini(max_health, health + amount)
	health_changed.emit(health, max_health)

func die() -> void:
	died.emit()
	if body:
		body.queue_free()

func _emit_initial_health() -> void:
	health_initialized.emit(max_health)
