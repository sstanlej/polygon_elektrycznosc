class_name EnvironmentSpawnRule extends Resource

@export var scenes: Array[PackedScene] = []
@export_range(0.0, 1.0) var spawn_chance: float = 0.04

func is_valid() -> bool:
	return not scenes.is_empty() and spawn_chance > 0.0

func should_spawn_at(_cell: Vector2i) -> bool:
	return randf() < spawn_chance

func pick_random_scene() -> PackedScene:
	if scenes.is_empty():
		return null
	return scenes.pick_random()
