class_name ScoreManager extends Node

var score: int = 0

func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)

func _on_enemy_killed(enemy_score: int) -> void:
	score += enemy_score
	EventBus.score_changed.emit(score)
