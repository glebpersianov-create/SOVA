extends RefCounted
# Заглушка. На этапе 4 здесь будет рекламный SDK, остальной код не меняется.
const Kit = preload("res://kit.gd")
const BANNER_HEIGHT := 150

static func banner() -> Control:
	var l := Kit.label("Место для баннера", 34, Color("8d83b8"))
	l.custom_minimum_size.y = BANNER_HEIGHT
	return l

static func rewarded(host: Control, on_reward: Callable) -> void:
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, 0.92)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.add_child(veil)
	var l := Kit.label("Тестовый ролик…", 56)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.add_child(l)
	await host.get_tree().create_timer(1.5).timeout
	veil.queue_free()
	on_reward.call()
