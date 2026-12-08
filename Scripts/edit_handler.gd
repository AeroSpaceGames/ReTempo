extends Node2D
class_name EditHandler

@onready var seconds: Label = $"../ColumnCanvas/Seconds"
@onready var meta_name: LineEdit = %MetaName
@onready var selectname: OptionButton = %Selectname

@onready var chart_reader: ChartReader = $"../ChartReader"
@onready var grid_draw: Node2D = $"../GridDraw"

@onready var left_column: ColorRect = $"../ColumnCanvas/ColumnsGroup/LeftColumn"
@onready var down_column: ColorRect = $"../ColumnCanvas/ColumnsGroup/DownColumn"
@onready var up_column: ColorRect = $"../ColumnCanvas/ColumnsGroup/UpColumn"
@onready var right_column: ColorRect = $"../ColumnCanvas/ColumnsGroup/RightColumn"
@onready var event_column: ColorRect = $"../ColumnCanvas/ColumnsGroup/EventColumn"

@onready var arrows_pool: Node2D = $"../ArrowsPool"
@onready var rep_line: Line2D = %RepLine
@onready var scroll_size_label: Label = %ScrollSize

@onready var event_type: OptionButton = %EventType
@onready var value: LineEdit = %Value
@onready var value2: LineEdit = %Value2

const ARROW_SIZE: int = 64

var chart_speed: float = 0.0
var chart_data: Dictionary = {}

var scroll_size: float = 50.0

@warning_ignore("shadowed_global_identifier")
var snapped: bool = false

var last_note: Array = []
var last_event: Array = []

func update_values() -> void:
	chart_speed = get_parent().get_chart_data("speed")
	chart_data = MetaManager.chart_loader.load_chart()
	grid_draw.start(chart_speed)

func _process(_delta: float) -> void:
	rep_line.position.y = 50 + chart_speed * BananaBus.get_playback_pos()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if Input.is_action_just_pressed("left_click"): ##ADd notes
			var mouse_pos = get_global_mouse_position()
			var is_event: bool = mouse_pos.x >= event_column.global_position.x and mouse_pos.x <= event_column.global_position.x + ARROW_SIZE
			var is_left: bool = mouse_pos.x >= left_column.global_position.x and mouse_pos.x <= left_column.global_position.x + ARROW_SIZE
			var is_down: bool = mouse_pos.x >= down_column.global_position.x and mouse_pos.x <= down_column.global_position.x + ARROW_SIZE
			var is_up: bool = mouse_pos.x >= up_column.global_position.x and mouse_pos.x <= up_column.global_position.x + ARROW_SIZE
			var is_right: bool = mouse_pos.x >= right_column.global_position.x and mouse_pos.x <= right_column.global_position.x + ARROW_SIZE
			
			@warning_ignore("unused_variable")
			var ms = ((50 + arrows_pool.global_position.y - mouse_pos.y) * 1000 / chart_speed) * -1
			
			if snapped:
				var ms_per_beat_sub: float = (grid_draw.beat_duration /grid_draw.subdivisions) * 1000
				var new_ms_snapped: float = floor(ms / ms_per_beat_sub) * ms_per_beat_sub
				ms = snappedf(new_ms_snapped, 0.01)
			
			if ms >= 0:
				if is_event:
					spawn_event([0,ms,1,0.0])
				
				if is_left:
					save_new_note([0,ms,0.0])
				elif is_down:
					save_new_note([1,ms,0.0])
				elif is_up:
					save_new_note([2,ms,0.0])
				elif is_right:
					save_new_note([3,ms,0.0])
		
		
		elif Input.is_action_just_pressed("right_click"): ##Delete Notes
			var mouse_pos = get_global_mouse_position()
			var is_event: bool = mouse_pos.x >= event_column.global_position.x and mouse_pos.x <= event_column.global_position.x + ARROW_SIZE
			var is_left: bool = mouse_pos.x >= left_column.global_position.x and mouse_pos.x <= left_column.global_position.x + ARROW_SIZE
			var is_down: bool = mouse_pos.x >= down_column.global_position.x and mouse_pos.x <= down_column.global_position.x + ARROW_SIZE
			var is_up: bool = mouse_pos.x >= up_column.global_position.x and mouse_pos.x <= up_column.global_position.x + ARROW_SIZE
			var is_right: bool = mouse_pos.x >= right_column.global_position.x and mouse_pos.x <= right_column.global_position.x + ARROW_SIZE
			
			@warning_ignore("unused_variable")
			var ms = abs((50 + arrows_pool.global_position.y - mouse_pos.y) * 1000 / chart_speed)
			
			if is_left or is_down or is_up or is_right:
				for i in MetaManager.chart_loader.load_chart()["arrows"]:
					if i[1] >= ms - 50 and i[1] <= ms + 50:
						if is_left and i[0] == 0:
							delete_note(i)
						elif is_down and i[0] == 1:
							delete_note(i)
						elif is_up and i[0] == 2:
							delete_note(i)
						elif is_right and i[0] == 3:
							delete_note(i)
			elif is_event:
				for i in MetaManager.chart_loader.load_chart()["events"]:
					if i[1] >= ms - 50 and i[1] <= ms + 50:
						despawn_event(i)
		if Input.is_action_pressed("wheel_down"):
			arrows_pool.global_position.y -= scroll_size
			seconds.text = str(roundi(abs((50 + arrows_pool.global_position.y) * 1000 / chart_speed)))
		elif Input.is_action_pressed("wheel_up"):
			arrows_pool.global_position.y += scroll_size if arrows_pool.global_position.y + scroll_size <= 0.0 else 0.0
			seconds.text = str(roundi(abs((50 + arrows_pool.global_position.y) * 1000 / chart_speed)))
	elif event is InputEventKey: 
		if Input.is_action_just_pressed("space"):
			play_and_resume_song()
		if Input.is_action_just_pressed("snapping"):
			snapped = not snapped
		if Input.is_action_just_pressed("ui_end"):
			arrows_pool.global_position.y = (chart_data["arrows"][-1][1]/1000) * -chart_speed
			seconds.text = str(roundi(abs((50 + arrows_pool.global_position.y) * 1000 / chart_speed)))
		if Input.is_action_just_pressed("ui_home"):
			arrows_pool.global_position.y = (chart_data["arrows"][0][1]/1000) * -chart_speed
			seconds.text = str(roundi(abs((50 + arrows_pool.global_position.y) * 1000 / chart_speed)))

