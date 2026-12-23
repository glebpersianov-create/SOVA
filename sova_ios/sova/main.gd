extends Control
const Store = preload("res://store.gd")
const Icon = preload("res://icon.gd")
const Kit = preload("res://kit.gd")
const Cell = preload("res://cell.gd")
const Owl = preload("res://owl.gd")
const Ads = preload("res://ads.gd")

var cells: Array = []
var groups: Array = []  # ответы: {cells, done}
var phrase: Array = []
var numbers := {}
var known := {}
var active: Control
var lives := 3
var coins := 0
var locked := false
var scroll: ScrollContainer
var lives_label: Label
var coin_label: Label
var owl: Control

func _ready() -> void:
	var level: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://level_01.json"))
	Store.load_once()
	lives = int(Store.data.lives)
	Kit.background(self)
	var root := VBoxContainer.new()
	root.set_anchors_preset(PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 18)
	add_child(root)
	Kit.safe(self, root)
	var nav := HBoxContainer.new()
	root.add_child(nav)
	var home := Kit.button("‹ Меню", 40, Store.col("key"))
	home.pressed.connect(_leave)
	nav.add_child(home)
	var gap := Control.new()
	gap.size_flags_horizontal = SIZE_EXPAND_FILL
	nav.add_child(gap)
	var gear := Kit.button("Настройки", 40, Store.col("key"))
	gear.pressed.connect(func(): Kit.settings(self, false))
	nav.add_child(gear)

	var top := HBoxContainer.new()
	root.add_child(top)
	owl = Owl.new()
	top.add_child(owl)
	var title := Kit.label(level.theme, 48, Store.col("text"))
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(title)
	var stats := VBoxContainer.new()
	top.add_child(stats)
	lives_label = Kit.label("♥".repeat(lives) + "♡".repeat(3 - lives), 48, Color("ff6b7a"))
	coin_label = Kit.label("%d" % Store.data.coins, 40, Store.col("text"))
	stats.add_child(lives_label)
	stats.add_child(Kit.coin_pill(coin_label))
	var hint := Kit.button("Подсказка\n(%d)" % Store.data.hints, 30, Color("8a5cf0"))
	hint.pressed.connect(func():
		_hint()
		hint.text = "Подсказка\n(%d)" % Store.data.hints)
	top.add_child(hint)

	var head := HFlowContainer.new()
	head.alignment = FlowContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("h_separation", 40)
	root.add_child(head)
	for word in level.phrase.split(" "):
		var row := _row(word)
		head.add_child(row)
		phrase.append_array(row.get_children())

	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 28)
	scroll.add_child(list)
	for item in level.questions:
		var q := Kit.label(item.q, 40, Store.col("text"))
		q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		list.add_child(q)
		var row := _row(item.a)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		list.add_child(row)
		groups.append({"cells": row.get_children(), "done": false})

	_keyboard(root)
	root.add_child(Ads.banner())
	coins = int(Store.data.coins)
	for c in cells:
		if c.letter in Store.data.known:
			known[c.letter] = true
			c.reveal(0.0)
	for g in groups:
		g.done = g.cells.all(func(c): return known.has(c.letter))
	_start.call_deferred()

func _start() -> void:
	_next(phrase.back())
	if lives <= 0:
		_game_over()

func _leave() -> void:
	var box := Kit.sheet(self, "Выйти в меню?\nПрогресс сохранён")
	var b := Kit.button("Да, выйти", 48, Color("4a86e8"))
	b.custom_minimum_size.y = 140
	b.pressed.connect(get_tree().change_scene_to_file.bind("res://main.tscn"))
	box.add_child(b)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_leave()

func _row(word: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	for l in word:
		if not numbers.has(l):
			numbers[l] = numbers.size() + 1
		var c := Cell.new()
		c.setup(l, numbers[l])
		c.tapped.connect(_select)
		row.add_child(c)
		cells.append(c)
	return row

func _keyboard(root: Control) -> void:
	for keys in ["ЙЦУКЕНГШЩЗХЪ", "ФЫВАПРОЛДЖЭ", "ЯЧСМИТЬБЮЁ⌫"]:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 5)
		root.add_child(row)
		for k in keys:
			var b := Kit.button(k, 46, Store.col("key"))
			b.custom_minimum_size = Vector2(82, 126)
			b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
			b.pressed.connect(_type.bind(k, b))
			row.add_child(b)

func _select(c: Control) -> void:
	if locked or c.solved:
		return
	if active and not active.solved:
		active.text.text = ""
		active.set_active(false)
	active = c
	c.set_active(true)
	if c not in phrase:
		var y := scroll.scroll_vertical + c.global_position.y - scroll.global_position.y - scroll.size.y * 0.45
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(scroll, "scroll_vertical", int(maxf(y, 0)), 0.3)

func _type(k: String, key: Control) -> void:
	if locked or active == null or active.solved:
		return
	if k == "⌫":
		active.text.text = ""
		active.set_active(true)
	elif k != active.letter:
		active.wrong(k)
		Kit.tone(self, [180.0, 140.0])
		lives -= 1
		Store.data.lives = lives
		Store.save()
		if Store.data.vibro:
			Input.vibrate_handheld(120)
		lives_label.text = "♥".repeat(lives) + "♡".repeat(3 - lives)
		if lives == 0:
			_game_over()
	else:
		_fly(k, key, active)

