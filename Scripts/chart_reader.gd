extends Node
class_name ChartReader

@export var arrows: Array[CompressedTexture2D]
@onready var arrows_pool: Node2D = $"../ArrowsPool"
@onready var events_pool: Node2D = %EventsPool

var drawn_arrows: Array = []

#400 550 700 850

func add_drawn_arrow(id) -> void:
	if not id in drawn_arrows:
		drawn_arrows.append(id)

func remove_drawn_arrow(id) -> void:
	#if id in drawn_arrows:
	drawn_arrows.erase(id)
	var nm: String = str(int(id[0])) + "_" + str(int(id[1]))
	#print("name to delete: ", nm)
	for c in arrows_pool.get_children():
		if c.name == nm:
			arrows_pool.remove_child(c)
			break

func draw_chart(chart: Dictionary) -> void:
	if chart == {}:
		return
	
	var speed = chart["speed"] # Avanza speed px por segundo
	
	for i in chart["arrows"]:
		if i in drawn_arrows:
			continue
		var new_arrow : Sprite2D = Sprite2D.new()
		new_arrow.texture = arrows[i[0]]
		new_arrow.position.x = 492 + (90 * i[0])
		@warning_ignore("integer_division")
		new_arrow.position.y = 50 + (speed * (i[1]/1000))
		if i[2] != 0.0:
			var new_len: Line2D = Line2D.new()
			new_arrow.add_child(new_len)
			new_len.add_point(Vector2(0,0))
			new_len.add_point(Vector2(0,speed * i[2] * 2))
		arrows_pool.add_child(new_arrow)
		new_arrow.scale = Vector2(0.5,0.5)
		new_arrow.name = str(int(i[0])) + "_" + str(int(i[1]))
		add_drawn_arrow(i)

func draw_events(chart: Dictionary) -> void:
	if chart == {}:
		return
	
	var speed = chart["speed"] # Avanza speed px por segundo
	
	for d in events_pool.get_children():
		d.queue_free()
	
	for i in chart["events"]:
		var new_event : Sprite2D = Sprite2D.new()
		new_event.texture = load("res://Testing/EventSheet.svg")
		new_event.position.x = 402
		@warning_ignore("integer_division")
		new_event.position.y = 50 + (speed * (i[1]/1000))
		if i[3] != 0.0:
			var new_len: Line2D = Line2D.new()
			new_event.add_child(new_len)
			new_len.add_point(Vector2(0,0))
			new_len.add_point(Vector2(0,speed * i[3] * 2))
		events_pool.add_child(new_event)
		new_event.name = "e_" + str(int(i[1]))
