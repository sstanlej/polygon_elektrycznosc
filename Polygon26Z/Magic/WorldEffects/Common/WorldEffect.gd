class_name WorldEffect extends Node2D

@export var progress_bar: ProgressBar
@export var duration_timer: Timer
@export var animated_sprite: AnimatedSprite2D

var data: WorldEffectData
var grid_coords: Vector2i = Vector2i.ZERO
var _is_expired: bool = false

func _ready() -> void:
	var effect_duration: float = data.duration if data else 5.0
	duration_timer.wait_time = effect_duration
	duration_timer.start()
	progress_bar.max_value = effect_duration
	if animated_sprite and animated_sprite.sprite_frames.has_animation("spawn"):
		animated_sprite.play("spawn")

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
	if animated_sprite and animated_sprite.sprite_frames.has_animation("expire"):
		animated_sprite.play("expire")
	else:
		queue_free()

func _on_timer_timeout() -> void:
	expire()

func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "spawn" and animated_sprite.sprite_frames.has_animation("active"):
		animated_sprite.play("active")
	if animated_sprite.animation == "expire":
		queue_free()
