class_name Creature extends CharacterBody2D

@export var creature_name: String = "Default creature"

@export_group("Components")
@export var health_component: HealthComponent
@export var movement_controller: BaseMovementController
@export var status_effects_component: StatusEffectsComponent

@export_group("Visuals")
@export var sprite: CanvasItem
@export var animation_player: AnimationPlayer

func _enter_tree() -> void:
	_resolve_missing_components()

func set_sprite_flip_h(flipped: bool) -> void:
	if sprite is Sprite2D:
		(sprite as Sprite2D).flip_h = flipped
	elif sprite is AnimatedSprite2D:
		(sprite as AnimatedSprite2D).flip_h = flipped

func _resolve_missing_components() -> void:
	for child in get_children():
		if not health_component and child is HealthComponent:
			health_component = child
		elif not movement_controller and child is BaseMovementController:
			movement_controller = child
		elif not status_effects_component and child is StatusEffectsComponent:
			status_effects_component = child
		elif not sprite and (child is Sprite2D or child is AnimatedSprite2D):
			sprite = child
		elif not animation_player and child is AnimationPlayer:
			animation_player = child
