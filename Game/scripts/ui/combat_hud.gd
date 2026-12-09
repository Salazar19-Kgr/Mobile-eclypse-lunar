extends CanvasLayer
## Interfaz de combate: vida, energia, botin y botones tactiles (atacar, habilidad, gran poder, saltar).

signal atacar
signal habilidad
signal gran_poder
signal saltar

var _vida: ProgressBar
var _energia: ProgressBar
var _botin: Label
var _msg: Label
var _b_hab: Button
var _b_gp: Button
var _energia_llena := false

func _ready() -> void:
	layer = 6
	_vida = _barra(Vector2(20, 20), Color(0.9, 0.3, 0.3))
	_energia = _barra(Vector2(20, 48), Color(0.35, 0.75, 1.0))
	_botin = Label.new()
	_botin.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_botin.offset_left = -240.0
	_botin.offset_right = -20.0
	_botin.offset_top = 20.0
	_botin.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_botin.text = "Monedas 0   Libros 0"
	add_child(_botin)
	_msg = Label.new()
	_msg.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_msg.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_msg.offset_top = 90.0
	_msg.add_theme_font_size_override("font_size", 26)
	_msg.modulate.a = 0.0
	add_child(_msg)
	var atk := _boton("Atacar", Vector2(120, 120), 40.0, 40.0)
	atk.button_down.connect(func() -> void: atacar.emit())
	_b_hab = _boton("Habilidad", Vector2(90, 90), 180.0, 50.0)
	_b_hab.button_down.connect(func() -> void: habilidad.emit())
	_b_gp = _boton("Gran poder", Vector2(90, 90), 160.0, 150.0)
	_b_gp.disabled = true
	_b_gp.button_down.connect(func() -> void: gran_poder.emit())
	var salto := _boton("Saltar", Vector2(80, 80), 50.0, 180.0)
	salto.button_down.connect(func() -> void: saltar.emit())

func _barra(pos: Vector2, c: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.position = pos
	b.custom_minimum_size = Vector2(260, 20)
	b.size = Vector2(260, 20)
	b.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = c
	b.add_theme_stylebox_override("fill", fill)
	add_child(b)
	return b

func _boton(texto: String, tam: Vector2, m_der: float, m_inf: float) -> Button:
	var b := Button.new()
	b.text = texto
	b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	b.offset_left = -m_der - tam.x
	b.offset_right = -m_der
	b.offset_top = -m_inf - tam.y
	b.offset_bottom = -m_inf
	b.focus_mode = Control.FOCUS_NONE
	add_child(b)
	return b

func set_vida(v: float, m: float) -> void:
	_vida.max_value = m
	_vida.value = v

func set_energia(e: float, m: float) -> void:
	_energia.max_value = m
	_energia.value = e
	_b_gp.disabled = e < m
	_b_gp.text = "GRAN\nPODER" if e >= m else "Gran poder"

func set_enfriamiento(restante: float, _total: float) -> void:
	_b_hab.text = "Habilidad" if restante <= 0.0 else "%.1f" % restante
	_b_hab.disabled = restante > 0.0

func set_botin(monedas: int, libros: int) -> void:
	_botin.text = "Monedas %d   Libros %d" % [monedas, libros]

func mostrar(texto: String) -> void:
	_msg.text = texto
	_msg.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(_msg, "modulate:a", 0.0, 0.5)
