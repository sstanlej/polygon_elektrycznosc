class_name StatModifierBehavior extends EffectBehavior

@export var stat_type: StatusEffectsComponent.StatType
@export var modifier: float = 1.0

func on_apply(instance: ActiveEffect, target: Creature) -> void:
	if target.status_effects_component:
		target.status_effects_component.set_stat_multiplier(stat_type, instance, modifier)

func on_remove(instance: ActiveEffect, target: Creature) -> void:
	if target.status_effects_component:
		target.status_effects_component.remove_stat_multiplier(stat_type, instance)