extends RefCounted
# Сохранение, настройки и цвета темы
static var data := {"sound": true, "vibro": true, "dark": false, "coins": 0, "hints": 1,
	"gift_day": 0, "streak": 0, "known": [], "lives": 3, "done": false}
static var loaded := false

static func load_once() -> void:
	if loaded:
		return
	loaded = true
	if FileAccess.file_exists("user://save.json"):
		var saved = JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
		if saved is Dictionary:
			data.merge(saved, true)

static func save() -> void:
	var f := FileAccess.open("user://save.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

static func col(n: String) -> Color:
	var c: Array = {"bg": ["fdf6f6", "14161b"], "text": ["26324a", "eceff6"], "muted": ["68708a", "aab2c4"],
		"cell": ["ffffff", "2a2f3b"], "key": ["ffffff", "363d4c"], "card": ["fffdfb", "262b37"]}[n]
	return Color(c[1] if data.dark else c[0])

static func today() -> int:
	return int(Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system()) / 86400)
