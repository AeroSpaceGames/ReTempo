extends Node
class_name ChartTranslator

@onready var arrows_pool: Node2D = $"../ArrowsPool"
@onready var camera: Camera2D = $"../Camera"
@onready var camera_moves: AnimationPlayer = $"../CameraMoves"

var arrow_pre = preload("res://Scenes/arrow.tscn")

var actual_chart: Dictionary = {}

var actual_arrow: int = 0
var actual_event: int = 0

func update_chart(new_chart: Dictionary) -> void:
	actual_chart = new_chart
	actual_arrow = 0
	actual_event = 0
	preload_some_arrows()

func preload_some_arrows() -> void:
	for i in range(len(actual_chart["arrows"])):
		if i >= 0 and actual_chart["arrows"][i][1] <= (550 / actual_chart["speed"]) * 1000:
			var correction_time: float = 0.0
			if i > 0:
				correction_time = (actual_chart["arrows"][i][1] / 1000) * actual_chart["speed"]
			var temp_arrow = arrow_pre.instantiate()
			var dir: int = actual_chart["arrows"][i][0]
			var dur: float = actual_chart["arrows"][i][2]
			temp_arrow.construct(dir, dur)
			add_child(temp_arrow)
			temp_arrow.set_skin()
			temp_arrow.global_position = Vector2(400 + (150 * dir), 800 + correction_time)
		else:
			actual_arrow = i
			break

func _process(_delta: float) -> void:
	#Read arrows
	if BananaBus.song_playing() and actual_arrow < len(actual_chart["arrows"]) and actual_chart["arrows"][actual_arrow][1] <= (BananaBus.get_playback_pos() + (550 / actual_chart["speed"])) * 1000:
		var temp_arrow = arrow_pre.instantiate()
		var dir: int = actual_chart["arrows"][actual_arrow][0]
		var dur: float = actual_chart["arrows"][actual_arrow][2]
		temp_arrow.construct(dir, dur)
		add_child(temp_arrow)
		temp_arrow.set_skin()
		temp_arrow.global_position = Vector2(400 + (150 * dir), 800)
		actual_arrow += 1 #To go to the next arrow
	#Read events
	if BananaBus.song_playing() and actual_event < len(actual_chart["events"]) and actual_chart["events"][actual_event][1] <= (BananaBus.get_playback_pos()*1000):
		#print("Event now ", actual_chart["events"][actual_event][0])
		match int(actual_chart["events"][actual_event][0]):
			0: #Camera zoom
				var tween = create_tween()
				tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
				tween.tween_property(camera, "zoom", Vector2(actual_chart["events"][actual_event][2],actual_chart["events"][actual_event][2]), actual_chart["events"][actual_event][3]) 
			1: #Custom Animation
				get_tree().call_group("Character", "play_special_anim", actual_chart["events"][actual_event][2])
			2: #Camera Movement
				camera_moves.play(actual_chart["events"][actual_event][2])
		actual_event += 1 #To go to the next arrow
