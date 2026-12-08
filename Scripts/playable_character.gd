extends Node2D
class_name PlayableCharacter

@onready var sprite: AnimatedSprite2D = $Sprite

var beat_duration: float
var next_beat_time: float = 0.0
var bpm: float = 0.0

var special_moment: bool = false

func get_ready() -> void:
	bpm = BananaBus.get_bpm()
	beat_duration = 60 / bpm
	
	#var frames: int = sprite.sprite_frames.get_frame_count("beat")
	#sprite.sprite_frames.set_animation_speed("beat", (1/beat_duration) * frames)
	
	next_beat_time = 0.0
	anim(0)

func anim(id: int) -> void:
	if !special_moment:
		match id:
			0:
				sprite.play("idle")
			1:
				if sprite.animation == "idle":
					sprite.play("beat")
			2:
				sprite.play("left")
			3:
				sprite.play("down")
			4:
				sprite.play("up")
			5:
				sprite.play("right")
		if id > 1:
			$Timer.start(0.6)

func play_special_anim(id: String) -> void:
	print("special anim " ,id)
	sprite.play(id)
	special_moment = true

func _process(_delta: float) -> void:
	if BananaBus.song_playing() and BananaBus.get_playback_pos() >= next_beat_time:
		anim(1)
		next_beat_time += beat_duration


func _on_timer_timeout() -> void: #Return to idle
	anim(0)

func _on_sprite_animation_finished() -> void:
	if sprite.animation == "beat":
		anim(0)
	if sprite.animation == "stand_up":
		special_moment = false
