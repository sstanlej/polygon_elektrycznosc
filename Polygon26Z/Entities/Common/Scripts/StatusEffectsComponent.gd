class_name StatusEffectsComponent extends Node

enum StatType { MOVEMENT_SPEED, ORB_COOLDOWN }

signal stat_multiplier_changed(stat_type: StatType, new_multiplier: float)

var active_effects: Array[ActiveEffect] = []
var target: Creature
var target_sprite: Sprite2D

# Maps StatType -> { source (Object): multiplier (float) }
var _stat_modifiers: Dictionary[StatType, Dictionary] = {}
var _cached_multipliers: Dictionary[StatType, float] = {}

func _ready() -> void:
	target = get_parent() as Creature
	if target:
		target_sprite = target.get_node_or_null("Sprite2D")
	set_process(false)

func _process(delta: float) -> void:
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		set_process(false)
		return

	var effects_removed: bool = false

	# Iterate backwards so removing expired effects does not shift remaining indices
	for i in range(active_effects.size() - 1, -1, -1):
		var effect: ActiveEffect = active_effects[i]
		effect.tick(delta, target)

		if not is_instance_valid(target) or target.is_queued_for_deletion():
			set_process(false)
			return

		if effect.time_left <= 0.0:
			effect.remove(target)
			active_effects.remove_at(i)
			effects_removed = true

	if effects_removed:
		_update_visual_tint()

	if active_effects.is_empty():
		set_process(false)

func add_effect(effect_data: EffectData) -> void:
	if not effect_data or not is_instance_valid(target):
		return

	var removed_any: bool = _remove_effects_with_tags(effect_data.removes_tags)

	var existing: ActiveEffect = _find_effect(effect_data.id)
	if existing:
		existing.refresh(target)
		if removed_any:
			_update_visual_tint()
		return

	var new_effect: ActiveEffect = effect_data.create_instance()
	active_effects.append(new_effect)
	new_effect.apply(target)
	set_process(true)
	_update_visual_tint()

func set_stat_multiplier(stat_type: StatType, source: Object, value: float) -> void:
	if not _stat_modifiers.has(stat_type):
		_stat_modifiers[stat_type] = {}
	_stat_modifiers[stat_type][source] = value
	_recalculate_stat_multiplier(stat_type)

func remove_stat_multiplier(stat_type: StatType, source: Object) -> void:
	if not _stat_modifiers.has(stat_type):
		return
	if _stat_modifiers[stat_type].erase(source):
		_recalculate_stat_multiplier(stat_type)

func get_stat_multiplier(stat_type: StatType) -> float:
	return _cached_multipliers.get(stat_type, 1.0)

func _recalculate_stat_multiplier(stat_type: StatType) -> void:
	var previous: float = _cached_multipliers.get(stat_type, 1.0)
	var updated: float = 1.0

	for modifier: float in _stat_modifiers[stat_type].values():
		updated *= modifier

	_cached_multipliers[stat_type] = updated

	if not is_equal_approx(previous, updated):
		stat_multiplier_changed.emit(stat_type, updated)

func _find_effect(effect_id: String) -> ActiveEffect:
	for effect in active_effects:
		if effect.data.id == effect_id:
			return effect
	return null

func _remove_effects_with_tags(tags_to_remove: Array[String]) -> bool:
	if tags_to_remove.is_empty():
		return false

	var removed_any: bool = false
	for i in range(active_effects.size() - 1, -1, -1):
		var existing: ActiveEffect = active_effects[i]
		if _has_matching_tag(existing.data.tags, tags_to_remove):
			existing.remove(target)
			active_effects.remove_at(i)
			removed_any = true
	return removed_any

func _has_matching_tag(effect_tags: Array[String], tags_to_remove: Array[String]) -> bool:
	for tag in effect_tags:
		if tag in tags_to_remove:
			return true
	return false

func _update_visual_tint() -> void:
	if not target_sprite:
		return

	# Use the most recently added effect that defines a tint color
	for i in range(active_effects.size() - 1, -1, -1):
		var effect: ActiveEffect = active_effects[i]
		if effect.data.has_tint:
			target_sprite.modulate = effect.data.tint_color
			return

	target_sprite.modulate = Color.WHITE
