extends Control
## Menu principal de MOBILE ECLYPSE LUNAR.
## No inicia el mundo automaticamente: solo "Continuar" o "Entrar como invitado" emiten la señal.

signal elegido(opcion)

const UiEstilo := preload("res://scripts/ui/ui_estilo.gd")
const ARTE := "res://art/menu/arte_clave.jpg"
const LUMI_RETRATO := "res://art/lumi/lumi_portrait.png"
const PROLOGO := [
	"Cada mil años la Luna cruza ante el Corazón del Cielo, y el mundo contiene el aliento.",
	"Esta vez el eclipse se rompió. Sus fragmentos alteraron el equilibrio de las naciones.",
	"Despiertas en Lunaria con una marca desconocida en la mano.",
	"Una pequeña luz parece estar esperándote."
]

var _hay_guardado := false
var _confirmar := false
var _fase := "menu"
var _i := 0
var _nombre: LineEdit
var _texto: Label
var _fondo: TextureRect
var _brillos: Control
var _overlay: Control
var _menu_root: Control
var _panel_accion: VBoxContainer
var _nav_actual := "Inicio"
var _t := 0.0

class Brillos extends Control:
	var t := 0.0
	var motas: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rng := RandomNumberGenerator.new()
		rng.seed = 2026
		for i in 85:
			motas.append(Vector4(rng.randf(), rng.randf(), rng.randf_range(0.012, 0.05), rng.randf() * TAU))

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var s := size
		for m in motas:
			var v: Vector4 = m
			var y := fposmod(v.y - t * v.z, 1.0)
			var x := v.x + sin(t * 0.45 + v.w) * 0.009
			var alpha := 0.25 + 0.45 * (0.5 + 0.5 * sin(t * 1.8 + v.w))
			draw_circle(Vector2(x * s.x, y * s.y), 1.2 + fmod(v.w, 1.8), Color(0.72, 0.88, 1.0, alpha))
		var moon := Vector2(s.x * 0.73, s.y * 0.18)
		var pulse := 0.5 + 0.5 * sin(t * 0.9)
		for k in 5:
			draw_arc(moon, s.y * (0.07 + 0.025 * k) * (1.0 + pulse * 0.025), 0.0, TAU, 64,
				Color(0.65, 0.82, 1.0, 0.11 - k * 0.015), 2.0)

func configurar(hay_guardado: bool) -> void:
	_hay_guardado = hay_guardado
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_construir_fondo()
	_construir_menu()

func _construir_fondo() -> void:
	var base := ColorRect.new()
	base.color = Color("080d2c")
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)

	if ResourceLoader.exists(ARTE):
		_fondo = TextureRect.new()
		_fondo.texture = load(ARTE)
		_fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_fondo)

	var sombra := ColorRect.new()
	sombra.color = Color(0.015, 0.025, 0.10, 0.42)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sombra)

	_brillos = Brillos.new()
	_brillos.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_brillos)

