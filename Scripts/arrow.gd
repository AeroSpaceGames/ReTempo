extends CharacterBody2D
class_name Note
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var body: Line2D = $Body
@onready var tail: Sprite2D = $Tail

var internal_direction: int = 0

var ratio: float = 1200 # Chart velocity

# 2 : 3
#500px/s - 400 Vel 
#1000px/s - 1200 Vel

var duration: float = 0.0

var VEL: int = -2800 # -500 default

#1200 ratio = 2800 Vel
# 400 ratio = 1200 vel


enum STATE {
	waiting,
	rising,
	holding,
	missed,
	cleared
}

var current_state = STATE.waiting

# V (550 px/s) = D (550 px) / T (1 seg)

func can_be_hit(target_y: float, hit_window: float) -> bool:
	if current_state != STATE.rising:
		return false
	
	return abs(self.global_position.y - target_y) <= hit_window

func construct(dir: int, dur: float = 0.0) -> void:
	if dir < 0 or dir > 3:
		return
	
	internal_direction = dir
	current_state = STATE.rising
	duration = dur
	self.set_meta("Dir", dir)


func set_skin() -> void:
	@warning_ignore("integer_division")
	ratio = MetaManager.chart_loader.load_chart()["speed"]
	@warning_ignore("narrowing_conversion")
	VEL = -ratio * 70
	body.set_point_position(1, Vector2(0, ratio * duration))
	tail.position.y = body.get_point_position(1).y
	
	match self.get_meta("Dir"):
		0:
			body.default_color = Color(1.0, 0.0, 0.792)
			tail.self_modulate = Color(1.0, 0.0, 0.792)
		1:
			body.default_color = Color(0.0, 0.427, 1.0)
			tail.self_modulate = Color(0.0, 0.427, 1.0)
		2:
			body.default_color = Color(0.0, 1.0, 0.208)
			tail.self_modulate = Color(0.0, 1.0, 0.208)
		3:
			body.default_color = Color(0.992, 0.122, 0.0)
			tail.self_modulate = Color(0.992, 0.122, 0.0)
	
	sprite.play(str(self.get_meta("Dir")))
	self.add_to_group("Notes")

func start_hold() -> void:
	if current_state != STATE.rising:
		return
	
	current_state = STATE.holding

func drain(delta: float, is_pressing: bool) -> void:
	if current_state != STATE.holding:
		return
	
	if is_pressing == true:
		current_state = STATE.holding
	else:
		if current_state != STATE.cleared:
			if duration <= 0.1:
				Rating.change_combo(1)
				Rating.change_points(250)
				current_state = STATE.cleared
				queue_free()
			else:
				Rating.set_combo(0)
				current_state = STATE.missed
			return
	
	duration -= delta
	if duration <= 0:
		Rating.change_combo(1)
		Rating.change_points(250)
		current_state = STATE.cleared
		queue_free()
	
	body.set_point_position(1, Vector2(0, ratio * duration))
	tail.position.y = body.get_point_position(1).y

func _physics_process(delta: float) -> void:
	velocity.y = VEL * delta
	if current_state == STATE.rising or current_state == STATE.missed:
		move_and_slide()
	if self.global_position.y < 0:
		Rating.set_combo(0)
		queue_free()

func get_vel() -> int:
	return VEL

func is_holding() -> bool:
	return current_state == STATE.holding

func get_direction() -> int:
	return internal_direction
