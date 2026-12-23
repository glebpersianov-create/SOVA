extends Control
const Kit = preload("res://kit.gd")
signal tapped(cell)

var letter := ""
var number := 0
var solved := false
var body := Control.new()
var face := Panel.new()
var text := Kit.label("", 54)
var press_pos := Vector2.ZERO

func setup(l: String, n: int) -> void:
	letter = l
	number = n
	custom_minimum_size = Vector2(80, 122)
	mouse_filter = Control.MOUSE_FILTER_PASS
	body.size = custom_minimum_size
	body.pivot_offset = body.size / 2
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)
	face.size = Vector2(80, 88)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(face)
	text.size = face.size
	body.add_child(text)
	var num := Kit.label(str(n), 28, Kit.Store.col("muted"))
	num.position.y = 88
	num.size = Vector2(80, 34)
	body.add_child(num)
	text.add_theme_color_override("font_color", Kit.Store.col("text"))
	paint(Kit.Store.col("cell"))

func paint(c: Color) -> void:
	face.add_theme_stylebox_override("panel", Kit.box(c, 18))

func set_active(on: bool) -> void:
	if solved:
		return
	paint(Color("ffc445") if on else Kit.Store.col("cell"))
	if on:
		bounce(1.15)

func bounce(power := 1.25) -> void:
	var t := body.create_tween()
	t.tween_property(body, "scale", Vector2.ONE * power, 0.1)
	t.tween_property(body, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func reveal(delay: float) -> void:
	solved = true
	var t := body.create_tween()
	t.tween_interval(delay)
	t.tween_property(body, "scale:x", 0.0, 0.1)
	t.tween_callback(func():
		text.text = letter
		text.modulate = Color.WHITE
		paint(Color("2f9e62") if Kit.Store.data.dark else Color("a5ebc1")))
	t.tween_property(body, "scale:x", 1.0, 0.12)
	t.tween_callback(bounce)

func wrong(l: String) -> void:
	text.text = l
	text.modulate = Color.WHITE
	paint(Color("ff6b7a"))
	var t := body.create_tween()
	for x in [-18, 16, -12, 8, 0]:
		t.tween_property(body, "position:x", float(x), 0.05)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			press_pos = e.global_position
		elif press_pos.distance_to(e.global_position) < 20:
			tapped.emit(self)
