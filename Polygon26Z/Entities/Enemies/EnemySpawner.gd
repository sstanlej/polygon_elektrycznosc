class_name EnemySpawner extends Node

const MAX_POSITION_ATTEMPTS: int = 10

@export_group("References")
@export var grid_manager: GridManager
@export var entities_container: Node2D

@export_group("Spawning")
@export var enemy_scenes: Array[PackedScene] = []
@export var spawn_radius: float = 1200.0
@export var max_enemies: int = 20

@export_group("Pacing")
@export var initial_spawn_interval: float = 5.0
@export var min_spawn_interval: float = 0.8
@export var interval_decrease_per_spawn: float = 0.05

var _player: Player
var _current_interval: float = 0.0
var _spawn_timer: float = 0.0
var _alive_enemies: int = 0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("Player") as Player
	_current_interval = initial_spawn_interval
	_spawn_timer = initial_spawn_interval
	EventBus.player_died.connect(_on_player_died)

func _process(delta: float) -> void:
	if enemy_scenes.is_empty() or not grid_manager or not entities_container:
		return

	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("Player") as Player
		if not is_instance_valid(_player):
			return

	if _alive_enemies >= max_enemies:
		return

	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return

	if spawn_enemy(enemy_scenes.pick_random()):
		_current_interval = maxf(min_spawn_interval, _current_interval - interval_decrease_per_spawn)

	_spawn_timer = _current_interval

func spawn_enemy(scene: PackedScene) -> bool:
	if not scene or not entities_container or not grid_manager or not is_instance_valid(_player):
		return false

	var spawn_pos: Vector2 = _find_spawn_position()
	if spawn_pos == Vector2.INF:
		return false

	var node: Node = scene.instantiate()
	var enemy := node as Enemy
	if not enemy:
		push_warning("EnemySpawner: Scene '%s' root is not an Enemy." % scene.resource_path)
		node.queue_free()
		return false

	enemy.global_position = spawn_pos
	entities_container.add_child(enemy)
	_alive_enemies += 1

	if enemy.health_component:
		enemy.health_component.died.connect(_on_enemy_died)

	return true

func _find_spawn_position() -> Vector2:
	for i in MAX_POSITION_ATTEMPTS:
		var angle: float = randf() * TAU
		var candidate_pos: Vector2 = _player.global_position + Vector2.from_angle(angle) * spawn_radius
		var cell: Vector2i = grid_manager.world_to_grid(candidate_pos)
		if grid_manager.is_cell_walkable(cell):
			return grid_manager.grid_to_world(cell)
	return Vector2.INF

func _on_enemy_died() -> void:
	_alive_enemies = maxi(0, _alive_enemies - 1)

func _on_player_died() -> void:
	set_process(false)
