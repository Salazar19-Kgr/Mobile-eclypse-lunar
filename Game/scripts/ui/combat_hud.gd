extends CanvasLayer
## Interfaz de juego: radar, vida/energia, equipo a la derecha, botones redondos de accion y moneda arriba.
## Conserva las mismas senales y metodos que usa el mundo y el combate.

const UiEstilo := preload("res://scripts/ui/ui_estilo.gd")

signal atacar
signal habilidad
signal gran_poder
signal saltar
signal cambiar(indice)
signal ascender
signal libros
signal viajar(nacion_id)
signal menu

## Radar circular: muestra a los enemigos cercanos girando con la camara.
class Radar extends Control:
	const ALCANCE := 45.0
	var jugador: Node3D

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5 - 3.0
		draw_circle(c, r, Color(0.04, 0.09, 0.22, 0.78))
		draw_arc(c, r * 0.5, 0.0, TAU, 32, Color(0.5, 0.7, 1.0, 0.18), 1.5)
		draw_arc(c, r, 0.0, TAU, 48, Color(0.96, 0.8, 0.45), 2.5)
		if jugador == null or not is_instance_valid(jugador):
			return
		var cam := get_viewport().get_camera_3d()
		var yaw := cam.global_rotation.y if cam != null else 0.0
		var sy := sin(yaw)
		var cy := cos(yaw)
		var fuente := ThemeDB.fallback_font
		draw_string(fuente, c + Vector2(sy, -cy) * (r - 10.0) - Vector2(5, -5), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.9, 0.6))
		for e in get_tree().get_nodes_in_group("enemigos"):
			if not (e is Node3D):
				continue
			var d: Vector3 = e.global_position - jugador.global_position
			var p := Vector2(d.x * cy - d.z * sy, d.x * sy + d.z * cy) / ALCANCE * r
			if p.length() > r - 5.0:
				p = p.normalized() * (r - 5.0)
			draw_circle(c + p, 3.5, Color(1.0, 0.35, 0.3))
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -8), c + Vector2(6, 6), c + Vector2(0, 3), c + Vector2(-6, 6)]), Color(0.6, 0.9, 1.0))

var _radar: Radar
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
var _mision: Label
var _b_asc: Button
var _viaje: VBoxContainer
var _viaje_btns := {}
var _nivel_prom := 1.0

func _ready() -> void:
	layer = 6
	_radar = Radar.new()
	_radar.position = Vector2(16, 16)
	_radar.size = Vector2(150, 150)
	_radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_radar)
	_nivel = Label.new()
	_nivel.position = Vector2(180, 14)
	_nivel.add_theme_font_size_override("font_size", 20)
	_nivel.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.15))
	_nivel.add_theme_constant_override("outline_size", 6)
	add_child(_nivel)
	_vida = _barra(Vector2(180, 74), Color(0.45, 0.88, 0.36))
	_energia = _barra(Vector2(180, 98), Color(0.4, 0.75, 1.0))
	var pastilla := PanelContainer.new()
	pastilla.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pastilla.offset_left = -520.0
	pastilla.offset_right = -16.0
	pastilla.offset_top = 14.0
	pastilla.offset_bottom = 58.0
	pastilla.add_theme_stylebox_override("panel", UiEstilo.caja(UiEstilo.FONDO, UiEstilo.ORO, 22))
	pastilla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pastilla)
	_botin = Label.new()
	_botin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_botin.add_theme_font_size_override("font_size", 18)
	_botin.text = "Gemas 0    Monedas 0    Libros 0"
	pastilla.add_child(_botin)
	_msg = Label.new()
	_msg.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_msg.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_msg.offset_top = 90.0
	_msg.add_theme_font_size_override("font_size", 28)
	_msg.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.15))
	_msg.add_theme_constant_override("outline_size", 8)
	_msg.modulate.a = 0.0
	add_child(_msg)
	_b_asc = _lateral("Ascender", 184.0)
	_b_asc.button_down.connect(func() -> void: ascender.emit())
	var b_lib := _lateral("Usar libros", 232.0)
	b_lib.button_down.connect(func() -> void: libros.emit())
	var b_viaje := _lateral("Viajar", 280.0)
	b_viaje.button_down.connect(func() -> void:
		if _viaje != null:
			_viaje.visible = not _viaje.visible)
	var b_menu := _lateral("Menú", 328.0)
	b_menu.button_down.connect(func() -> void: menu.emit())
	_mision = Label.new()
	_mision.position = Vector2(180, 126)
	_mision.custom_minimum_size = Vector2(330, 0)
	_mision.size = Vector2(330, 0)
	_mision.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mision.add_theme_font_size_override("font_size", 16)
	_mision.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	_mision.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.15))
	_mision.add_theme_constant_override("outline_size", 6)
	add_child(_mision)
	var atk := _boton("Atacar", 118.0, 40.0, 40.0, Color(0.55, 0.2, 0.18, 0.9))
	atk.button_down.connect(func() -> void: atacar.emit())
	_b_hab = _boton("Habilidad", 88.0, 178.0, 34.0, Color(0.1, 0.3, 0.55, 0.9))
	_b_hab.button_down.connect(func() -> void: habilidad.emit())
	_b_gp = _boton("Gran poder", 92.0, 150.0, 140.0, Color(0.5, 0.36, 0.08, 0.92))
	_b_gp.disabled = true
	_b_gp.button_down.connect(func() -> void: gran_poder.emit())
	var salto := _boton("Saltar", 72.0, 40.0, 172.0, Color(0.12, 0.26, 0.2, 0.9))
	salto.button_down.connect(func() -> void: saltar.emit())