func _construir_menu() -> void:
	_menu_root = Control.new()
	_menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_menu_root)

	# Encabezado y marca.
	var logo := Label.new()
	logo.text = "☾  MOBILE\n   ECLYPSE LUNAR"
	logo.position = Vector2(26, 18)
	logo.add_theme_font_size_override("font_size", 31)
	logo.add_theme_color_override("font_color", Color("f5f0ff"))
	logo.add_theme_color_override("font_outline_color", Color("17265f"))
	logo.add_theme_constant_override("outline_size", 6)
	_menu_root.add_child(logo)

	var ecosystem := Label.new()
	ecosystem.text = "KRYPTON ECOSYSTEM"
	ecosystem.position = Vector2(35, 91)
	ecosystem.add_theme_font_size_override("font_size", 12)
	ecosystem.add_theme_color_override("font_color", Color("a9dcff"))
	_menu_root.add_child(ecosystem)

	# Perfil del viajero.
	var perfil := _panel(Vector2(24, 132), Vector2(270, 88), Color(0.035, 0.07, 0.19, 0.82), Color("8edcff"))
	var avatar := TextureRect.new()
	if ResourceLoader.exists(LUMI_RETRATO):
		avatar.texture = load(LUMI_RETRATO)
		avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		avatar.custom_minimum_size = Vector2(62, 62)
		perfil.add_child(avatar)
	var datos := VBoxContainer.new()
	datos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	perfil.add_child(datos)
	var usuario := Label.new()
	usuario.text = "Viajero"
	usuario.add_theme_font_size_override("font_size", 20)
	usuario.add_theme_color_override("font_color", Color("fff3d4"))
	datos.add_child(usuario)
	var nivel := Label.new()
	nivel.text = "Nv. 1     EXP  0 / 1000"
	nivel.add_theme_font_size_override("font_size", 13)
	nivel.add_theme_color_override("font_color", Color("c6d9ff"))
	datos.add_child(nivel)

	# Navegación lateral.
	var nav := VBoxContainer.new()
	nav.position = Vector2(24, 238)
	nav.custom_minimum_size = Vector2(230, 0)
	nav.add_theme_constant_override("separation", 7)
	_menu_root.add_child(nav)
	for item in ["Inicio", "Personajes", "Inventario", "Misiones", "Mapa", "Eventos", "Ajustes"]:
		_boton(nav, item, Vector2(220, 48), func(): _abrir_seccion(item), item == "Inicio")

	# Recursos superiores derechos.
	var recursos := _panel(Vector2(0, 22), Vector2(300, 52), Color(0.025, 0.045, 0.14, 0.78), Color("8dcfff"))
	recursos.anchor_left = 1.0
	recursos.anchor_right = 1.0
	recursos.offset_left = -324
	recursos.offset_right = -24
	var monedas := Label.new()
	monedas.text = "✧  160       ◉  25 000"
	monedas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	monedas.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	monedas.add_theme_font_size_override("font_size", 18)
	monedas.add_theme_color_override("font_color", Color("fff0c8"))
	recursos.add_child(monedas)

	# Tarjetas informativas del lado derecho.
	var tarjetas := VBoxContainer.new()
	tarjetas.anchor_left = 1.0
	tarjetas.anchor_right = 1.0
	tarjetas.anchor_top = 0.22
	tarjetas.anchor_bottom = 0.22
	tarjetas.offset_left = -330
	tarjetas.offset_right = -24
	tarjetas.offset_top = 0
	tarjetas.offset_bottom = 250
	tarjetas.add_theme_constant_override("separation", 12)
	_menu_root.add_child(tarjetas)
	_tarjeta(tarjetas, "FESTIVAL LUNAR", "Eventos especiales y recompensas", "Ver eventos", func(): _abrir_seccion("Eventos"))
	_tarjeta(tarjetas, "CRÓNICAS DEL ECLIPSE", "Un mundo espera más allá del umbral", "Ver misiones", func(): _abrir_seccion("Misiones"))

	# Panel principal de acciones: no entra al mundo por sí solo.
	_panel_accion = VBoxContainer.new()
	_panel_accion.anchor_left = 1.0
	_panel_accion.anchor_right = 1.0
	_panel_accion.anchor_top = 1.0
	_panel_accion.anchor_bottom = 1.0
	_panel_accion.offset_left = -330
	_panel_accion.offset_right = -24
	_panel_accion.offset_top = -190
	_panel_accion.offset_bottom = -28
	_panel_accion.add_theme_constant_override("separation", 10)
	_menu_root.add_child(_panel_accion)

	var continuar := _boton(_panel_accion, "✦  CONTINUAR VIAJE  →", Vector2(300, 68),
		func(): elegido.emit({"nuevo": false, "nombre": ""}), true)
	continuar.add_theme_font_size_override("font_size", 23)
	continuar.visible = _hay_guardado

	var nuevo := _boton(_panel_accion, "＋  NUEVO VIAJE", Vector2(300, 52), _nuevo, false)
	nuevo.visible = true
	var invitado := _boton(_panel_accion, "Entrar como invitado · PRUEBA", Vector2(300, 48),
		func(): elegido.emit({"nuevo": true, "nombre": "Invitado", "invitado": true}), false)
	invitado.add_theme_font_size_override("font_size", 16)

	# Barra inferior secundaria.
	var inferior := HBoxContainer.new()
	inferior.anchor_left = 0.5
	inferior.anchor_right = 0.5
	inferior.anchor_top = 1.0
	inferior.anchor_bottom = 1.0
	inferior.offset_left = -320
	inferior.offset_right = 320
	inferior.offset_top = -70
	inferior.offset_bottom = -18
	inferior.add_theme_constant_override("separation", 8)
	_menu_root.add_child(inferior)
	for item in ["Tienda", "Pase lunar", "Deseos", "Amigos", "Logros", "Salir"]:
		_boton(inferior, item, Vector2(100, 44), func(): _abrir_seccion(item), false)

	# Mensaje de Lumi.
	var lumi := Label.new()
	lumi.text = "Lumi: ¡Hola, viajero! ¿Listo para una nueva aventura?"
	lumi.anchor_left = 0.02
	lumi.anchor_right = 0.48
	lumi.anchor_top = 1.0
	lumi.anchor_bottom = 1.0
	lumi.offset_top = -116
	lumi.offset_bottom = -76
	lumi.add_theme_font_size_override("font_size", 15)
	lumi.add_theme_color_override("font_color", Color("fff4df"))
	lumi.add_theme_color_override("font_outline_color", Color("10163c"))
	lumi.add_theme_constant_override("outline_size", 4)
	_menu_root.add_child(lumi)

	# Capa modal para las secciones que se implementarán en fases posteriores.
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	_menu_root.add_child(_overlay)

