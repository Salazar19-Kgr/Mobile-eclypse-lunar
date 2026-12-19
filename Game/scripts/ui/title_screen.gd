extends Control
## Pantalla de titulo: Continuar / Nuevo viaje, nombre del Portador y prologo. Emite elegido({"nuevo": bool, "nombre": String}).

signal elegido(opcion)

const UiEstilo := preload("res://scripts/ui/ui_estilo.gd")
const ARTE := "res://art/menu/arte_clave.jpg"
const COLORES := [Color("3fb8ff"), Color("9fe8ff"), Color("ff6b4a"), Color("7dffc8"), Color("e0a85c"), Color("8fe35c")]
const PROLOGO := [
	"Cada mil años la Luna cruza ante el Corazón del Cielo, y el mundo contiene el aliento.",
	"Esta vez el eclipse se rompió. La Luna estalló en seis Esquirlas que cayeron en seis naciones.",
	"Los elementos enloquecieron. Y tú despiertas en Lunaria con una marca de luna creciente en la mano.",
	"Alguien te espera: una pequeña luz que dice conocerte."]

var _t := 0.0
var _estrellas := PackedVector2Array()
var _hay_guardado := false
var _confirmar := false
var _fase := "menu"
var _i := 0
var _panel: VBoxContainer
var _texto: Label
var _nombre: LineEdit
var _btn_nuevo: Button
var _arte: TextureRect
var _brillos: Control

## Capa de efectos: luna que pulsa, motas de luz que suben y una estrella fugaz.
class Brillos extends Control:
	var t := 0.0
	var motas: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		for i in 70:
			motas.append(Vector4(rng.randf(), rng.randf(), rng.randf_range(0.01, 0.045), rng.randf() * TAU))
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat

	func _process(d: float) -> void:
		t += d
		queue_redraw()

	func _draw() -> void:
		var s := size
		var luna := Vector2(s.x * 0.66, s.y * 0.14)
		var pulso := 0.5 + 0.5 * sin(t * 1.3)
		for k in 6:
			draw_circle(luna, s.y * (0.06 + 0.035 * k) * (1.0 + 0.05 * pulso), Color(0.7, 0.8, 1.0, (0.07 - 0.01 * k) * (0.7 + 0.5 * pulso)))
		for m in motas:
			var mv: Vector4 = m
			var y := fposmod(mv.y - t * mv.z, 1.0)
			var x := mv.x + sin(t * 0.6 + mv.w) * 0.012
			var a := clampf(0.35 + 0.45 * sin(t * 2.0 + mv.w * 3.0), 0.0, 1.0)
			draw_circle(Vector2(x * s.x, y * s.y), 1.6 + 1.8 * fmod(mv.w, 1.0), Color(0.85, 0.92, 1.0, a))
		var tl := fposmod(t, 7.0)
		if tl < 0.9:
			var p := tl / 0.9
			var cabeza := Vector2(s.x * (0.15 + 0.5 * p), s.y * (0.05 + 0.3 * p))
			var cola := cabeza - Vector2(s.x * 0.12, s.y * 0.08)
			draw_line(cola, cabeza, Color(1, 1, 1, 0.8 * (1.0 - p)), 3.0)
			draw_circle(cabeza, 4.0, Color(1, 1, 1, 0.9 * (1.0 - p)))
var _vel: ColorRect

func configurar(hay_guardado: bool) -> void:
	_hay_guardado = hay_guardado
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for k in 90:
		_estrellas.append(Vector2(rng.randf(), rng.randf()))
	# Arte clave (hecho por Pablo) de fondo; si no esta, se dibuja el cielo de siempre.
	if ResourceLoader.exists(ARTE):
		_arte = TextureRect.new()
		_arte.texture = load(ARTE)
		_arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_arte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_arte.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_arte)
		var sombra := ColorRect.new()
		sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sombra.color = Color(0.02, 0.03, 0.12, 0.18)
		add_child(sombra)
	_brillos = Brillos.new()
	_brillos.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_brillos)
	_vel = ColorRect.new()
	_vel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vel.color = Color(0.0, 0.0, 0.0, 0.0)
	add_child(_vel)
	var titulo := Label.new()
	titulo.text = "MOBILE ECLYPSE LUNAR"
	titulo.position = Vector2(36, 24)
	titulo.add_theme_font_size_override("font_size", 46)
	titulo.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
	titulo.add_theme_color_override("font_outline_color", Color(0.1, 0.15, 0.45))
	titulo.add_theme_constant_override("outline_size", 12)
	add_child(titulo)
	var sub := Label.new()
	sub.text = "KRYPTON ECOSYSTEM"
	sub.position = Vector2(40, 84)
	sub.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	sub.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.3))
	sub.add_theme_constant_override("outline_size", 6)
	add_child(sub)
	_panel = VBoxContainer.new()
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_left = -400.0
	_panel.offset_right = -36.0
	_panel.offset_top = -300.0
	_panel.offset_bottom = -36.0
	_panel.alignment = BoxContainer.ALIGNMENT_END
	_panel.add_theme_constant_override("separation", 14)
	_panel.modulate.a = 0.0
	add_child(_panel)
	_texto = Label.new()
	_texto.set_anchors_preset(Control.PRESET_CENTER)
	_texto.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_texto.grow_vertical = Control.GROW_DIRECTION_BOTH
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(520, 0)
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.add_theme_font_size_override("font_size", 26)
	_texto.modulate.a = 0.0
	add_child(_texto)
	_menu()

