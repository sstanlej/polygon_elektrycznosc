extends AudioStreamPlayer

@export var default_playlist: Array[AudioStream] = []

var _playlist: Array[AudioStream] = []
var _queue: Array[AudioStream] = []

func _ready() -> void:
	finished.connect(_play_next)
	if not default_playlist.is_empty():
		play_playlist(default_playlist)

func play_playlist(tracks: Array[AudioStream]) -> void:
	if tracks.is_empty() or tracks == _playlist:
		return
	_playlist = tracks.duplicate()
	_queue.clear()
	_play_next()

func stop_music() -> void:
	_playlist.clear()
	_queue.clear()
	stop()

func _play_next() -> void:
	if _playlist.is_empty():
		return

	if _queue.is_empty():
		_queue = _playlist.duplicate()
		_queue.shuffle()
		# Avoid playing the exact same track twice in a row after reshuffle
		if _queue.size() > 1 and _queue[0] == stream:
			_queue.append(_queue.pop_front())

	stream = _queue.pop_front()
	play()
