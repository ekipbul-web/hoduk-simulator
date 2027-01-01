extends Control

var move_vector := Vector2.ZERO
var camera_delta := Vector2.ZERO
var is_sprinting := false
var interact_requested := false

var _move_touch := -1
var _look_touch := -1
var _sprint_touch := -1
var _interact_touch := -1

func _ready() -> void:
	add_to_group("mobile_controls")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < size.x * 0.43 and event.position.y > size.y * 0.38 and _move_touch == -1:
				_move_touch = event.index
				_update_move(event.position)
			elif event.position.x > size.x - 150 and event.position.y > size.y - 155 and _sprint_touch == -1:
				_sprint_touch = event.index
				is_sprinting = true
			elif event.position.x > size.x - 165 and event.position.y > size.y - 300 and event.position.y < size.y - 155 and _interact_touch == -1:
				_interact_touch = event.index
				interact_requested = true
			else:
				_look_touch = event.index
		else:
			if event.index == _move_touch:
				_move_touch = -1
				move_vector = Vector2.ZERO
			if event.index == _look_touch:
				_look_touch = -1
			if event.index == _sprint_touch:
				_sprint_touch = -1
				is_sprinting = false
			if event.index == _interact_touch:
				_interact_touch = -1
			queue_redraw()

	elif event is InputEventScreenDrag:
		if event.index == _move_touch:
			_update_move(event.position)
		elif event.index == _look_touch:
			camera_delta += event.relative
		queue_redraw()

func _update_move(position: Vector2) -> void:
	var center := Vector2(112, size.y - 135)
	move_vector = ((position - center) / 72.0).limit_length(1.0)
	queue_redraw()

func _draw() -> void:
	if not OS.has_feature("mobile"):
		return
	var center := Vector2(112, size.y - 135)
	draw_circle(center, 76, Color(0.02, 0.04, 0.06, 0.38))
	draw_arc(center, 76, 0, TAU, 64, Color(1.0, 0.91, 0.72, 0.95), 5.0)
	var knob := center + move_vector * 48.0
	draw_circle(knob, 28, Color(0.9, 0.85, 0.72, 0.85))
	draw_circle(knob, 21, Color(0.12, 0.2, 0.25, 0.95))

	var interact_center := Vector2(size.x - 86, size.y - 220)
	draw_circle(interact_center, 49, Color(0.05, 0.24, 0.28, 0.78))
	draw_arc(interact_center, 49, 0, TAU, 48, Color(1.0, 0.78, 0.18), 4.0)
	draw_string(ThemeDB.fallback_font, interact_center + Vector2(-31, 7), "KONUŞ", HORIZONTAL_ALIGNMENT_CENTER, 62, 16, Color.WHITE)

	var sprint_center := Vector2(size.x - 86, size.y - 90)
	var sprint_color := Color(1.0, 0.72, 0.12, 0.95) if is_sprinting else Color(0.02, 0.04, 0.06, 0.48)
	draw_circle(sprint_center, 52, sprint_color)
	draw_arc(sprint_center, 52, 0, TAU, 48, Color(1.0, 0.91, 0.72), 4.0)
	draw_string(ThemeDB.fallback_font, sprint_center + Vector2(-27, 7), "KOŞ", HORIZONTAL_ALIGNMENT_CENTER, 54, 20, Color.WHITE)
