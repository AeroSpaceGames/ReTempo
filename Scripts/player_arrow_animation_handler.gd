extends Node
@onready var anims: AnimationPlayer = $"../Anims"

var suffix: String = ""

func _ready() -> void:
	suffix = str(get_parent().get_meta("Dir"))
	anim(suffix,0)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed(suffix + "_key"):
		if get_parent().is_holding_key() && get_parent().has_arrow_on():
			anim(suffix, 2)
		else:
			anim(suffix, 1)
	if Input.is_action_just_released(suffix + "_key"):
		anim(suffix,0)

func anim(sx: String, state: int) -> void:
	match state:
		0:
			anims.play("Normal" + sx)
		1:
			if !anims.current_animation == "Hit" + sx:
				anims.play("Pressed" + sx)
		2:
			anims.play("Hit" + sx)