func _boton(texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(0, 64)
	b.add_theme_font_size_override("font_size", 22)
	UiEstilo.boton(b, Color(0.05, 0.09, 0.26, 0.86), UiEstilo.ORO, 32)
	b.pressed.connect(accion)
	_panel.add_child(b)
	return b

func _limpiar() -> void:
	for c in _panel.get_children():
		c.queue_free()

func _menu() -> void:
	_fase = "menu"
	_limpiar()
	if _hay_guardado:
		_boton("Continuar", func() -> void: elegido.emit({"nuevo": false, "nombre": ""}))
	_btn_nuevo = _boton("Nuevo viaje", _nuevo)
	# TEMPORAL (pruebas): entra sin nombre ni prologo, con una partida aparte. Se quitara cuando exista el inicio de sesion real.
	var inv := _boton("Entrar como invitado (prueba)", func() -> void: elegido.emit({"nuevo": true, "nombre": "Invitado", "invitado": true}))
	inv.modulate = Color(0.8, 0.9, 1.0, 0.85)

func _nuevo() -> void:
	if _hay_guardado and not _confirmar:
		_confirmar = true
		_btn_nuevo.text = "Toca otra vez: se borra tu progreso"
		return
	_limpiar()
	_fase = "nombre"
	_nombre = LineEdit.new()
	_nombre.placeholder_text = "Tu nombre"
	_nombre.text = "Portador"
	_nombre.max_length = 16
	_nombre.custom_minimum_size = Vector2(0, 60)
	_nombre.add_theme_font_size_override("font_size", 22)
	_nombre.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_panel.add_child(_nombre)
	_boton("Comenzar", _prologo)

func _prologo() -> void:
	_fase = "prologo"
	_i = 0
	_vel.color = Color(0.0, 0.0, 0.05, 0.62)
	_limpiar()
	_mostrar_linea()

func _mostrar_linea() -> void:
	_texto.text = PROLOGO[_i] + "\n\n(toca para continuar)"
	_texto.modulate.a = 0.0
	create_tween().tween_property(_texto, "modulate:a", 1.0, 0.8)

func _gui_input(event: InputEvent) -> void:
	if _fase != "prologo":
		return
	if event is InputEventMouseButton and event.pressed:
		_i += 1
		if _i >= PROLOGO.size():
			var nombre := _nombre.text.strip_edges()
			if nombre == "":
				nombre = "Portador"
			_fase = "fin"
			elegido.emit({"nuevo": true, "nombre": nombre})
		else:
			_mostrar_linea()

func _process(delta: float) -> void:
	_t += delta
	if _arte != null:
		_arte.pivot_offset = _arte.size * 0.5
		_arte.scale = Vector2.ONE * (1.03 + 0.025 * sin(_t * 0.25))
	if _panel != null and _panel.modulate.a < 1.0:
		_panel.modulate.a = minf(1.0, _panel.modulate.a + delta * 0.8)
	queue_redraw()

func _draw() -> void:
	if _arte != null:
		return
	var tam := get_size()
	var bandas := 16
	for k in bandas:
		var f := float(k) / bandas
		draw_rect(Rect2(0.0, tam.y * f, tam.x, tam.y / bandas + 1.0), Color(0.02, 0.03, 0.1).lerp(Color(0.12, 0.1, 0.3), f))
	for e in _estrellas:
		var a := 0.4 + 0.4 * sin(_t * 2.0 + e.x * 40.0)
		draw_circle(Vector2(e.x * tam.x, e.y * tam.y * 0.75), 1.5, Color(1, 1, 1, a))
	var c := Vector2(tam.x * 0.5, tam.y * 0.38)
	var r := minf(tam.x, tam.y) * 0.17
	for k in 6:
		draw_arc(c, r * (1.0 + 0.03 * k), 0.0, TAU, 64, Color(1.0, 0.9, 0.6, 0.28 - 0.04 * k), 3.0 + 2.0 * k)
	draw_circle(c, r, Color(0.02, 0.03, 0.08))
	draw_arc(c, r, 0.0, TAU, 64, Color(0.9, 0.95, 1.0, 0.9), 3.0)
	for k in 6:
		var ang := _t * 0.15 + k * TAU / 6.0
		var p := c + Vector2(cos(ang), sin(ang)) * r * 1.7
		var u := Vector2(cos(ang), sin(ang))
		var v := Vector2(-u.y, u.x)
		draw_colored_polygon(PackedVector2Array([p + u * 14.0, p + v * 8.0, p - u * 10.0, p - v * 8.0]), COLORES[k])
