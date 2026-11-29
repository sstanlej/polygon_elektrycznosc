class_name StatModifierBehavior extends EffectBehavior

@export var stat_type: StatusEffectsComponent.StatType
@export var modifier: float = 1.0

func on_apply(instance: ActiveEffect, target: Creature) -> void:
	var effects_component: StatusEffectsComponent = target.get_node_or_null("StatusEffectsComponent")
	if effects_component:
		effects_component.set_stat_multiplier(stat_type, instance, modifier)

func on_remove(instance: ActiveEffect, target: Creature) -> void:
	var effects_component: StatusEffectsComponent = target.get_node_or_null("StatusEffectsComponent")
	if effects_component:
		effects_component.remove_stat_multiplier(stat_type, instance)