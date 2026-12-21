extends Node2D

const PLAYER_SPEED := 220.0
const PLAYER_RADIUS := 14.0
const FUEL_RADIUS := 10.0
const CAR_RECT := Rect2(40, 100, 880, 340)
const EXIT_RECT := Rect2(850, 220, 60, 100)

var player_position := Vector2(100, 270)
var fuel_position := Vector2(450, 270)
var has_fuel := false
var game_won := false


func _ready() -> void:
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		_reset_game()


func _process(delta: float) -> void:
	if game_won:
		queue_redraw()
		return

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

	player_position.x = clamp(player_position.x, CAR_RECT.position.x + 20.0, CAR_RECT.end.x - 20.0)
	player_position.y = clamp(player_position.y, CAR_RECT.position.y + 20.0, CAR_RECT.end.y - 20.0)

	if not has_fuel and player_position.distance_to(fuel_position) < PLAYER_RADIUS + FUEL_RADIUS:
		has_fuel = true

	if has_fuel and EXIT_RECT.has_point(player_position):
		game_won = true

	queue_redraw()


func _reset_game() -> void:
	player_position = Vector2(100, 270)
	has_fuel = false
	game_won = false
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("101820"))
	draw_rect(CAR_RECT, Color("243442"), true)
	draw_rect(CAR_RECT, Color("8aa0b4"), false, 4.0)

	for x in range(100, 900, 100):
		draw_line(Vector2(x, 110), Vector2(x, 430), Color("2d4354"), 2.0)

	draw_rect(EXIT_RECT, Color("3d7a4f") if has_fuel else Color("5a3540"), true)
	draw_rect(EXIT_RECT, Color("b8f5c8") if has_fuel else Color("d08a96"), false, 3.0)

	if not has_fuel:
		draw_circle(fuel_position, FUEL_RADIUS, Color("f2c14e"))
		draw_circle(fuel_position, FUEL_RADIUS + 5.0, Color(0.95, 0.76, 0.31, 0.25), false, 2.0)

	draw_circle(player_position, PLAYER_RADIUS, Color("e8f1f5"))
	draw_circle(player_position + Vector2(4, -4), 4.0, Color("8aa0b4"))

	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(50, 60), "LAST CAR - PROTOTYPE", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("e8f1f5"))
	var objective := "Find the fuel cell" if not has_fuel else "Reach the green exit"
	draw_string(font, Vector2(50, 90), objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("b8c7d1"))
	draw_string(font, Vector2(50, 490), "Move: WASD / arrows    Restart: R", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8aa0b4"))

	if game_won:
		draw_rect(Rect2(0, 0, 960, 540), Color(0.02, 0.05, 0.07, 0.75), true)
		draw_string(font, Vector2(330, 260), "YOU ESCAPED", HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Color("b8f5c8"))
		draw_string(font, Vector2(330, 300), "Press R to play again", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("e8f1f5"))
