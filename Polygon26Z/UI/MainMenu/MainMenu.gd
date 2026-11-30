class_name MainMenu extends Control

@export_file("*.tscn") var game_scene_path: String = "res://Main.tscn"
@export var start_button: Button

func _ready() -> void:
	if start_button:
		start_button.pressed.connect(_on_start_pressed)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(game_scene_path)
