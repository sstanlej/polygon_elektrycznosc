class_name MouseController extends Node2D

@export var tile_highlight: Sprite2D

var grid_manager: GridManager
var target_tile: Vector2i
var target_tile_center: Vector2

func _ready() -> void:
	grid_manager = get_tree().get_first_node_in_group("GridManager") as GridManager

func _process(_delta: float) -> void:
	update_target_tile()

func set_current_orb_sprite(new_texture: Texture2D) -> void:
	if tile_highlight:
		tile_highlight.texture = new_texture

func update_target_tile() -> void:
	if not grid_manager or not tile_highlight:
		return
	var mouse_world: Vector2 = get_global_mouse_position()
	target_tile = grid_manager.world_to_grid(mouse_world)
	target_tile_center = grid_manager.grid_to_world(target_tile)
	tile_highlight.global_position = target_tile_center
