extends Control
# Объёмные значки, нарисованные кодом
var kind := "coin"

func _init(k := "coin", side := 64) -> void:
	kind = k
	custom_minimum_size = Vector2(side, side)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _rect(r: Rect2, c: Color, radius := 10) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	draw_style_box(s, r)

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, size / 100.0)
	var white := Color.WHITE
	var gold := Color("ffc93c")
	match kind:
		"coin":
			draw_circle(Vector2(50, 55), 45, Color("c47f0e"))
			draw_circle(Vector2(50, 49), 45, gold)
			draw_circle(Vector2(50, 49), 32, Color("f2a91c"))
			var star := PackedVector2Array()
			for i in 10:
				star.append(Vector2(50, 49) + Vector2.from_angle(i * PI / 5 - PI / 2) * (23 if i % 2 == 0 else 10))
			draw_colored_polygon(star, Color("fff0b8"))
		"gift":
			_rect(Rect2(14, 42, 72, 50), Color("ff6f7d"))
			_rect(Rect2(8, 28, 84, 22), Color("ff8a94"), 7)
			_rect(Rect2(42, 28, 16, 64), gold, 3)
			draw_circle(Vector2(36, 20), 12, gold)
			draw_circle(Vector2(64, 20), 12, gold)
		"bag":
			draw_arc(Vector2(50, 36), 20, PI, TAU, 20, Color("6b43c9"), 9, true)
			_rect(Rect2(14, 34, 72, 58), Color("9b72f5"), 16)
			draw_arc(Vector2(50, 54), 17, 0, PI, 20, white, 7, true)
		"calendar":
			_rect(Rect2(10, 16, 80, 76), white, 14)
			_rect(Rect2(10, 16, 80, 26), Color("ff6f7d"), 12)
			draw_polyline(PackedVector2Array([Vector2(30, 66), Vector2(45, 79), Vector2(72, 52)]), Color("43ad55"), 10, true)
		"gear":
			for i in 8:
				draw_circle(Vector2(50, 50) + Vector2.from_angle(i * PI / 4) * 33, 11, Color("66728f"))
			draw_circle(Vector2(50, 50), 33, Color("66728f"))
			draw_circle(Vector2(50, 50), 14, white)
		"play":
			draw_circle(Vector2(50, 50), 45, white)
			draw_colored_polygon(PackedVector2Array([Vector2(39, 27), Vector2(39, 73), Vector2(76, 50)]), Color("4a86e8"))
