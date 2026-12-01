extends Node

@warning_ignore_start("unused_signal")
signal player_health_changed(current: int, max: int)
signal player_died()
signal world_effect_expired(effect_instance: WorldEffect, grid_coords: Vector2i)
signal enemy_killed(enemy_score: int)
signal score_changed(new_score: int)