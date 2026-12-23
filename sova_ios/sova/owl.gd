extends Control
# Помощник Филя: дышит, моргает, радуется
var t := 0.0
var joy := 0.0

func _init() -> void:
	custom_minimum_size = Vector2(150, 150)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func cheer() -> void:
	joy = 1.0

func _process(delta: float) -> void:
	t += delta
	joy = maxf(joy - delta, 0.0)
	queue_redraw()

func _draw() -> void:
	var c := Vector2(75, 82 + sin(t * 2.5) * 4 - absf(sin(joy * 12)) * 24 * joy)
	var brown := Color("a86b45")
	for side in [-1, 1]:
		draw_colored_polygon(PackedVector2Array([c + Vector2(side * 55, -25), c + Vector2(side * 48, -75), c + Vector2(side * 12, -50)]), brown)
		var wing: float = sin(t * 18) * 18 * joy
		draw_circle(c + Vector2(side * 56, 18 - wing), 22, brown.darkened(0.2))
	draw_circle(c, 58, brown)
	draw_circle(c + Vector2(0, 22), 34, Color("f2d7a6"))
	var blink := fmod(t, 3.2) < 0.12
	for side in [-1, 1]:
		var eye := c + Vector2(side * 23, -14)
		draw_circle(eye, 23, Color.WHITE)
		if blink:
			draw_line(eye - Vector2(18, 0), eye + Vector2(18, 0), Color("33245c"), 6)
		else:
			draw_circle(eye, 11, Color("33245c"))
			draw_circle(eye + Vector2(4, -4), 4, Color.WHITE)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-11, 3), c + Vector2(11, 3), c + Vector2(0, 22)]), Color("ffb22e"))
