extends Node2D

enum GameState { PLAYING, WON, LOST }

const PLAYER_SPEED := 220.0
const PLAYER_RADIUS := 14.0
const FUEL_RADIUS := 10.0
const ENEMY_RADIUS := 16.0
const FUEL_TOTAL := 3
const CAR_RECT := Rect2(40, 100, 880, 340)
const EXIT_RECT := Rect2(850, 220, 60, 100)

var player_position := Vector2(100, 270)
var fuel_positions := [Vector2(300, 180), Vector2(580, 370), Vector2(730, 170)]
var collected := [false, false, false]
var enemies := [
	{"position": Vector2(420, 140), "speed": 78.0},
	{"position": Vector2(620, 260), "speed": 92.0},
	{"position": Vector2(760, 390), "speed": 70.0},
]
var health := 3
var invulnerability := 0.0
var game_state := GameState.PLAYING
var snow_time := 0.0


func _ready() -> void:
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		_reset_game()


func _process(delta: float) -> void:
	snow_time += delta
	if game_state == GameState.PLAYING:
		_update_player(delta)
		_update_enemies(delta)
		_update_fuel()
		_check_exit()
	invulnerability = max(invulnerability - delta, 0.0)
	queue_redraw()


func _update_player(delta: float) -> void:
	var direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direction.x += 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		direction.y += 1.0

	if direction.length_squared() > 0.0:
		player_position += direction.normalized() * PLAYER_SPEED * delta
	_clamp_player_position()


func _update_enemies(delta: float) -> void:
	for enemy in enemies:
		var enemy_position: Vector2 = enemy["position"]
		var to_player := player_position - enemy_position
		if to_player.length_squared() > 0.01:
			enemy_position += to_player.normalized() * float(enemy["speed"]) * delta
		enemy_position.x = clamp(enemy_position.x, CAR_RECT.position.x + 20.0, CAR_RECT.end.x - 20.0)
		enemy_position.y = clamp(enemy_position.y, CAR_RECT.position.y + 20.0, CAR_RECT.end.y - 20.0)
		enemy["position"] = enemy_position

		if invulnerability <= 0.0 and player_position.distance_to(enemy_position) < PLAYER_RADIUS + ENEMY_RADIUS:
			health -= 1
			invulnerability = 1.2
			var away := (player_position - enemy_position).normalized()
			if away.length_squared() == 0.0:
				away = Vector2.LEFT
			player_position += away * 36.0
			_clamp_player_position()
			if health <= 0:
				game_state = GameState.LOST


func _update_fuel() -> void:
	for i in range(fuel_positions.size()):
		if not collected[i] and player_position.distance_to(fuel_positions[i]) < PLAYER_RADIUS + FUEL_RADIUS + 4.0:
			collected[i] = true


func _check_exit() -> void:
	if _fuel_count() == FUEL_TOTAL and EXIT_RECT.has_point(player_position):
		game_state = GameState.WON


func _clamp_player_position() -> void:
	player_position.x = clamp(player_position.x, CAR_RECT.position.x + 20.0, CAR_RECT.end.x - 20.0)
	player_position.y = clamp(player_position.y, CAR_RECT.position.y + 20.0, CAR_RECT.end.y - 20.0)


func _fuel_count() -> int:
	var count := 0
	for value in collected:
		if value:
			count += 1
	return count


func _reset_game() -> void:
	player_position = Vector2(100, 270)
	collected = [false, false, false]
	enemies = [
		{"position": Vector2(420, 140), "speed": 78.0},
		{"position": Vector2(620, 260), "speed": 92.0},
		{"position": Vector2(760, 390), "speed": 70.0},
	]
	health = 3
	invulnerability = 0.0
	game_state = GameState.PLAYING
	snow_time = 0.0
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("0b1218"))

	for i in range(24):
		var snow_x := fmod(i * 97.0 + snow_time * 30.0, 960.0)
		var snow_y := 20.0 + fmod(i * 53.0, 70.0)
		draw_circle(Vector2(snow_x, snow_y), 2.0, Color(0.7, 0.8, 0.9, 0.35))
		draw_circle(Vector2(960.0 - snow_x, 470.0 + fmod(i * 31.0, 50.0)), 2.0, Color(0.7, 0.8, 0.9, 0.35))

	draw_rect(CAR_RECT, Color("243442"), true)
	draw_rect(CAR_RECT, Color("8aa0b4"), false, 4.0)
	for x in range(100, 900, 100):
		draw_line(Vector2(x, 110), Vector2(x, 430), Color("2d4354"), 2.0)

	var fuel_count := _fuel_count()
	var exit_open := fuel_count == FUEL_TOTAL
	draw_rect(EXIT_RECT, Color("3d7a4f") if exit_open else Color("5a3540"), true)
	draw_rect(EXIT_RECT, Color("b8f5c8") if exit_open else Color("d08a96"), false, 3.0)

	for i in range(fuel_positions.size()):
		if not collected[i]:
			draw_circle(fuel_positions[i], FUEL_RADIUS, Color("f2c14e"))
			draw_circle(fuel_positions[i], FUEL_RADIUS + 5.0, Color(0.95, 0.76, 0.31, 0.25), false, 2.0)

	for enemy in enemies:
		var enemy_position: Vector2 = enemy["position"]
		draw_circle(enemy_position, ENEMY_RADIUS, Color("b84a5a"))
		draw_circle(enemy_position, ENEMY_RADIUS + 4.0, Color(0.72, 0.29, 0.35, 0.25), false, 2.0)

	if invulnerability <= 0.0 or int(invulnerability * 10.0) % 2 == 0:
		draw_circle(player_position, PLAYER_RADIUS, Color("e8f1f5"))
		draw_circle(player_position + Vector2(4, -4), 4.0, Color("8aa0b4"))

	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(50, 55), "LAST CAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("e8f1f5"))
	var objective := "Reach the green exit"
	if fuel_count < FUEL_TOTAL:
		objective = "Collect fuel cells (%d/%d)" % [fuel_count, FUEL_TOTAL]
	draw_string(font, Vector2(50, 85), objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("b8c7d1"))
	draw_string(font, Vector2(700, 55), "Health: %d" % health, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("e8f1f5"))
	draw_string(font, Vector2(50, 490), "Move: WASD / arrows    Restart: R", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8aa0b4"))

	if game_state != GameState.PLAYING:
		draw_rect(Rect2(0, 0, 960, 540), Color(0.02, 0.05, 0.07, 0.78), true)
		var title := "YOU ESCAPED" if game_state == GameState.WON else "THE COLD TOOK YOU"
		var title_color := Color("b8f5c8") if game_state == GameState.WON else Color("d08a96")
		draw_string(font, Vector2(300, 260), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 42, title_color)
		draw_string(font, Vector2(350, 300), "Press R to play again", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("e8f1f5"))