func _panel(pos: Vector2, tam: Vector2, bg: Color, borde: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = pos
	p.custom_minimum_size = tam
	p.add_theme_stylebox_override("panel", UiEstilo.caja(bg, borde, 18, 2))
	_menu_root.add_child(p)
	return p

func _boton(parent: Control, texto: String, tam: Vector2, accion: Callable, destacado: bool) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = tam
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 17)
	var fondo := Color(0.16, 0.30, 0.62, 0.88) if destacado else Color(0.035, 0.07, 0.20, 0.88)
	var borde := Color("ffe0a0") if destacado else Color("8cbde9")
	UiEstilo.boton(b, fondo, borde, 15)
	b.pressed.connect(accion)
	parent.add_child(b)
	return b

func _tarjeta(parent: Control, titulo: String, detalle: String, accion_texto: String, accion: Callable) -> void:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(290, 105)
	p.add_theme_stylebox_override("panel", UiEstilo.caja(Color(0.035, 0.055, 0.17, 0.86), Color("9bb9f2"), 16, 2))
	parent.add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	p.add_child(col)
	var t := Label.new()
	t.text = titulo
	t.add_theme_font_size_override("font_size", 17)
	t.add_theme_color_override("font_color", Color("ffe4ac"))
	col.add_child(t)
	var d := Label.new()
	d.text = detalle
	d.add_theme_font_size_override("font_size", 13)
	d.add_theme_color_override("font_color", Color("e2eaff"))
	col.add_child(d)
	var b := Button.new()
	b.text = accion_texto + "  →"
	b.custom_minimum_size = Vector2(0, 30)
	UiEstilo.boton(b, Color(0.12, 0.20, 0.42, 0.95), Color("a8d7ff"), 10)
	b.pressed.connect(accion)
	col.add_child(b)

