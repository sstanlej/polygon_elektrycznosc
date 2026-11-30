class_name GameOverScreen extends Control

@export_file("*.tscn") var main_menu_scene_path: String = "res://UI/MainMenu/MainMenu.tscn"
@export var menu_button: Button

func _ready() -> void:
	visible = false
	EventBus.player_died.connect(_on_player_died)
	if menu_button:
		menu_button.pressed.connect(_on_menu_pressed)

func _on_player_died() -> void:
	visible = true

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(main_menu_scene_path)
