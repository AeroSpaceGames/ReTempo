extends Node2D
@onready var chart_translator: ChartTranslator = $ChartTranslator
@onready var meta_name: LineEdit = %MetaName

func start_song() -> void:
	var track = load(MetaManager.get_root_dir() + "Songs/" + MetaManager.get_meta_name() + ".mp3")
	BananaBus.change_song(track, 90)
	var actual_chart := MetaManager.chart_loader.load_chart()
	chart_translator.update_chart(actual_chart)
	await get_tree().create_timer((650 / actual_chart["speed"])).timeout
	BananaBus.play_song()
	get_tree().call_group("Character", "get_ready")

func _on_load_button_button_down() -> void:
	MetaManager.update_name(%Selectname.get_item_text(%Selectname.selected))
	start_song()

func _ready() -> void:
	load_all_metas()

func load_all_metas() -> void:
	var files := DirAccess.get_files_at("res://Basegame/Charts/")
	for i in files:
		%Selectname.add_item(i.get_basename())
