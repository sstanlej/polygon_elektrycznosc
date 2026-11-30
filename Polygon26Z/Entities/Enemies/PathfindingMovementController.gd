class_name PathfindingMovementController extends BaseMovementController

@export var waypoint_desired_distance: float = 40.0
@export var target_desired_distance: float = 40.0
@export var path_update_interval: float = 0.4
@export var sprite_faces_right: bool = true

var player: Player
var grid_manager: GridManager

var internal_velocity: Vector2 = Vector2.ZERO
var current_path: PackedVector2Array = PackedVector2Array()
var current_path_index: int = 0
var path_update_timer: float = 0.0
var last_player_grid_cell: Vector2i = Vector2i(-999999, -999999)

func _ready() -> void:
	super._ready()
	player = get_tree().get_first_node_in_group("Player")
	grid_manager = get_tree().get_first_node_in_group("GridManager")

	if grid_manager:
		grid_manager.pathfinding_changed.connect(on_pathfinding_changed)

	path_update_timer = randf_range(0.0, path_update_interval)
	await get_tree().physics_frame
	recalculate_path()

func on_pathfinding_changed() -> void:
	recalculate_path()

func _has_valid_player() -> bool:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("Player") as Player
	return is_instance_valid(player) and not player.is_queued_for_deletion()

func recalculate_path() -> void:
	if not is_instance_valid(grid_manager):
		grid_manager = get_tree().get_first_node_in_group("GridManager")
		if grid_manager and not grid_manager.pathfinding_changed.is_connected(on_pathfinding_changed):
			grid_manager.pathfinding_changed.connect(on_pathfinding_changed)

	if not _has_valid_player() or not body or not grid_manager:
		current_path.clear()
		current_path_index = 0
		return

	last_player_grid_cell = grid_manager.world_to_grid(player.global_position)
	var new_path: PackedVector2Array = grid_manager.get_path_world(body.global_position, player.global_position)
	if new_path.is_empty():
		current_path.clear()
		current_path_index = 0
		return

	current_path = new_path
	current_path_index = 0
	advance_to_next_active_waypoint()

func advance_to_next_active_waypoint() -> void:
	while current_path_index < current_path.size() - 1:
		var waypoint: Vector2 = current_path[current_path_index]
		var next_waypoint: Vector2 = current_path[current_path_index + 1]

		if body.global_position.distance_to(waypoint) <= waypoint_desired_distance:
			current_path_index += 1
			continue

		var to_wp: Vector2 = waypoint - body.global_position
		var segment: Vector2 = next_waypoint - waypoint
		if to_wp.dot(segment) < 0.0:
			current_path_index += 1
			continue

		break

func _physics_process(delta: float) -> void:
	if not body:
		return

	if not _has_valid_player():
		current_path.clear()
		current_path_index = 0
		internal_velocity = internal_velocity.move_toward(Vector2.ZERO, current_speed * 10.0 * delta)
	else:
		_update_chase_velocity(delta)

	body.velocity = internal_velocity + external_velocity
	body.move_and_slide()

	if absf(internal_velocity.x) > 1.0:
		var moving_left: bool = internal_velocity.x < 0.0
		body.set_sprite_flip_h(moving_left if sprite_faces_right else not moving_left)

	super(delta)

func _update_chase_velocity(delta: float) -> void:
	path_update_timer += delta
	var should_update: bool = false
	if path_update_timer >= path_update_interval:
		path_update_timer = 0.0
		should_update = true
	elif grid_manager:
		var current_player_cell: Vector2i = grid_manager.world_to_grid(player.global_position)
		if current_player_cell != last_player_grid_cell:
			should_update = true

	if should_update or current_path.is_empty():
		recalculate_path()

	var dist_to_player: float = body.global_position.distance_to(player.global_position)
	if dist_to_player <= target_desired_distance:
		internal_velocity = internal_velocity.move_toward(Vector2.ZERO, current_speed * 10.0 * delta)
		return

	advance_to_next_active_waypoint()

	if current_path_index < current_path.size():
		var target_position: Vector2 = current_path[current_path_index]
		if current_path_index == current_path.size() - 1:
			target_position = player.global_position

		var direction: Vector2 = (target_position - body.global_position).normalized()
		var target_velocity: Vector2 = direction * current_speed
		internal_velocity = internal_velocity.lerp(target_velocity, 1.0 - exp(-15.0 * delta))
	else:
		internal_velocity = internal_velocity.move_toward(Vector2.ZERO, current_speed * 10.0 * delta)
