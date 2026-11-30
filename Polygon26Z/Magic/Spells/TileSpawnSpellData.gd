class_name TileSpawnSpellData extends SpellData

@export var effect_data: WorldEffectData

func cast(_caster: Node2D, _target_position: Vector2, _grid_manager: GridManager) -> bool:
	if not effect_data or not effect_data.scene:
		push_warning("%s has no valid WorldEffectData!" % spell_name)
		return false
	var grid_coords: Vector2i = _grid_manager.world_to_grid(_target_position)
	return _grid_manager.try_cast_tile_effect(effect_data, grid_coords)
