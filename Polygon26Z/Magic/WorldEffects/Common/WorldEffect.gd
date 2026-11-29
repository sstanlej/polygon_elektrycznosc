class_name WorldEffect extends Node2D

@export var progress_bar: ProgressBar
@export var duration_timer: Timer
@export var animated_sprite: AnimatedSprite2D

var data: WorldEffectData
var grid_coords: Vector2i = Vector2i.ZERO
var _is_expired: bool = false

func _ready() -> void:
	var effect_duration: float = data.duration if data else 5.0
	if duration_timer:
		if not duration_timer.timeout.is_connected(_on_timer_timeout):
			duration_timer.timeout.connect(_on_timer_timeout)
		duration_timer.wait_time = effect_duration
		duration_timer.start()

	if progress_bar:
		progress_bar.max_value = effect_duration

	if animated_sprite:
		if not animated_sprite.animation_finished.is_connected(_on_animated_sprite_2d_animation_finished):
			animated_sprite.animation_finished.connect(_on_animated_sprite_2d_animation_finished)
		if _has_animation(&"spawn"):
			animated_sprite.play(&"spawn")
		elif _has_animation(&"active"):
			animated_sprite.play(&"active")

func _process(_delta: float) -> void:
	if progress_bar and duration_timer:
		progress_bar.value = duration_timer.time_left

func setup(p_data: WorldEffectData, p_grid_coords: Vector2i) -> void:
	data = p_data
	grid_coords = p_grid_coords

func get_display_name() -> String:
	return data.display_name if data else String(name)

func restart() -> void:
	if _is_expired or not duration_timer:
		return
	duration_timer.start()

func expire() -> void:
	if _is_expired:
		return
	_is_expired = true

	if duration_timer:
		duration_timer.stop()
	if progress_bar:
		progress_bar.visible = false
	set_process(false)
	_disable_interactions()

	EventBus.world_effect_expired.emit(self, grid_coords)

	if _has_animation(&"expire"):
		animated_sprite.play(&"expire")
	else:
		queue_free()

func _has_animation(anim_name: StringName) -> bool:
	return animated_sprite != null \
		and animated_sprite.sprite_frames != null \
		and animated_sprite.sprite_frames.has_animation(anim_name)

func _disable_interactions() -> void:
	for child in get_children():
		if child is StatusEffectArea:
			child.disable()
		elif child is StaticBody2D:
			for subchild in child.get_children():
				if subchild is CollisionShape2D:
					subchild.set_deferred("disabled", true)

func _on_timer_timeout() -> void:
	expire()

func _on_animated_sprite_2d_animation_finished() -> void:
	if not animated_sprite:
		return
	match animated_sprite.animation:
		&"spawn":
			if _has_animation(&"active"):
				animated_sprite.play(&"active")
		&"expire":
			queue_free()
