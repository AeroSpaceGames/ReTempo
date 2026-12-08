extends Area2D
@onready var sprite: Sprite2D = $Sprite
@onready var anims: AnimationPlayer = $Anims


var hit_window: float = 230.0 # Pixeles de window

var suffix: String = ""

# > 10 Bad
# > 3 < 10 Good
# > 1 < 3 Sick
# < 1 Perfect

var active_note: Note = null

var character: Node2D = null

func _ready() -> void:
	suffix = str(self.get_meta("Dir"))
	$CollisionShape2D.shape.size.y = hit_window
	#await get_tree().create_timer(1).timeout
	var characters: Array = get_tree().get_nodes_in_group("Character")
	character = characters[0]

func _process(delta: float) -> void:
	if is_instance_valid(active_note):
		if active_note.is_holding():
			active_note.drain(delta, Input.is_action_pressed(suffix + "_key"))
			if is_instance_valid(character):
				character.anim(2 + int(suffix))
		else:
			active_note = null
	else:
		active_note = null
	
	if Input.is_action_just_pressed(suffix + "_key"):
		try_start_hold()

func has_arrow_on() -> bool:
	return is_instance_valid(active_note)

func is_holding_arrow() -> bool:
	return active_note.is_holding()

func is_holding_key() -> bool:
	return Input.is_action_pressed(suffix + "_key")

func try_start_hold() -> void:
	if is_instance_valid(active_note):
		return
	
	var closest_note: Note = null
	var closest_distance: float = INF
	
	for note in get_tree().get_nodes_in_group("Notes"):
		if not note.has_method("can_be_hit"):
			continue
		if not note.has_method("start_hold"):
			continue
		if not note.can_be_hit(global_position.y, hit_window):
			continue
		if note.get_direction() != int(suffix):
			continue
		
		var distance = abs(note.global_position.y - global_position.y)
		
		if distance < closest_distance:
			closest_distance = distance
			closest_note = note
		
	if closest_note != null:
		active_note = closest_note
		active_note.start_hold()
		var ms: float = 100 * snappedf((active_note.global_position.y - self.global_position.y) / active_note.get_vel(), 0.01)
		Rating.draw_hit(ms)
