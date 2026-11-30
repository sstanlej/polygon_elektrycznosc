extends Node2D

@onready var player: Player = get_tree().get_first_node_in_group("Player") as Player
@export var follow_speed: float = 2

func _ready() -> void:
	if is_instance_valid(player):
		global_position = player.global_position

func _physics_process(delta: float) -> void:
	if is_instance_valid(player):
		global_position = global_position.lerp(player.global_position, 1.0 - exp(-follow_speed * delta))
		