func _abrir_seccion(nombre: String) -> void:
	if nombre == "Inicio":
		_overlay.visible = false
		return
	if nombre == "Salir":
		var confirm := ConfirmationDialog.new()
		confirm.dialog_text = "¿Quieres cerrar MOBILE ECLYPSE LUNAR?"
		add_child(confirm)
		confirm.confirmed.connect(func(): get_tree().quit())
		confirm.popup_centered()
		return
	for c in _overlay.get_children():
		c.queue_free()
	_overlay.visible = true
	var oscurecer := ColorRect.new()
	oscurecer.color = Color(0.01, 0.02, 0.08, 0.72)
	oscurecer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(oscurecer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-230, -125)
	panel.custom_minimum_size = Vector2(460, 250)
	panel.add_theme_stylebox_override("panel", UiEstilo.caja(Color(0.035, 0.06, 0.18, 0.98), Color("e4c47d"), 22, 3))
	_overlay.add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 15)
	panel.add_child(col)
	var titulo := Label.new()
	titulo.text = nombre
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 30)
	titulo.add_theme_color_override("font_color", Color("ffe3a7"))
	col.add_child(titulo)
	var descripcion := Label.new()
	descripcion.text = "Esta sección forma parte del menú principal.\nSu contenido jugable se integrará en la siguiente fase."
	descripcion.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	descripcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	descripcion.add_theme_font_size_override("font_size", 17)
	descripcion.add_theme_color_override("font_color", Color("e3eaff"))
	col.add_child(descripcion)
	var cerrar := Button.new()
	cerrar.text = "Volver al inicio"
	cerrar.custom_minimum_size = Vector2(0, 48)
	UiEstilo.boton(cerrar, Color(0.18, 0.30, 0.58), Color("ffe0a0"), 14)
	cerrar.pressed.connect(func(): _overlay.visible = false)
	col.add_child(cerrar)

func _nuevo() -> void:
	if _hay_guardado and not _confirmar:
		_confirmar = true
		for child in _panel_accion.get_children():
			if child is Button and child.text.find("NUEVO") >= 0:
				child.text = "CONFIRMAR NUEVO VIAJE (BORRA EL ANTERIOR)"
		return
	_overlay.visible = true
	for c in _overlay.get_children():
		c.queue_free()
	var oscurecer := ColorRect.new()
	oscurecer.color = Color(0.01, 0.02, 0.08, 0.82)
	oscurecer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(oscurecer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-220, -100)
	panel.custom_minimum_size = Vector2(440, 200)
	panel.add_theme_stylebox_override("panel", UiEstilo.caja(Color(0.035, 0.06, 0.18, 0.98), Color("e4c47d"), 20, 3))
	_overlay.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	var titulo := Label.new()
	titulo.text = "Nombra tu viaje"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 25)
	col.add_child(titulo)
	_nombre = LineEdit.new()
	_nombre.placeholder_text = "Nombre del viajero"
	_nombre.text = "Portador"
	_nombre.max_length = 16
	col.add_child(_nombre)
	var empezar := Button.new()
	empezar.text = "Comenzar prólogo"
	empezar.custom_minimum_size = Vector2(0, 48)
	UiEstilo.boton(empezar, Color(0.22, 0.34, 0.62), Color("ffe0a0"), 14)
	empezar.pressed.connect(_prologo)
	col.add_child(empezar)

func _prologo() -> void:
	_fase = "prologo"
	_i = 0
	_mostrar_linea()

func _mostrar_linea() -> void:
	for c in _overlay.get_children():
		c.queue_free()
	var oscurecer := ColorRect.new()
	oscurecer.color = Color(0.01, 0.02, 0.08, 0.88)
	oscurecer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(oscurecer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-260, -110)
	panel.custom_minimum_size = Vector2(520, 220)
	panel.add_theme_stylebox_override("panel", UiEstilo.caja(Color(0.035, 0.06, 0.18, 0.98), Color("e4c47d"), 20, 3))
	_overlay.add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(col)
	_texto = Label.new()
	_texto.text = PROLOGO[_i]
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_theme_font_size_override("font_size", 21)
	col.add_child(_texto)
	var siguiente := Button.new()
	siguiente.text = "Continuar  →"
	siguiente.custom_minimum_size = Vector2(0, 48)
	UiEstilo.boton(siguiente, Color(0.22, 0.34, 0.62), Color("ffe0a0"), 14)
	siguiente.pressed.connect(_siguiente_prologo)
	col.add_child(siguiente)

func _siguiente_prologo() -> void:
	_i += 1
	if _i >= PROLOGO.size():
		var nombre := _nombre.text.strip_edges() if _nombre != null else "Portador"
		if nombre.is_empty():
			nombre = "Portador"
		elegido.emit({"nuevo": true, "nombre": nombre})
		return
	_mostrar_linea()

func _process(delta: float) -> void:
	_t += delta
	if _fondo != null:
		_fondo.pivot_offset = _fondo.size * 0.5
		_fondo.scale = Vector2.ONE * (1.015 + 0.012 * sin(_t * 0.22))
