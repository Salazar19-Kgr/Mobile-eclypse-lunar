extends Control
## Controles tactiles: joystick en la mitad izquierda de la pantalla y giro de camara con el dedo en la derecha.
## En el ordenador tambien funciona con el raton (izquierda = mover, derecha = girar).

var move_vector := Vector2.ZERO
var look_delta := Vector2.ZERO

const RADIUS := 90.0
var _move_id := -999
var _look_id := -999
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

## Devuelve y borra el giro acumulado desde la ultima llamada.
func take_look() -> Vector2:
	var d := look_delta
	look_delta = Vector2.ZERO
	return d

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_press(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag:
		_drag(event.index, event.position, event.relative)
	elif not DisplayServer.is_touchscreen_available():
		if event is InputEventMouseButton:
			_press(-1, event.position, event.pressed)
		elif event is InputEventMouseMotion:
			_drag(-1, event.position, event.relative)

func _press(index: int, pos: Vector2, pressed: bool) -> void:
	if pressed:
		if pos.x < size.x * 0.5:
			_move_id = index
			_origin = pos
			_knob = Vector2.ZERO
		else:
			_look_id = index
	else:
		if index == _move_id:
			_move_id = -999
			move_vector = Vector2.ZERO
			_knob = Vector2.ZERO
		if index == _look_id:
			_look_id = -999
	queue_redraw()

func _drag(index: int, pos: Vector2, rel: Vector2) -> void:
	if index == _move_id:
		_knob = (pos - _origin).limit_length(RADIUS)
		move_vector = _knob / RADIUS
		queue_redraw()
	elif index == _look_id:
		look_delta += rel

func _draw() -> void:
	if _move_id == -999:
		return
	draw_circle(_origin, RADIUS, Color(0.7, 0.85, 1.0, 0.12))
	draw_arc(_origin, RADIUS, 0.0, TAU, 48, Color(1.0, 0.83, 0.42, 0.6), 2.0)
	draw_circle(_origin + _knob, 34.0, Color(0.9, 0.95, 1.0, 0.55))
