extends Node
@onready var chart_loader: ChartLoader = ChartLoader.new()

const rootDir: String = "res://Basegame/"
var metaName: String = ""

# Structure = SongName, BPM, Author // IDK what to put in the meta's yet

func get_meta_name() -> String:
	return metaName

func get_root_dir() -> String:
	return rootDir

func update_name(nm: String) -> void:
	metaName = nm
	chart_loader.update_metas(rootDir,metaName)
