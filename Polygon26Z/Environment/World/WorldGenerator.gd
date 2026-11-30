class_name WorldGenerator extends Node

@export_group("References")
@export var ground_layer: TileMapLayer
@export var overlay_layer: TileMapLayer
@export var grid_manager: GridManager
@export var entities_container: Node2D

@export_group("Generation Settings")
@export var chunk_size: int = 20
@export var load_radius: int = 1

@export_group("Environment Spawning")
@export var spawn_rules: Array[EnvironmentSpawnRule] = []

@export_group("TileSet Data")
@export var ground_source_id: int = 1
@export var ground_atlas_coords: Vector2i = Vector2i.ZERO
@export var overlay_source_id: int = 2
@export var overlay_atlas_coords: Vector2i = Vector2i.ZERO

var generated_chunks: Dictionary[Vector2i, bool] = {}
var last_player_chunk: Vector2i = Vector2i(-999999, -999999)
var player: Player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	if player and grid_manager:
		var half_chunk: int = floori(chunk_size * 0.5)
		var center_cell := Vector2i(half_chunk, half_chunk)
		player.global_position = grid_manager.grid_to_world(center_cell)

func _process(_delta: float) -> void:
	if not player:
		player = get_tree().get_first_node_in_group("Player")
		if not player:
			return
	if not grid_manager:
		return

	var current_chunk: Vector2i = get_chunk_coords(player.global_position)
	if current_chunk != last_player_chunk:
		last_player_chunk = current_chunk
		update_chunks_around(current_chunk)
		grid_manager.update_astar_region(current_chunk, chunk_size, load_radius)

func get_chunk_coords(world_pos: Vector2) -> Vector2i:
	var cell: Vector2i = grid_manager.world_to_grid(world_pos)
	var cx: int = floori(float(cell.x) / chunk_size)
	var cy: int = floori(float(cell.y) / chunk_size)
	return Vector2i(cx, cy)

func update_chunks_around(center_chunk: Vector2i) -> void:
	for x in range(-load_radius, load_radius + 1):
		for y in range(-load_radius, load_radius + 1):
			var chunk_coords: Vector2i = center_chunk + Vector2i(x, y)
			if not generated_chunks.has(chunk_coords):
				generate_chunk(chunk_coords)
				generated_chunks[chunk_coords] = true

func generate_chunk(chunk_coords: Vector2i) -> void:
	var start_x: int = chunk_coords.x * chunk_size
	var start_y: int = chunk_coords.y * chunk_size

	for x in range(start_x, start_x + chunk_size):
		for y in range(start_y, start_y + chunk_size):
			var cell := Vector2i(x, y)
			if ground_layer:
				ground_layer.set_cell(cell, ground_source_id, ground_atlas_coords)
			if overlay_layer:
				overlay_layer.set_cell(cell, overlay_source_id, overlay_atlas_coords)

	# leave chunk (0, 0) empty
	if chunk_coords == Vector2i.ZERO:
		return

	populate_chunk_environment(chunk_coords)

func populate_chunk_environment(chunk_coords: Vector2i) -> void:
	if spawn_rules.is_empty() or not entities_container:
		return

	for rule in spawn_rules:
		if rule and rule.is_valid():
			_populate_rule_in_chunk(chunk_coords, rule)

func _populate_rule_in_chunk(chunk_coords: Vector2i, rule: EnvironmentSpawnRule) -> void:
	var start_x: int = chunk_coords.x * chunk_size
	var start_y: int = chunk_coords.y * chunk_size

	for x in range(start_x, start_x + chunk_size):
		for y in range(start_y, start_y + chunk_size):
			var cell := Vector2i(x, y)
			if not grid_manager.can_place_environment_object(cell, Vector2i.ONE):
				continue
			if not rule.should_spawn_at(cell):
				continue

			_try_spawn_object(rule.pick_random_scene(), cell)

func _try_spawn_object(scene: PackedScene, cell: Vector2i) -> void:
	if not scene:
		return

	var node: Node = scene.instantiate()
	var env_object := node as EnvironmentObject
	if not env_object:
		push_warning("WorldGenerator: Scene '%s' root is not an EnvironmentObject." % scene.resource_path)
		node.queue_free()
		return

	if grid_manager.can_place_environment_object(cell, env_object.footprint_size):
		entities_container.add_child(env_object)
		var center_world: Vector2 = grid_manager.get_footprint_center_world(cell, env_object.footprint_size)
		env_object.setup(center_world, cell)
		grid_manager.register_environment_object(env_object, cell)
	else:
		env_object.queue_free()
