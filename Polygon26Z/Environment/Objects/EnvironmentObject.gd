class_name EnvironmentObject extends Node2D

signal destroyed(object: EnvironmentObject)

@export_group("Grid & Physics")
@export var footprint_size: Vector2i = Vector2i(1, 1)
@export var blocks_movement: bool = true
@export var blocks_spells: bool = true
@export var max_pixel_offset: float = 24.0

@export_group("Destructibility")
@export var is_destructible: bool = false
@export var max_hp: int = 1

var current_hp: int
var origin_cell: Vector2i
var occupied_cells: Array[Vector2i] = []

func _ready() -> void:
	current_hp = max_hp

func setup(center_world: Vector2, p_origin_cell: Vector2i) -> void:
	origin_cell = p_origin_cell

	# if the object is bigger than 1x1 cell, reduce the offset
	var effective_offset: float = max_pixel_offset if footprint_size == Vector2i.ONE else max_pixel_offset * 0.5
	var random_offset := Vector2(
		randf_range(-effective_offset, effective_offset),
		randf_range(-effective_offset, effective_offset)
	)

	global_position = center_world + random_offset

func take_damage(amount: int) -> void:
	if not is_destructible:
		return
	current_hp -= amount
	if current_hp <= 0:
		destroy()

func destroy() -> void:
	destroyed.emit(self)
	queue_free()
