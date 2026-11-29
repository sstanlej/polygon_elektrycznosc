extends AudioStreamPlayer

@export var music_list: Array[AudioStream]
var current_song: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	music_list.shuffle()
	self.stream = music_list[current_song]
	play()


func change_song():
	current_song += 1
	if current_song >= len(music_list)*(2/3):
		music_list.shuffle()
		current_song = 0
		if self.stream == music_list[current_song]:
			current_song += 1
	self.stream = music_list[current_song]
	play()
