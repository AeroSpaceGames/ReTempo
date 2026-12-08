extends Control

@export var pixels_per_beat: float = 96.0
@export var subdivisions: int = 4
@export var lane_count: int = 4

func _draw() -> void:
	var beat_count := int(ceil(size.y / pixels_per_beat))

	# Líneas horizontales de beats y subdivisiones.
	for i in range(beat_count * subdivisions + 1):
		var y := float(i) * pixels_per_beat / subdivisions
		var is_beat := i % subdivisions == 0

		var color := Color(0.38, 0.48, 0.60, 0.8) if is_beat \
			else Color(0.28, 0.32, 0.39, 0.5)

		var thickness := 2.0 if is_beat else 1.0

		draw_line(
			Vector2(0, y),
			Vector2(size.x, y),
			color,
			thickness
		)

	# Líneas verticales que separan las columnas.
	var lane_width := size.x / lane_count

	for lane in range(lane_count + 1):
		var x := lane * lane_width
		draw_line(
			Vector2(x, 0),
			Vector2(x, size.y),
			Color(0.38, 0.42, 0.50, 0.8),
			1.0
		)