# Буква летит по дуге, затем открывает все клетки с тем же номером
func _fly(k: String, key: Control, target: Control) -> void:
	locked = true
	target.text.text = ""
	var ghost := Kit.label(k, 80, Color("4a86e8"))
	ghost.size = Vector2(90, 100)
	ghost.pivot_offset = ghost.size / 2
	add_child(ghost)
	var a := key.global_position
	var b := target.global_position
	var mid := (a + b) / 2 + Vector2(0, -320)
	var t := create_tween().set_parallel()
	t.tween_method(func(p: float): ghost.position = a.lerp(mid, p).lerp(mid.lerp(b, p), p), 0.0, 1.0, 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(ghost, "rotation", TAU, 0.4)
	await t.finished
	ghost.queue_free()
	_open(k, target)

func _open(k: String, origin: Control) -> void:
	known[k] = true
	if k not in Store.data.known:
		Store.data.known.append(k)
		Store.save()
	var from := origin.global_position
	for c in cells:
		if c.letter == k:
			c.reveal(c.global_position.distance_to(from) / 3000.0)
	Kit.tone(self, [660.0, 880.0])
	Kit.sparks(self, from + Vector2(40, 44), Color("8ff0b5"), 14)
	owl.cheer()
	locked = false
	for g in groups:
		if not g.done and g.cells.all(func(c): return known.has(c.letter)):
			g.done = true
			Store.data.coins += 10
			Store.save()
			_word_done(g.cells)
	if phrase.all(func(c): return known.has(c.letter)):
		_win()
	else:
		_next(origin)

func _next(from: Control) -> void:
	var order: Array = []
	for g in groups:
		order.append_array(g.cells)
	order.append_array(phrase)
	var start := order.find(from)
	for i in range(1, order.size()):
		var c = order[(start + i) % order.size()]
		if not c.solved:
			_select(c)
			return

func _word_done(word: Array) -> void:
	await get_tree().create_timer(0.55).timeout
	Kit.jingle(self)
	for c in word:
		c.bounce(1.4)
		Kit.sparks(self, c.global_position + Vector2(40, 44), Color("ffd75e"), 8)
		await get_tree().create_timer(0.06).timeout
	for i in 5:
		var coin := Icon.new("coin", 60)
		coin.position = word[0].global_position + Vector2(i * 40, 0)
		add_child(coin)
		var t := coin.create_tween()
		t.tween_interval(i * 0.07)
		t.tween_property(coin, "position", coin_label.global_position, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		t.tween_callback(func():
			coins += 2
			coin_label.text = "%d" % coins
			Kit.tone(self, [1320.0], 0.05, -18)
			coin.queue_free())

func _hint() -> void:
	if locked or active == null or active.solved:
		return
	locked = true
	if Store.data.hints > 0:
		Store.data.hints -= 1
		Store.save()
		_open(active.letter, active)
	else:
		Ads.rewarded(self, func(): _open(active.letter, active))

func _win() -> void:
	locked = true
	Store.data.done = true
	Store.data.coins += 50
	Store.save()
	await get_tree().create_timer(1.2).timeout
	for c in phrase:
		c.paint(Color("ffd75e"))
		c.bounce(1.5)
		Kit.tone(self, [500.0 + phrase.find(c) * 35.0])
		await get_tree().create_timer(0.09).timeout
	for i in 8:
		Kit.sparks(self, Vector2(randf_range(150, 930), randf_range(300, 1100)), Color.from_hsv(randf(), 0.6, 1), 50)
		Kit.tone(self, [784.0, 1047.0])
		await get_tree().create_timer(0.22).timeout
	coin_label.text = "%d" % Store.data.coins
	_dialog("Фраза раскрыта!\nНаграда: 50 монет", [["В меню", get_tree().change_scene_to_file.bind("res://main.tscn")]])

func _game_over() -> void:
	locked = true
	_dialog("Три ошибки!", [
		["Продолжить за ролик", func(): Ads.rewarded(self, _revive)],
		["Начать заново", _restart]])

func _restart() -> void:
	Store.data.known = []
	Store.data.lives = 3
	Store.save()
	get_tree().reload_current_scene()

func _revive() -> void:
	lives = 1
	Store.data.lives = 1
	Store.save()
	lives_label.text = "♥♡♡"
	active.text.text = ""
	active.set_active(true)
	locked = false

func _dialog(title: String, actions: Array) -> void:
	var veil := ColorRect.new()
	veil.color = Color(0.05, 0.02, 0.15, 0.8)
	veil.set_anchors_preset(PRESET_FULL_RECT)
	add_child(veil)
	var box := VBoxContainer.new()
	box.position = Vector2(140, get_viewport_rect().size.y * 0.35)
	box.size.x = 800
	box.add_theme_constant_override("separation", 36)
	veil.add_child(box)
	box.add_child(Kit.label(title, 64, Color("ffe7a3")))
	for action in actions:
		var b := Kit.button(action[0], 48, Color("8a5cf0"))
		b.custom_minimum_size.y = 150
		b.pressed.connect(func():
			veil.queue_free()
			action[1].call())
		box.add_child(b)
	veil.modulate.a = 0
	veil.create_tween().tween_property(veil, "modulate:a", 1.0, 0.3)
