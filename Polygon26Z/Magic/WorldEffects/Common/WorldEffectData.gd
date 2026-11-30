class_name WorldEffectData extends Resource

enum Element { NONE, FIRE, WATER, EARTH, WIND }

@export var id: StringName = ""
@export var display_name: String = "Default World Effect"
@export var element: Element = Element.NONE
@export var duration: float = 5.0
@export var blocks_movement: bool = false
@export var spreadable_by_wind: bool = false
@export var scene: PackedScene
