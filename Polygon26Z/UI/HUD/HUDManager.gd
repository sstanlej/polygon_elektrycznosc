class_name HUDManager extends Control

@export var health_bar: ProgressBar
@export var health_label: RichTextLabel
@export var score_label: RichTextLabel

func _ready() -> void:
	EventBus.player_health_changed.connect(update_health_bar)
	EventBus.score_changed.connect(update_score_label)
	update_score_label(0)

func update_health_bar(current: int, max_health: int) -> void:
	if not health_bar or not health_label:
		return
	health_bar.max_value = max_health
	health_bar.value = current
	health_label.text = "%d / %d" % [current, max_health]
	
func update_score_label(new_score: int) -> void:
	if not score_label:
		return
	score_label.text = "Score: " + str(new_score)
