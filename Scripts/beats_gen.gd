extends Node

@export var BPM: int = 0
@export var offset: float = 0.0
@onready var grid: Control = $"../Grid"
@export var beats: Array[float] = []
@export var song_length: float = 0.0

func _ready() -> void:
	generate_beats()

func generate_beats() -> void:
	beats.clear()
	
	if BPM <= 0.0:
		return
	
	var beat_duration: float = 60.0 / BPM
	var beat_time: float = offset
	
	while beat_time < song_length:
		
		if beat_time >= 0.0:
			beats.append(beat_time)
		
		beat_time += beat_duration
	
	grid.size.y = len(beats) / 4 * 96
	
	print("Beats generated: ", beats)
