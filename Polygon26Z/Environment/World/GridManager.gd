class_name GridManager extends Node

signal pathfinding_changed

@export var world_effects_container: Node
@export var ground_layer: TileMapLayer
@export var wall_layer: TileMapLayer
var active_effects: Dictionary[Vector2i, WorldEffect] = {}
var environment_objects: Dictionary[Vector2i, EnvironmentObject] = {}
var pathfinder := GridPathfinder.new()

func _ready() -> void:
	EventBus.world_effect_expired.connect(on_world_effect_expired)
	active_effects.clear()

func update_astar_region(center_chunk: Vector2i, chunk_size: int, load_radius: int) -> void:
	if not ground_layer or not wall_layer:
		return

	var min_cell: Vector2i = (center_chunk - Vector2i(load_radius, load_radius)) * chunk_size
	var size_in_cells: int = (load_radius * 2 + 1) * chunk_size
	var new_region := Rect2i(min_cell, Vector2i(size_in_cells, size_in_cells))

	pathfinder.configure_region(new_region, ground_layer.tile_set.tile_size)

	for x in range(new_region.position.x, new_region.end.x):
		for y in range(new_region.position.y, new_region.end.y):
			var cell := Vector2i(x, y)
			if ground_layer.get_cell_source_id(cell) == -1 or wall_layer.get_cell_source_id(cell) != -1:
				pathfinder.set_cell_solid(cell, true)

	for coords in active_effects:
		if is_effect_blocking(active_effects[coords]):
			pathfinder.set_cell_solid(coords, true)

	for coords in environment_objects:
		if is_environment_object_blocking(coords):
			pathfinder.set_cell_solid(coords, true)

	pathfinding_changed.emit()

func is_environment_object_blocking(cell: Vector2i) -> bool:
	var env_obj: EnvironmentObject = environment_objects.get(cell)
	return env_obj != null and env_obj.blocks_movement

func is_cell_blocking_spells(cell: Vector2i) -> bool:
	var env_obj: EnvironmentObject = environment_objects.get(cell)
	return env_obj != null and env_obj.blocks_spells

func is_effect_blocking(effect: WorldEffect) -> bool:
	return effect != null and effect.data != null and effect.data.blocks_movement

func set_cell_solid(cell: Vector2i, solid: bool) -> void:
	pathfinder.set_cell_solid(cell, solid)

func is_cell_walkable(cell: Vector2i) -> bool:
	return pathfinder.is_cell_walkable(cell)

func world_to_grid(world_pos: Vector2) -> Vector2i:
	if not ground_layer:
		return Vector2i.ZERO
	return ground_layer.local_to_map(ground_layer.to_local(world_pos))

func grid_to_world(cell: Vector2i) -> Vector2:
	if not ground_layer:
		return Vector2.ZERO
	return ground_layer.to_global(ground_layer.map_to_local(cell))

func get_footprint_center_world(origin_cell: Vector2i, footprint: Vector2i) -> Vector2:
	var top_left: Vector2 = grid_to_world(origin_cell)
	var bottom_right: Vector2 = grid_to_world(origin_cell + footprint - Vector2i.ONE)
	return (top_left + bottom_right) * 0.5

func get_path_world(from_pos: Vector2, to_pos: Vector2) -> PackedVector2Array:
	if not pathfinder.is_ready() or not ground_layer:
		return PackedVector2Array()

	var from_cell: Vector2i = world_to_grid(from_pos)
	var to_cell: Vector2i = world_to_grid(to_pos)
	var target_is_walkable: bool = pathfinder.is_cell_walkable(to_cell)

	var cell_path: Array[Vector2i] = pathfinder.get_cell_path(from_cell, to_cell)
	if cell_path.is_empty():
		return PackedVector2Array()

	var world_path := PackedVector2Array()
	for cell in cell_path:
		world_path.append(grid_to_world(cell))

	if target_is_walkable:
		world_path[world_path.size() - 1] = to_pos

	return world_path

