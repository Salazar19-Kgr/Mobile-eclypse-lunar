extends Control
## Regalo de bienvenida: se elige 1 personaje de 5 estrellas (de 3) y 3 de 4 estrellas, cada uno con su arma.
## Emite listo({"cinco": id, "cuatro": [ids]}).

signal listo(eleccion)

const UiEstilo := preload("res://scripts/ui/ui_estilo.gd")
const ARTE := "res://art/menu/arte_clave.jpg"
const TIPOS := {"sword": "Espada", "spear": "Lanza", "bow": "Arco", "catalyst": "Catalizador"}

var _pjs := {}
var _armas := {}
var _regalo := {}
var _elementos := {}
var _fase := 0
var _sel5 := ""
var _sel4: Array = []
var _titulo: Label
var _sub: Label
var _caja: VBoxContainer
var _info: Label
var _btn: Button

func configurar(personajes: Array, armas: Dictionary, regalo: Dictionary, elementos: Dictionary) -> void:
	for p in personajes:
		_pjs[str(p["id"])] = p
	_armas = armas
	_regalo = regalo
	_elementos = elementos
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fondo := ColorRect.new()
	fondo.color = Color(0.03, 0.04, 0.12)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	if ResourceLoader.exists(ARTE):
		var arte := TextureRect.new()
		arte.texture = load(ARTE)
		arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		arte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		arte.modulate = Color(0.35, 0.4, 0.6)
		add_child(arte)
	var margen := MarginContainer.new()
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 28)
	add_child(margen)
	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 12)
	margen.add_child(raiz)
	_titulo = Label.new()
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 36)
	_titulo.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
	raiz.add_child(_titulo)
	_sub = Label.new()
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	raiz.add_child(_sub)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	raiz.add_child(scroll)
	_caja = VBoxContainer.new()
	_caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_caja)
	_info = Label.new()
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	raiz.add_child(_info)
	_btn = Button.new()
	_btn.custom_minimum_size = Vector2(0, 64)
	_btn.add_theme_font_size_override("font_size", 24)
	UiEstilo.boton(_btn, Color(0.5, 0.36, 0.08, 0.95), UiEstilo.ORO, 32)
	_btn.pressed.connect(_siguiente)
	raiz.add_child(_btn)
	_mostrar()

func _texto(id: String) -> String:
	var p: Dictionary = _pjs[id]
	var arma: Dictionary = _armas.get(id, {})
	var el := str(_elementos.get(str(p["elemento"]), {}).get("nombre", p["elemento"]))
	return "%s %s\n%s · %s: %s\n%s" % ["★".repeat(int(p["rareza"])), p["nombre"], el, TIPOS.get(str(p["arma"]), str(p["arma"])), arma.get("nombre", "?"), str(p["rol"]).capitalize()]

func _limpiar() -> void:
	for c in _caja.get_children():
		c.queue_free()

func _rejilla(opciones: Array, multiple: bool) -> void:
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_caja.add_child(g)
	var botones := {}
	for id in opciones:
		var b := Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.text = _texto(str(id))
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_stylebox_override("normal", UiEstilo.caja(Color(0.05, 0.09, 0.24, 0.9), Color(0.5, 0.6, 0.9), 18))
		b.add_theme_stylebox_override("hover", UiEstilo.caja(Color(0.08, 0.13, 0.34, 0.95), UiEstilo.ORO, 18))
		b.add_theme_stylebox_override("pressed", UiEstilo.caja(Color(0.45, 0.33, 0.08, 0.95), Color.WHITE, 18, 4))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.custom_minimum_size = Vector2(0, 130)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_color_override("font_color", Color(str(_elementos.get(str(_pjs[id]["elemento"]), {}).get("color", "#ffffff"))).lightened(0.35))
		b.add_theme_color_override("font_pressed_color", Color.WHITE)
		var ident := str(id)
		b.toggled.connect(func(on: bool) -> void:
			if multiple:
				if on:
					if _sel4.size() >= int(_regalo["elige_4_estrellas"]["cantidad"]):
						botones[ident].set_pressed_no_signal(false)
					else:
						_sel4.append(ident)
				else:
					_sel4.erase(ident)
			else:
				_sel5 = ident if on else ""
				for k in botones:
					if k != ident:
						botones[k].set_pressed_no_signal(false)
			_refrescar())
		g.add_child(b)
		botones[ident] = b

func _mostrar() -> void:
	_limpiar()
	match _fase:
		0:
			_titulo.text = "¡Bienvenido, viajero!"
			_sub.text = "Antes de partir, tienes un regalo para empezar bien."
			var l := Label.new()
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.add_theme_font_size_override("font_size", 26)
			l.text = "%d eclypsegemas\n%d monedas\n%d libros de experiencia\n\n1 personaje de 5 estrellas a tu elección\n3 personajes de 4 estrellas a tu elección\nCada uno con su arma" % [int(_regalo["eclypsegemas"]), int(_regalo["monedas"]), int(_regalo["libros"])]
			_caja.add_child(l)
		1:
			_titulo.text = "Elige tu personaje de 5 estrellas"
			_sub.text = "Será el corazón de tu equipo junto al Portador."
			_rejilla(_regalo["elige_5_estrellas"]["opciones"], false)
		2:
			_titulo.text = "Elige 3 personajes de 4 estrellas"
			_sub.text = "Toca para elegir; vuelve a tocar para quitar."
			_rejilla(_regalo["elige_4_estrellas"]["opciones"], true)
		3:
			_titulo.text = "Tu equipo está listo"
			_sub.text = "Podrás conseguir más personajes con los eventos y las tiradas."
			var l := Label.new()
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.add_theme_font_size_override("font_size", 22)
			var t := "El Portador del Eclipse (siempre contigo)\n\n" + _texto(_sel5).replace("\n", " · ") + "\n"
			for id in _sel4:
				t += _texto(id).replace("\n", " · ") + "\n"
			l.text = t
			_caja.add_child(l)
	_refrescar()

func _refrescar() -> void:
	_info.text = ""
	match _fase:
		0:
			_btn.text = "Elegir mi equipo"
			_btn.disabled = false
		1:
			_btn.text = "Confirmar"
			_btn.disabled = _sel5 == ""
		2:
			var n := int(_regalo["elige_4_estrellas"]["cantidad"])
			_info.text = "%d / %d" % [_sel4.size(), n]
			_btn.text = "Confirmar"
			_btn.disabled = _sel4.size() != n
		3:
			_btn.text = "Comenzar el viaje"
			_btn.disabled = false

func _siguiente() -> void:
	if _fase >= 3:
		listo.emit({"cinco": _sel5, "cuatro": _sel4.duplicate()})
		return
	_fase += 1
	_mostrar()
