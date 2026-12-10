extends CanvasLayer
## Interfaz de combate: vida, energia, botin y botones tactiles (atacar, habilidad, gran poder, saltar).

signal atacar
signal habilidad
signal gran_poder
signal saltar
signal cambiar(indice)
signal ascender
signal libros
signal viajar(nacion_id)

var _vida: ProgressBar
var _energia: ProgressBar
var _botin: Label
var _msg: Label
var _b_hab: Button
var _b_gp: Button
var _equipo: Array = []
var _monedas := 0
var _libros_n := 0
var _gemas := 0
var _nivel: Label
var _b_asc: Button
var _viaje: VBoxContainer
var _viaje_btns := {}
var _nivel_prom := 1.0

func _ready() -> void:
	layer = 6
	_vida = _barra(Vector2(20, 20), Color(0.9, 0.3, 0.3))
	_energia = _barra(Vector2(20, 48), Color(0.35, 0.75, 1.0))
	_botin = Label.new()
	_botin.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_botin.offset_left = -480.0
	_botin.offset_right = -20.0
	_botin.offset_top = 20.0
	_botin.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_botin.text = "Eclypsegemas 0   Monedas 0   Libros 0"
	add_child(_botin)
	_msg = Label.new()
	_msg.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_msg.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_msg.offset_top = 90.0
	_msg.add_theme_font_size_override("font_size", 26)
	_msg.modulate.a = 0.0
	add_child(_msg)
	_nivel = Label.new()
	_nivel.position = Vector2(290, 18)
	_nivel.add_theme_font_size_override("font_size", 18)
	add_child(_nivel)
	_b_asc = _arriba("Ascender", 52.0)
	_b_asc.button_down.connect(func() -> void: ascender.emit())
	var b_viaje := _arriba("Viajar", 144.0)
	b_viaje.button_down.connect(func() -> void:
		if _viaje != null:
			_viaje.visible = not _viaje.visible)
	var b_lib := _arriba("Usar libros", 98.0)
	b_lib.button_down.connect(func() -> void: libros.emit())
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
	_monedas = monedas
	_libros_n = libros
	_refrescar_botin()

func set_gemas(n: int) -> void:
	_gemas = n
	_refrescar_botin()

func _refrescar_botin() -> void:
	_botin.text = "Eclypsegemas %d   Monedas %d   Libros %d" % [_gemas, _monedas, _libros_n]

func mostrar(texto: String) -> void:
	_msg.text = texto
	_msg.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(_msg, "modulate:a", 0.0, 0.5)

## Fila de personajes del equipo (arriba a la izquierda). Tocar uno lo pone en juego.
func crear_equipo(nombres: Array, colores: Array) -> void:
	for i in nombres.size():
		var b := Button.new()
		b.text = str(nombres[i]).split(" ")[0]
		b.position = Vector2(20, 90 + i * 80)
		b.size = Vector2(110, 72)
		b.focus_mode = Control.FOCUS_NONE
		b.self_modulate = colores[i]
		var idx := i
		b.button_down.connect(func() -> void: cambiar.emit(idx))
		add_child(b)
		_equipo.append(b)

func set_miembro(i: int, vida_frac: float, energia_frac: float, vivo: bool) -> void:
	if i >= _equipo.size():
		return
	var b: Button = _equipo[i]
	var nombre := b.text.split("\n")[0]
	b.text = "%s\nVida %d%%  E %d%%" % [nombre, int(vida_frac * 100.0), int(energia_frac * 100.0)]
	b.disabled = not vivo

func marcar_activo(i: int) -> void:
	for j in _equipo.size():
		_equipo[j].modulate = Color(1, 1, 1, 1) if j == i else Color(0.6, 0.6, 0.6, 0.85)

func _arriba(texto: String, y: float) -> Button:
	var b := Button.new()
	b.text = texto
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -160.0
	b.offset_right = -20.0
	b.offset_top = y
	b.offset_bottom = y + 40.0
	b.focus_mode = Control.FOCUS_NONE
	add_child(b)
	return b

func set_progreso(nombre: String, nivel: int, rango: int, xp: int, xp_sig: int, tope: int, costo: int) -> void:
	_nivel.text = "%s  Nv %d/%d  Rango %d\nXP %d/%d" % [nombre, nivel, tope, rango, xp, xp_sig]
	_b_asc.text = "Ascender (%d)" % costo

## Lista de naciones para viajar. Se desbloquean al llegar al nivel minimo de cada una.
func crear_viaje(naciones: Array, actual: String) -> void:
	_viaje = VBoxContainer.new()
	_viaje.set_anchors_preset(Control.PRESET_CENTER)
	_viaje.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_viaje.grow_vertical = Control.GROW_DIRECTION_BOTH
	_viaje.visible = false
	add_child(_viaje)
	for n in naciones:
		var b := Button.new()
		b.custom_minimum_size = Vector2(260, 56)
		b.focus_mode = Control.FOCUS_NONE
		var id: String = str(n["id"])
		b.set_meta("nombre", str(n["nombre"]))
		b.set_meta("nivel_min", int(n["nivel_min"]))
		b.set_meta("actual", id == actual)
		b.button_down.connect(func() -> void:
			_viaje.visible = false
			viajar.emit(id))
		_viaje.add_child(b)
		_viaje_btns[id] = b
	set_nivel_prom(_nivel_prom)

func set_nivel_prom(n: float) -> void:
	_nivel_prom = n
	for id in _viaje_btns:
		var b: Button = _viaje_btns[id]
		var req: int = b.get_meta("nivel_min")
		var abierta := n >= float(req) - 0.001
		b.disabled = not abierta or bool(b.get_meta("actual"))
		b.text = "%s%s" % [b.get_meta("nombre"), " (aquí)" if b.get_meta("actual") else ("" if abierta else "  - nivel %d" % req)]