func get_tile_effect(grid_coords: Vector2i) -> WorldEffect:
	return active_effects.get(grid_coords)

func get_wall(grid_coords: Vector2i) -> bool:
	return wall_layer.get_cell_source_id(grid_coords) != -1

func get_ground_tile(grid_coords: Vector2i):
	return ground_layer.get_cell_tile_data(grid_coords)

func try_cast_tile_effect(effect_data: WorldEffectData, grid_coords: Vector2i) -> bool:
	if not effect_data or not effect_data.scene:
		return false
	
	if not get_ground_tile(grid_coords) or get_wall(grid_coords):
		print("Cannot cast here: invalid ground or wall!")
		return false
		
	if is_cell_blocking_spells(grid_coords):
		print("Cannot cast here: blocked by environment object!")
		return false
	
	var current_tile_effect: WorldEffect = get_tile_effect(grid_coords)
	if current_tile_effect:
		return try_mix_effects(effect_data, grid_coords)
	
	_spawn_world_effect(effect_data, grid_coords)
	return true

func try_mix_effects(new_effect_data: WorldEffectData, grid_coords: Vector2i) -> bool:
	var current_effect: WorldEffect = active_effects.get(grid_coords)
	if not current_effect or not current_effect.data:
		return false
	print("Trying to place ", new_effect_data.display_name, " on ", current_effect.get_display_name())
	if new_effect_data.id == current_effect.data.id:
		print("Refreshing original effect!")
		current_effect.restart()
		return true
	print("Mix failed")
	return false

func _spawn_world_effect(effect_data: WorldEffectData, grid_coords: Vector2i) -> void:
	var effect_instance := effect_data.scene.instantiate() as WorldEffect
	effect_instance.global_position = grid_to_world(grid_coords)
	effect_instance.setup(effect_data, grid_coords)
	world_effects_container.add_child(effect_instance)
	active_effects.set(grid_coords, effect_instance)
	
	if is_effect_blocking(effect_instance):
		set_cell_solid(grid_coords, true)
		pathfinding_changed.emit()
		
	print(effect_instance.get_display_name(), " spawned at ", grid_coords)

func on_world_effect_expired(effect_instance: WorldEffect, grid_coords: Vector2i) -> void:
	var was_blocking: bool = is_effect_blocking(effect_instance)
	if active_effects.has(grid_coords):
		active_effects.erase(grid_coords)
		
	if was_blocking and not get_wall(grid_coords) and not is_environment_object_blocking(grid_coords):
		set_cell_solid(grid_coords, false)
		pathfinding_changed.emit()
		
	print(effect_instance.get_display_name(), " expired at ", grid_coords)


func can_place_environment_object(origin_cell: Vector2i, footprint: Vector2i) -> bool:
	for x in range(footprint.x):
		for y in range(footprint.y):
			var cell: Vector2i = origin_cell + Vector2i(x, y)
			if not get_ground_tile(cell) or get_wall(cell):
				return false
			if environment_objects.has(cell) or active_effects.has(cell):
				return false
	return true

func register_environment_object(obj: EnvironmentObject, origin_cell: Vector2i) -> void:
	obj.occupied_cells.clear()
	for x in range(obj.footprint_size.x):
		for y in range(obj.footprint_size.y):
			var cell: Vector2i = origin_cell + Vector2i(x, y)
			obj.occupied_cells.append(cell)
			environment_objects[cell] = obj
			if obj.blocks_movement:
				set_cell_solid(cell, true)

	obj.destroyed.connect(unregister_environment_object)

	if obj.blocks_movement:
		pathfinding_changed.emit()

func unregister_environment_object(obj: EnvironmentObject) -> void:
	for cell in obj.occupied_cells:
		if environment_objects.get(cell) == obj:
			environment_objects.erase(cell)
		if obj.blocks_movement and not get_wall(cell):
			var effect: WorldEffect = active_effects.get(cell)
			if not is_effect_blocking(effect):
				set_cell_solid(cell, false)
	if obj.blocks_movement:
		pathfinding_changed.emit()
