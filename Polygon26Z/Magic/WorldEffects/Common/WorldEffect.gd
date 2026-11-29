class_name WorldEffect extends Node2D

@export var progress_bar: ProgressBar
@export var duration_timer: Timer

var data: WorldEffectData
var grid_coords: Vector2i = Vector2i.ZERO
var _is_expired: bool = false

func _ready() -> void:
	var effect_duration: float = data.duration if data else 5.0
	duration_timer.wait_time = effect_duration
	duration_timer.start()
	progress_bar.max_value = effect_duration

func _process(_delta: float) -> void:
	progress_bar.value = duration_timer.time_left

func setup(p_data: WorldEffectData, p_grid_coords: Vector2i) -> void:
	data = p_data
	grid_coords = p_grid_coords

func get_display_name() -> String:
	return data.display_name if data else String(name)

func restart() -> void:
	duration_timer.start()

func expire() -> void:
	if _is_expired:
		return
	_is_expired = true
	EventBus.world_effect_expired.emit(self, grid_coords)
	queue_free()

func _on_timer_timeout() -> void:
	expire()
