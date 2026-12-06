extends Control
# Joystick flotante (mitad izquierda), cámara por arrastre (mitad derecha)
# y botones SALTAR / CORRER / CÁMARA.

signal jump_pressed
signal camera_toggled

var move_vector := Vector2.ZERO
var sprinting := false
var _look_delta := Vector2.ZERO

const JOY_RADIUS := 110.0
const BTN_RADIUS := 55.0

var _joy_index := -1
var _joy_center := Vector2.ZERO
var _joy_pos := Vector2.ZERO
var _look_index := -1
var _sprint_index := -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func consume_look() -> Vector2:
	var d := _look_delta
	_look_delta = Vector2.ZERO
	return d


func _jump_center() -> Vector2:
	return Vector2(size.x - 140.0, size.y - 150.0)


func _sprint_center() -> Vector2:
	return Vector2(size.x - 300.0, size.y - 90.0)


func _cam_center() -> Vector2:
	return Vector2(size.x - 90.0, 90.0)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_on_press(event.index, event.position)
		else:
			_on_release(event.index)
	elif event is InputEventScreenDrag:
		_on_drag(event.index, event.position, event.relative)


func _on_press(i: int, pos: Vector2) -> void:
	if pos.distance_to(_jump_center()) <= BTN_RADIUS:
		jump_pressed.emit()
		return
	if pos.distance_to(_cam_center()) <= BTN_RADIUS * 0.7:
		camera_toggled.emit()
		return
	if pos.distance_to(_sprint_center()) <= BTN_RADIUS:
		_sprint_index = i
		sprinting = true
		queue_redraw()
		return
	if pos.x < size.x * 0.5:
		if _joy_index == -1:
			_joy_index = i
			_joy_center = pos
			_joy_pos = pos
	else:
		if _look_index == -1:
			_look_index = i
	queue_redraw()


func _on_release(i: int) -> void:
	if i == _joy_index:
		_joy_index = -1
		move_vector = Vector2.ZERO
	if i == _look_index:
		_look_index = -1
	if i == _sprint_index:
		_sprint_index = -1
		sprinting = false
	queue_redraw()


func _on_drag(i: int, pos: Vector2, rel: Vector2) -> void:
	if i == _joy_index:
		move_vector = ((pos - _joy_center) / JOY_RADIUS).limit_length(1.0)
		_joy_pos = _joy_center + move_vector * JOY_RADIUS
		queue_redraw()
	elif i == _look_index:
		_look_delta += rel


func _draw() -> void:
	var base := _joy_center if _joy_index != -1 else Vector2(170.0, size.y - 170.0)
	var knob := _joy_pos if _joy_index != -1 else base
	draw_circle(base, JOY_RADIUS, Color(1, 1, 1, 0.12))
	draw_arc(base, JOY_RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 3.0)
	draw_circle(knob, 45.0, Color(1, 1, 1, 0.35))

	_draw_button(_jump_center(), BTN_RADIUS, "SALTAR", false)
	_draw_button(_sprint_center(), BTN_RADIUS, "CORRER", sprinting)
	_draw_button(_cam_center(), BTN_RADIUS * 0.7, "CAM", false)


func _draw_button(c: Vector2, r: float, text: String, active: bool) -> void:
	draw_circle(c, r, Color(1, 1, 1, 0.35 if active else 0.15))
	draw_arc(c, r, 0.0, TAU, 32, Color(1, 1, 1, 0.5), 2.0)
	var font := ThemeDB.fallback_font
	var fs := 18
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, c + Vector2(-w * 0.5, 6.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 0.9))