## Seguimiento de la mision actual bajo el radar.
func set_mision(titulo: String, objetivo: String) -> void:
	_mision.text = "" if titulo == "" else "◆ %s\n%s" % [titulo, objetivo]

func set_jugador(n: Node3D) -> void:
	_radar.jugador = n

func _barra(pos: Vector2, c: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.position = pos
	b.custom_minimum_size = Vector2(250, 16)
	b.size = Vector2(250, 16)
	b.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = c
	fill.set_corner_radius_all(8)
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.03, 0.05, 0.14, 0.75)
	fondo.set_corner_radius_all(8)
	fondo.border_color = UiEstilo.ORO.darkened(0.3)
	fondo.set_border_width_all(1)
	b.add_theme_stylebox_override("fill", fill)
	b.add_theme_stylebox_override("background", fondo)
	add_child(b)
	return b

func _boton(texto: String, diametro: float, m_der: float, m_inf: float, color: Color) -> Button:
	var b := Button.new()
	b.text = texto
	b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	b.offset_left = -m_der - diametro
	b.offset_right = -m_der
	b.offset_top = -m_inf - diametro
	b.offset_bottom = -m_inf
	b.add_theme_font_size_override("font_size", 15)
	UiEstilo.redondo(b, color, diametro)
	add_child(b)
	return b

func _lateral(texto: String, y: float) -> Button:
	var b := Button.new()
	b.text = texto
	b.position = Vector2(16, y)
	b.size = Vector2(150, 40)
	b.custom_minimum_size = Vector2(150, 40)
	UiEstilo.boton(b, UiEstilo.FONDO, UiEstilo.ORO, 12)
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
	_b_gp.self_modulate = Color(1.6, 1.4, 0.8) if e >= m else Color.WHITE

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
	_botin.text = "Gemas %d    Monedas %d    Libros %d" % [_gemas, _monedas, _libros_n]

func mostrar(texto: String) -> void:
	_msg.text = texto
	_msg.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(_msg, "modulate:a", 0.0, 0.5)

## Lista del equipo a la derecha: circulo del elemento, nombre, barra de vida y tecla. Tocar uno lo pone en juego.
func crear_equipo(nombres: Array, colores: Array) -> void:
	for i in nombres.size():
		var b := Button.new()
		b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		b.offset_left = -246.0
		b.offset_right = -16.0
		b.offset_top = 70.0 + i * 74.0
		b.offset_bottom = 70.0 + i * 74.0 + 66.0
		var col: Color = colores[i]
		UiEstilo.boton(b, Color(0.04, 0.07, 0.2, 0.7), col.lightened(0.2), 16)
		var fila := HBoxContainer.new()
		fila.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fila.offset_left = 8.0
		fila.offset_right = -8.0
		fila.add_theme_constant_override("separation", 10)
		fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(fila)
		var ico := Panel.new()
		ico.custom_minimum_size = Vector2(46, 46)
		ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		sb.set_corner_radius_all(23)
		sb.border_color = Color(1, 1, 1, 0.85)
		sb.set_border_width_all(2)
		ico.add_theme_stylebox_override("panel", sb)
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_child(ico)
		var col2 := VBoxContainer.new()
		col2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col2.alignment = BoxContainer.ALIGNMENT_CENTER
		col2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_child(col2)
		var lbl := Label.new()
		lbl.text = str(nombres[i]).split(" ")[0]
		lbl.add_theme_font_size_override("font_size", 18)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col2.add_child(lbl)
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(0, 10)
		bar.max_value = 1.0
		bar.value = 1.0
		bar.show_percentage = false
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color(0.45, 0.88, 0.36)
		fill.set_corner_radius_all(5)
		var fondo := StyleBoxFlat.new()
		fondo.bg_color = Color(0.03, 0.05, 0.14, 0.8)
		fondo.set_corner_radius_all(5)
		bar.add_theme_stylebox_override("fill", fill)
		bar.add_theme_stylebox_override("background", fondo)
		col2.add_child(bar)
		var num := Label.new()
		num.text = str(i + 1)
		num.add_theme_font_size_override("font_size", 20)
		num.add_theme_color_override("font_color", UiEstilo.ORO)
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_child(num)
		var idx := i
		b.button_down.connect(func() -> void: cambiar.emit(idx))
		add_child(b)
		_equipo.append({"b": b, "bar": bar, "lbl": lbl, "col": col})

func set_miembro(i: int, vida_frac: float, _energia_frac: float, vivo: bool) -> void:
	if i >= _equipo.size():
		return
	var m: Dictionary = _equipo[i]
	(m["bar"] as ProgressBar).value = vida_frac
	(m["b"] as Button).disabled = not vivo

func marcar_activo(i: int) -> void:
	for j in _equipo.size():
		var m: Dictionary = _equipo[j]
		var b: Button = m["b"]
		var activo := j == i
		b.modulate = Color(1, 1, 1, 1) if activo else Color(0.75, 0.75, 0.8, 0.8)
		b.offset_left = -258.0 if activo else -246.0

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
		b.custom_minimum_size = Vector2(300, 56)
		UiEstilo.boton(b, Color(0.05, 0.09, 0.24, 0.92), UiEstilo.ORO, 14)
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
