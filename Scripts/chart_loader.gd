extends Node
class_name ChartLoader

var local_root_name: String = ""
var local_meta_name: String = ""

func update_metas(rt: String, mm: String) -> void:
	local_meta_name = mm
	local_root_name = rt

func merge(a: Array, b: Array) -> Array:
	var c: Array = []
	
	while len(a) > 0 and len(b) > 0 and len(a[0]) > 0 and len(b[0]) > 0:
		if a[0][1] < b[0][1]:
			c.append(a[0])
			a.pop_front()
		else:
			c.append(b[0])
			b.pop_front()
	
	while len(a) > 0:
		c.append(a[0])
		a.pop_front()
	
	while len(b) > 0:
		c.append(b[0])
		b.pop_front()
	
	return c

func sort_arrows(list: Array) -> Array:
	var n: int = len(list)
	@warning_ignore("integer_division")
	var n1: int = n/2
	
	var subIzq = list.slice(0, n1)
	var subDer = list.slice(n1, n)
	
	
	if len(subIzq) > 1:
		subIzq = sort_arrows(subIzq)
	
	if len(subDer) > 1:
		subDer = sort_arrows(subDer)
	
	return merge(subIzq, subDer)

func save_chart(data: Dictionary, event: bool = false) -> void:
	var chart_dir: String = local_root_name + "Charts/" + local_meta_name + ".json"
	if !event:
		data["arrows"] = sort_arrows(data["arrows"])
	else:
		data["events"] = sort_arrows(data["events"])
	var file = FileAccess.open(chart_dir, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))

func load_chart() -> Dictionary:
	var chart_dir: String = local_root_name + "Charts/" + local_meta_name + ".json"
	if not FileAccess.file_exists(chart_dir):
		save_chart({"speed": 500, "events": [], "arrows": []})
		return {}
	var file := FileAccess.open(chart_dir, FileAccess.READ)
	if file.get_length() == 0.0:
		save_chart({"speed": 500, "events": [], "arrows": []})
		return {}
	return JSON.parse_string(file.get_as_text())

func reset_chart() -> void:
	var chart_dir: String = local_root_name + "Charts/" + local_meta_name + ".json"
	var file = FileAccess.open(chart_dir, FileAccess.WRITE)
	file.store_string(JSON.stringify({}))

func delete_chart() -> void:
	var chart_dir: String = local_root_name + "Charts/" + local_meta_name + ".json"
	OS.move_to_trash(chart_dir)
