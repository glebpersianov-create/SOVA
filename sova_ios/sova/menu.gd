extends Control
const Kit = preload("res://kit.gd")
const Store = preload("res://store.gd")
const Owl = preload("res://owl.gd")
const Ads = preload("res://ads.gd")
const Icon = preload("res://icon.gd")

var coins: Label
var gift_info: Label
var root := VBoxContainer.new()

func _ready() -> void:
	Store.load_once()
	Kit.background(self)
	root.set_anchors_preset(PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 40)
	add_child(root)
	Kit.safe(self, root)

	var top := HBoxContainer.new()
	root.add_child(top)
	coins = Kit.label("", 52, Store.col("text"))
	top.add_child(Kit.coin_pill(coins))
	var gap := Control.new()
	gap.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(gap)
	var gear := Kit.button("", 40, Store.col("card"))
	gear.custom_minimum_size = Vector2(120, 120)
	var gear_icon := Icon.new("gear", 72)
	gear_icon.position = Vector2(24, 20)
	gear.add_child(gear_icon)
	gear.pressed.connect(func(): Kit.settings(self, true))
	top.add_child(gear)

	root.add_child(Kit.label("Совиные шифры", 92, Store.col("text")))
	var owl := Owl.new()
	owl.size_flags_horizontal = SIZE_SHRINK_CENTER
	root.add_child(owl)
	var daily := Kit.card("calendar", "Ежедневный уровень", "Скоро откроется", Store.col("card"), 200)
	daily.disabled = true
	root.add_child(daily)
	root.add_child(Kit.label("Тайны природы: " + ("пройдено" if Store.data.done else "уровень 1"), 46, Store.col("muted")))
	var space := Control.new()
	space.size_flags_vertical = SIZE_EXPAND_FILL
	root.add_child(space)

	var gift := Kit.card("gift", "Подарок дня", " ", Store.col("card"), 200)
	gift_info = gift.get_meta("sub")
	gift.pressed.connect(_gift)
	root.add_child(gift)
	var shop := Kit.card("bag", "Магазин", "Подсказки для трудных слов", Store.col("card"), 200)
	shop.pressed.connect(_shop)
	root.add_child(shop)
	var play := Kit.card("play", "Играть снова" if Store.data.done else "Начать игру", "Уровень 1", Color("4a86e8"), 230)
	play.pressed.connect(_play)
	root.add_child(play)

	var timer := Timer.new()
	timer.autostart = true
	timer.timeout.connect(_tick)
	add_child(timer)
	_tick()
	_refresh()

func _refresh() -> void:
	coins.text = "%d" % Store.data.coins

func _gift_ready() -> bool:
	return Store.today() > int(Store.data.gift_day)

func _countdown() -> String:
	var d := Time.get_datetime_dict_from_system()
	var left: int = 86400 - (d.hour * 3600 + d.minute * 60 + d.second)
	return "%02d:%02d:%02d" % [left / 3600, left / 60 % 60, left % 60]

func _tick() -> void:
	gift_info.text = "Можно забрать!" if _gift_ready() else "Следующий через " + _countdown()

func _play() -> void:
	if Store.data.done:
		Store.data.merge({"done": false, "known": [], "lives": 3}, true)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.2)
	t.tween_callback(get_tree().change_scene_to_file.bind("res://game.tscn"))

func _gift() -> void:
	var box := Kit.sheet(self, "Подарок дня")
	if _gift_ready():
		var day := Store.today()
		Store.data.streak = int(Store.data.streak) + 1 if day - int(Store.data.gift_day) == 1 else 1
		var prize := 20 + 10 * mini(int(Store.data.streak), 7)
		Store.data.gift_day = day
		Store.data.coins += prize
		Store.save()
		_refresh()
		_tick()
		box.add_child(Kit.label("+%d монет\nДней подряд: %d" % [prize, Store.data.streak], 64, Color("d98e04")))
		Kit.jingle(self)
		Kit.sparks(self, get_viewport_rect().size * Vector2(0.5, 0.65), Color("f5a623"), 60)
	var wait := Kit.label("", 48, Store.col("muted"))
	box.add_child(wait)
	var update := func():
		wait.text = "Подарок снова доступен!" if _gift_ready() else "Следующий подарок через\n" + _countdown()
	update.call()
	var timer := Timer.new()
	timer.autostart = true
	timer.timeout.connect(update)
	wait.add_child(timer)

func _shop() -> void:
	var box := Kit.sheet(self, "Магазин подсказок")
	var have := Kit.label("У вас подсказок: %d" % Store.data.hints, 46, Store.col("muted"))
	box.add_child(have)
	var free := Kit.card("play", "+1 подсказка", "За одну рекламу", Color("43ad55"), 180)
	free.pressed.connect(func(): Ads.rewarded(self, _buy.bind(1, 0, have)))
	box.add_child(free)
	for offer in [[1, 50, "1 подсказка"], [3, 120, "3 подсказки"]]:
		var item := Kit.card("coin", offer[2], "%d монет" % offer[1], Color("8a5cf0"), 180)
		item.pressed.connect(_buy.bind(offer[0], offer[1], have))
		box.add_child(item)

func _buy(count: int, price: int, have: Label) -> void:
	if Store.data.coins < price:
		have.text = "Не хватает монет"
		return
	Store.data.coins -= price
	Store.data.hints += count
	Store.save()
	_refresh()
	have.text = "У вас подсказок: %d" % Store.data.hints

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var box := Kit.sheet(self, "Выйти из игры?")
		var quit := Kit.button("Да, выйти", 46, Color("4a86e8"))
		quit.custom_minimum_size.y = 140
		quit.pressed.connect(get_tree().quit)
		box.add_child(quit)
