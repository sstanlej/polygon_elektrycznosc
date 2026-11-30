class_name PlayerHealthComponent extends HealthComponent

func _ready() -> void:
	health_initialized.connect(_on_health_initialized)
	health_changed.connect(_on_health_changed)
	died.connect(_on_died)
	super._ready()

func _on_health_initialized(max_hp: int) -> void:
	EventBus.player_health_changed.emit(health, max_hp)

func _on_health_changed(current_hp: int, max_hp: int) -> void:
	EventBus.player_health_changed.emit(current_hp, max_hp)

func _on_died() -> void:
	EventBus.player_died.emit()
