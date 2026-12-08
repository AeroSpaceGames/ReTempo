extends Control

@onready var reader: ChartReader = $ChartReader
@onready var edit_handler: EditHandler = $EditHandler

var chart: Dictionary = {}

# chart = { song_name : String, song_track: id of the song, speed: int, events:{events} , arrows:{arrows data}}

# testing chart =  {speed: int, arrows:{arrows data}}

# arrows = [ [id: int, ms, etc] ]

func get_actual_chart() -> Dictionary:
	return chart

func get_chart_data(key: String):
	return chart[key] if key in chart else -1

# {"speed": 500, "events": [], "arrows": []}

func _ready() -> void:
	load_all_metas()

func load_all_metas() -> void:
	var files := DirAccess.get_files_at("res://Basegame/Charts/")
	for i in files:
		%Selectname.add_item(i.get_basename())

func init_scene() -> void:
	var track = load(MetaManager.get_root_dir() + "Songs/" + MetaManager.get_meta_name() + ".mp3")
	BananaBus.change_song(track, 90)
	chart = MetaManager.chart_loader.load_chart()
	#reader.read_chart(chart)
	reader.draw_chart(chart)
	reader.draw_events(chart)
	edit_handler.update_values()
