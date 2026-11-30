class_name Enemy extends Creature

@export var health_bar: ProgressBar

func _ready() -> void:
	if health_component:
		health_component.health_initialized.connect(_on_health_initialized)
		health_component.health_changed.connect(_on_health_changed)

func _on_health_initialized(max_health: int) -> void:
	if not health_bar:
		return
	health_bar.max_value = max_health
	health_bar.value = max_health

func _on_health_changed(current_health: int, max_health: int) -> void:
	if not health_bar:
		return
	health_bar.max_value = max_health
	health_bar.value = current_health
