extends Node2D

@export var points: int = 0
@export var combo: int = 0

func draw_hit(ms: float) -> void:
	ms = abs(ms)
	$Ms.text = str(ms)
	if ms > 30:
		$Accuracy.text = "MISS"
		set_points(0)
	elif ms < 30 && ms > 24:
		$Accuracy.text = "TRASH"
	elif ms < 25 && ms > 14:
		$Accuracy.text = "BAD"
	elif ms < 15 && ms > 6:
		$Accuracy.text = "GOOD"
	elif ms < 7 && ms > 0.9:
		$Accuracy.text = "SICK"
	elif ms < 1:
		$Accuracy.text = "TEMPO"
	else:
		$Accuracy.text = "IDK"

func draw_points() -> void:
	$Points.text = str(points)

func set_points(n: int) -> void:
	points = n
	draw_points()

func change_points(n: int) -> void:
	points += n
	draw_points()

func draw_combo() -> void:
	$Combo.text = str(combo)
	$Combo.visible = combo > 4

func set_combo(n: int) -> void:
	combo = n
	draw_combo()

func change_combo(n: int) -> void:
	combo += n
	draw_combo()
