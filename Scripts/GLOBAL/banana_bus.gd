extends Node

@onready var song: AudioStreamPlayer = $Song

var bpm: float = 0.0
var song_length: float = 0.0

func change_song(track: AudioStream, new_bpm: float) -> void:
	song.stop()
	song.stream = track
	bpm = new_bpm
	song_length = track.get_length()

func play_song(offset: float = 0.0) -> void:
	song.play(offset)

func stop_song():
	song.stop()

func get_playback_pos() -> float:
	return song.get_playback_position()

func get_bpm() -> float:
	return bpm

func get_length() -> float:
	return song_length

func song_playing() -> bool:
	return song.playing
