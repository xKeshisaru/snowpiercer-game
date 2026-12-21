extends Node2D

const SAVE_PATH := "user://last_car_save.json"
const OFFLINE_CAP_SECONDS := 28800.0
const SAVE_INTERVAL := 5.0
const GOAL_FUEL := 1000.0

var fuel := 0.0
var total_fuel := 0.0
var furnace_level := 0
var boiler_level := 0
var exchanger_level := 0
var snow_time := 0.0
var save_timer := 0.0
var offline_message := ""
var offline_message_time := 0.0

var upgrade_names := ["Furnace", "Boiler", "Heat exchanger"]
var upgrade_effects := ["+1 fuel/sec", "+3 fuel/sec", "+20% production"]
var upgrade_rects := [
	Rect2(50, 300, 260, 140),
	Rect2(350, 300, 260, 140),
	Rect2(650, 300, 260, 140),
]


func _ready() -> void:
	_load_game()
	queue_redraw()


func _exit_tree() -> void:
	_save_game()


func _process(delta: float) -> void:
	snow_time += delta
	var produced := _production_rate() * delta
	fuel += produced
	total_fuel += produced
	save_timer += delta
	if save_timer >= SAVE_INTERVAL:
		save_timer = 0.0
		_save_game()
	offline_message_time = max(offline_message_time - delta, 0.0)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		for i in range(upgrade_rects.size()):
			if upgrade_rects[i].has_point(event.position):
				_buy_upgrade(i)
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:
				_buy_upgrade(0)
			KEY_2:
				_buy_upgrade(1)
			KEY_3:
				_buy_upgrade(2)
			KEY_R:
				if event.shift_pressed:
					_reset_progress()


func _buy_upgrade(index: int) -> void:
	var cost := _upgrade_cost(index)
	if fuel < cost:
		return
	fuel -= cost
	match index:
		0:
			furnace_level += 1
		1:
			boiler_level += 1
		2:
			exchanger_level += 1
	_save_game()
	queue_redraw()


func _upgrade_cost(index: int) -> float:
	var base_cost: float = [20.0, 100.0, 250.0][index]
	var multiplier: float = [1.55, 1.65, 2.0][index]
	return base_cost * pow(multiplier, _upgrade_level(index))


func _upgrade_level(index: int) -> int:
	match index:
		0:
			return furnace_level
		1:
			return boiler_level
		2:
			return exchanger_level
	return 0


func _production_rate() -> float:
	var base := 1.0 + furnace_level + boiler_level * 3.0
	return base * (1.0 + exchanger_level * 0.2)


func _reset_progress() -> void:
	fuel = 0.0
	total_fuel = 0.0
	furnace_level = 0
	boiler_level = 0
	exchanger_level = 0
	offline_message = ""
	offline_message_time = 0.0
	_save_game()
	queue_redraw()


func _save_game() -> void:
	var data := {
		"fuel": fuel,
		"total_fuel": total_fuel,
		"furnace_level": furnace_level,
		"boiler_level": boiler_level,
		"exchanger_level": exchanger_level,
		"last_saved": Time.get_unix_time_from_system(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))


func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var data = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	fuel = float(data.get("fuel", 0.0))
	total_fuel = float(data.get("total_fuel", 0.0))
	furnace_level = int(data.get("furnace_level", 0))
	boiler_level = int(data.get("boiler_level", 0))
	exchanger_level = int(data.get("exchanger_level", 0))
	var now := Time.get_unix_time_from_system()
	var last_saved := float(data.get("last_saved", now))
	var elapsed := clamp(now - last_saved, 0.0, OFFLINE_CAP_SECONDS)
	if elapsed > 1.0:
		var offline_fuel := _production_rate() * elapsed
		fuel += offline_fuel
		total_fuel += offline_fuel
		offline_message = "Welcome back: +%d fuel" % int(offline_fuel)
		offline_message_time = 8.0


func _label(font: Font, at: Vector2, text: String, size: int, color: Color) -> void:
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("0b1218"))

	for i in range(24):
		var snow_x := fmod(i * 97.0 + snow_time * 30.0, 960.0)
		var snow_y := 20.0 + fmod(i * 53.0, 70.0)
		draw_circle(Vector2(snow_x, snow_y), 2.0, Color(0.7, 0.8, 0.9, 0.35))
		draw_circle(Vector2(960.0 - snow_x, 470.0 + fmod(i * 31.0, 50.0)), 2.0, Color(0.7, 0.8, 0.9, 0.35))

	var font := ThemeDB.fallback_font
	_label(font, Vector2(50, 55), "LAST CAR IDLE", 26, Color("e8f1f5"))
	_label(font, Vector2(50, 105), "Fuel: %d" % int(fuel), 32, Color("f2c14e"))
	_label(font, Vector2(50, 140), "Production: %.1f fuel/sec" % _production_rate(), 18, Color("b8c7d1"))
	_label(font, Vector2(50, 170), "Furnace %d    Boiler %d    Exchanger %d" % [furnace_level, boiler_level, exchanger_level], 16, Color("8aa0b4"))

	if offline_message_time > 0.0:
		_label(font, Vector2(50, 200), offline_message, 18, Color("b8f5c8"))

	_label(font, Vector2(50, 225), "Lifetime fuel: %d / %d" % [int(total_fuel), int(GOAL_FUEL)], 16, Color("b8c7d1"))
	var progress := clamp(total_fuel / GOAL_FUEL, 0.0, 1.0)
	draw_rect(Rect2(50, 235, 860, 20), Color("1b2833"), true)
	draw_rect(Rect2(50, 235, 860.0 * progress, 20), Color("f2c14e"), true)

	for i in range(upgrade_rects.size()):
		var rect: Rect2 = upgrade_rects[i]
		var cost := _upgrade_cost(i)
		var affordable := fuel >= cost
		draw_rect(rect, Color("2d4354") if affordable else Color("1b2833"), true)
		draw_rect(rect, Color("8aa0b4") if affordable else Color("405464"), false, 2.0)
		_label(font, rect.position + Vector2(15, 30), upgrade_names[i], 20, Color("e8f1f5"))
		_label(font, rect.position + Vector2(15, 58), upgrade_effects[i], 16, Color("b8c7d1"))
		_label(font, rect.position + Vector2(15, 88), "Level: %d" % _upgrade_level(i), 16, Color("b8c7d1"))
		_label(font, rect.position + Vector2(15, 118), "Cost: %d fuel  [%d]" % [int(cost), i + 1], 16, Color("f2c14e") if affordable else Color("8aa0b4"))

	_label(font, Vector2(50, 500), "Click an upgrade or press 1 / 2 / 3. Progress saves automatically.", 16, Color("8aa0b4"))
	_label(font, Vector2(50, 525), "Offline production is capped at 8 hours. Shift+R resets progress.", 16, Color("8aa0b4"))
