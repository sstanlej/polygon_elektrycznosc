class_name GridPathfinder extends RefCounted

const INVALID_CELL := Vector2i(-999999, -999999)
const NEIGHBOR_OFFSETS: Array[Vector2i] = [
	Vector2i.UP,
	Vector2i.DOWN,
	Vector2i.LEFT,
	Vector2i.RIGHT,
	Vector2i(-1, -1),
	Vector2i(1, -1),
	Vector2i(-1, 1),
	Vector2i(1, 1),
]

var astar: AStarGrid2D

func configure_region(region: Rect2i, cell_size: Vector2i) -> void:
	if not astar:
		astar = AStarGrid2D.new()
		astar.cell_size = cell_size
		astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES

	astar.region = region
	astar.update()

func is_ready() -> bool:
	return astar != null

func is_in_bounds(cell: Vector2i) -> bool:
	return astar != null and astar.is_in_boundsv(cell)

func set_cell_solid(cell: Vector2i, solid: bool) -> void:
	if is_in_bounds(cell):
		astar.set_point_solid(cell, solid)

func is_cell_walkable(cell: Vector2i) -> bool:
	return is_in_bounds(cell) and not astar.is_point_solid(cell)

func get_closest_walkable_neighbor(target_cell: Vector2i, origin_cell: Vector2i) -> Vector2i:
	var best_cell: Vector2i = INVALID_CELL
	var min_dist: float = INF
	for offset in NEIGHBOR_OFFSETS:
		var neighbor: Vector2i = target_cell + offset
		if is_cell_walkable(neighbor):
			var dist: float = neighbor.distance_squared_to(origin_cell)
			if dist < min_dist:
				min_dist = dist
				best_cell = neighbor
	return best_cell

func get_cell_path(from_cell: Vector2i, to_cell: Vector2i) -> Array[Vector2i]:
	if not is_in_bounds(from_cell):
		return []

	var start_cell: Vector2i = from_cell
	if astar.is_point_solid(start_cell):
		start_cell = get_closest_walkable_neighbor(start_cell, to_cell)
		if start_cell == INVALID_CELL:
			return []

	var end_cell: Vector2i = to_cell
	if not is_cell_walkable(end_cell):
		end_cell = get_closest_walkable_neighbor(end_cell, start_cell)
		if end_cell == INVALID_CELL:
			return []

	var id_path: Array[Vector2i] = astar.get_id_path(start_cell, end_cell)
	# Skip the first tile if the agent is already inside it so the agent moves towards the next tile
	if id_path.size() > 1 and start_cell == from_cell:
		id_path.remove_at(0)

	return id_path