func play_and_resume_song() -> void:
	if BananaBus.song_playing():
		BananaBus.stop_song()
	else:
		@warning_ignore("unused_variable")
		var ms = abs(arrows_pool.global_position.y / chart_speed)
		BananaBus.play_song(ms)

func save_new_note(note: Array) -> void:
	#print("before ", chart_data, " adding ", note)
	if not note in chart_data["arrows"]:
		chart_data["arrows"].append(note)
		MetaManager.chart_loader.save_chart(chart_data)
		#await get_tree().create_timer(0.1).timeout
		last_note = note
		get_parent().init_scene()
	#print("after " ,chart_data)

func arrays_are_equal(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false

	for j in range(a.size()):
		if typeof(a[j]) == TYPE_FLOAT or typeof(a[j]) == TYPE_INT:
			if not is_equal_approx(a[j], b[j]):
				return false
		elif typeof(a[j]) == TYPE_STRING:
			if not a[j] == b[j]:
				return false

	return true

func delete_note(note: Array) -> void:
	#print("before ", chart_data, " deleting ", note)
	for i in chart_data["arrows"]:
		if arrays_are_equal(i, note):
			chart_data["arrows"].remove_at(chart_data["arrows"].find(i))
			break
	#print("after ", chart_data)
	MetaManager.chart_loader.save_chart(chart_data)
	chart_reader.remove_drawn_arrow(note)
	if note == last_note:
		last_note = []
	get_parent().init_scene()

func despawn_event(event: Array) -> void:
	remove_event(event)
	if event == last_event:
		last_event = []
	chart_reader.draw_events(chart_data)

func spawn_event(event: Array) -> void:
	chart_data["events"].append(event)
	last_event = event
	chart_reader.draw_events(chart_data)

func save_new_event() -> void:
	if last_event == []:
		return
	var aux: Array = [float(last_event[0]),last_event[1],last_event[2],last_event[3]]
	last_event[0] = event_type.get_selected_id()
	match last_event[0]:
		0: #Zoom
			last_event[2] = float(value.text) #Zoom
			
			last_event[3] = float(value2.text) #Time
		1: #Special Animation
			last_event[2] = value.text #Name
		2: #Camera movement
			last_event[2] = value.text #Name
	remove_event(aux)
	add_event(last_event)
	get_parent().init_scene()

func add_event(event: Array) -> void:
	if not event in chart_data["events"]:
		chart_data["events"].append(event)
		MetaManager.chart_loader.save_chart(chart_data, true)
		#await get_tree().create_timer(0.1).timeout
		last_event = event

func remove_event(event: Array) -> void:
	for i in chart_data["events"]:
		if arrays_are_equal(i, event):
			chart_data["events"].remove_at(chart_data["events"].find(i))
			break
	#print("after ", chart_data)
	MetaManager.chart_loader.save_chart(chart_data, true)

#region Scroll control
func _on_more_button_down() -> void: 
	scroll_size += 1
	scroll_size_label.text = str(scroll_size)

func _on_less_button_down() -> void:
	scroll_size = clamp(scroll_size - 1, 1, INF)
	scroll_size_label.text = str(scroll_size)

func _on_multiply_button_down() -> void:
	scroll_size *= 2
	scroll_size_label.text = str(scroll_size)

func _on_divide_button_down() -> void:
	scroll_size = clamp(scroll_size / 2, 1, INF)
	scroll_size_label.text = str(scroll_size)
#endregion

#region note length
func more_len() -> void:
	if last_note == []:
		return
	var aux: Array = [float(last_note[0]),last_note[1],last_note[2]]
	last_note[2] += 0.2
	#print("delete: ", aux)
	delete_note(aux)
	#print("add: ", last_note)
	save_new_note(last_note)
	%NoteLen.text = str(last_note[2])

func less_len() -> void:
	if last_note == []:
		return
	var aux: Array = [float(last_note[0]),last_note[1],last_note[2]]
	#print(aux[2],"!=",last_note[2])
	if aux[2] == 0.0:
		return
	last_note[2] -= 0.25
	#print("delete: ", aux)
	delete_note(aux)
	#print("add: ", last_note)
	save_new_note(last_note)
	%NoteLen.text = str(last_note[2])
#endregion

func load_meta() -> void:
	MetaManager.update_name(selectname.get_item_text(selectname.selected))
	get_parent().init_scene()
