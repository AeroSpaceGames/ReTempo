extends Node2D

@onready var arrows_pool: Node2D = $"../ArrowsPool"

var useful_bpm: float = 0.0
var useful_speed: float = 0.0

var beat_duration: float = 0.0
var subdivisions: int = 4

func start(speed: float = 500.0) -> void:
	useful_bpm = BananaBus.get_bpm()
	useful_speed = speed
	beat_duration = 60 / useful_bpm

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var beat_count: int = int(BananaBus.get_length() / beat_duration)
	var start_pos: Vector2 = Vector2(460, arrows_pool.global_position.y + 50)
	for i in beat_count:
		var beat_pos: Vector2 = Vector2(460, start_pos.y + (useful_speed * beat_duration * i))
		#print(new_pos.y)
		for j in subdivisions:
			var new_pos: Vector2 = Vector2(460, beat_pos.y + (useful_speed * (beat_duration/subdivisions)  * j))
			draw_line(new_pos, Vector2(796, new_pos.y), Color.DARK_RED, 1.0)
		draw_line(beat_pos, Vector2(796, beat_pos.y), Color.RED, 2.0)


func _on_more_button_down() -> void:
	subdivisions += 1
	%SubdivsLabel.text = str(subdivisions)

func _on_less_button_down() -> void:
	subdivisions -= 1 if subdivisions - 1 > 0 else 0
	%SubdivsLabel.text = str(subdivisions)
