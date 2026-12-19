extends CanvasLayer
## Menu del juego: Misiones, Deseos (gacha) y Eventos. Se abre desde el boton Menu del HUD.

const UiEstilo := preload("res://scripts/ui/ui_estilo.gd")
const Gacha := preload("res://scripts/progress/gacha.gd")
const EventManager := preload("res://scripts/progress/event_manager.gd")

signal cerrado
signal recursos_cambiados

const COLOR_RAREZA := {5: Color(1.0, 0.82, 0.3), 4: Color(0.78, 0.55, 1.0), 2: Color(0.75, 0.8, 0.9)}

var _save
var _quests
var _banners := {}
var _eventos := {}
var _pjs := {}
var _seg_dia := 86400.0
var _rng := RandomNumberGenerator.new()
var _caja: VBoxContainer
var _pagina := "misiones"
var _banner_i := 0
var _ultimo: Array = []

func configurar(save, quests, banners: Dictionary, eventos: Dictionary, personajes: Array, modo_prueba: bool) -> void:
	layer = 20
	_save = save
	_quests = quests
	_banners = banners
	_eventos = eventos
	for p in personajes:
		_pjs[str(p["id"])] = p
	_seg_dia = float(eventos.get("segundos_por_dia_prueba", 300)) if modo_prueba else float(eventos.get("segundos_por_dia", 86400))
	_rng.randomize()
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	var fondo := ColorRect.new()
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color(0.02, 0.03, 0.1, 0.9)
	raiz.add_child(fondo)
	var margen := MarginContainer.new()
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for l in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + l, 24)
	raiz.add_child(margen)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	margen.add_child(col)
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 10)
	col.add_child(barra)
	for par in [["misiones", "Misiones"], ["deseos", "Deseos"], ["eventos", "Eventos"]]:
		var b := Button.new()
		b.text = par[1]
		b.custom_minimum_size = Vector2(150, 54)
		b.add_theme_font_size_override("font_size", 20)
		UiEstilo.boton(b, Color(0.05, 0.09, 0.26, 0.9), UiEstilo.ORO, 27)
		var id: String = par[0]
		b.pressed.connect(func() -> void: ir(id))
		barra.add_child(b)
	var relleno := Control.new()
	relleno.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.add_child(relleno)
	var cerrar := Button.new()
	cerrar.text = "Cerrar"
	cerrar.custom_minimum_size = Vector2(130, 54)
	cerrar.add_theme_font_size_override("font_size", 20)
	UiEstilo.boton(cerrar, Color(0.4, 0.12, 0.12, 0.92), Color(1.0, 0.6, 0.5), 27)
	cerrar.pressed.connect(func() -> void:
		cerrado.emit()
		queue_free())
	barra.add_child(cerrar)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	_caja = VBoxContainer.new()
	_caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_caja.add_theme_constant_override("separation", 10)
	scroll.add_child(_caja)
	ir("misiones")

func ir(pagina: String) -> void:
	_pagina = pagina
	for c in _caja.get_children():
		c.queue_free()
	match pagina:
		"misiones":
			_misiones()
		"deseos":
			_deseos()
		"eventos":
			_eventos_ui()

func _ahora() -> float:
	return Time.get_unix_time_from_system()

func _etiqueta(texto: String, tam: int = 20, color: Color = Color(0.95, 0.96, 1.0)) -> Label:
	var l := Label.new()
	l.text = texto
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	_caja.add_child(l)
	return l

func _boton(texto: String, accion: Callable, activo: bool = true) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(0, 56)
	b.add_theme_font_size_override("font_size", 20)
	UiEstilo.boton(b, Color(0.5, 0.36, 0.08, 0.95), UiEstilo.ORO, 18)
	b.disabled = not activo
	b.pressed.connect(accion)
	_caja.add_child(b)
	return b

func _nombre(id: String) -> String:
	return str(_pjs[id]["nombre"]) if _pjs.has(id) else id.replace("_", " ").capitalize()

# ---------- Misiones ----------
func _misiones() -> void:
	var m: Dictionary = _quests.actual()
	_etiqueta("Misiones  (%d/%d)" % [_quests.completadas(), _quests.misiones.size()], 30, UiEstilo.ORO)
	if m.is_empty():
		_etiqueta("¡Has completado todas las misiones principales disponibles!", 22)
		return
	_etiqueta(str(m["capitulo"]), 18, Color(0.7, 0.8, 1.0))
	_etiqueta("◆ " + str(m["titulo"]), 26, Color(1.0, 0.92, 0.65))
	_etiqueta(str(m["resumen"]), 18)
	_etiqueta(_quests.texto_objetivo(m), 22, Color(0.6, 1.0, 0.8))
	var r: Dictionary = m["recompensa"]
	_etiqueta("Recompensa: %d eclypsegemas, %d monedas, %d libros" % [int(r["eclypsegemas"]), int(r["monedas"]), int(r["libros"])], 18, UiEstilo.ORO)
	_etiqueta("Siguientes", 20, Color(0.7, 0.8, 1.0))
	var visto := 0
	var pasadas := false
	for x in _quests.misiones:
		if str(x["id"]) == str(m["id"]):
			pasadas = true
			continue
		if pasadas and visto < 3:
			_etiqueta("• " + str(x["titulo"]), 18, Color(0.8, 0.85, 0.95))
			visto += 1

# ---------- Deseos ----------
func _banner() -> Dictionary:
	return _banners["banners"][_banner_i]

func _deseos() -> void:
	var p: Dictionary = _banners["parametros"]
	var b := _banner()
	var e := Gacha.estado(_save, b)
	_etiqueta("Deseos", 30, UiEstilo.ORO)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	_caja.add_child(fila)
	var ant := Button.new()
	ant.text = "<"
	ant.custom_minimum_size = Vector2(70, 56)
	UiEstilo.boton(ant, Color(0.05, 0.09, 0.26, 0.9), UiEstilo.ORO, 18)
	ant.pressed.connect(func() -> void: _cambiar_banner(-1))
	fila.add_child(ant)
	var nom := Label.new()
	nom.text = str(b["nombre"])
	nom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.add_theme_font_size_override("font_size", 26)
	fila.add_child(nom)
	var sig := Button.new()
	sig.text = ">"
	sig.custom_minimum_size = Vector2(70, 56)
	UiEstilo.boton(sig, Color(0.05, 0.09, 0.26, 0.9), UiEstilo.ORO, 18)
	sig.pressed.connect(func() -> void: _cambiar_banner(1))
	fila.add_child(sig)
	if str(b["tipo"]) == "personaje":
		_etiqueta("5★ destacado: %s (siempre sale, sin 50/50)" % _nombre(str(b["destacado_5"])), 20, COLOR_RAREZA[5])
		var d4: Array = []
		for id in b["destacados_4"]:
			d4.append(_nombre(str(id)))
		_etiqueta("4★ destacados: " + ", ".join(d4), 18, COLOR_RAREZA[4])
	else:
		_etiqueta("Permanente: personajes y armas de 5★. A los %d tiros sin elegir te llevas uno a tu elección." % int(p["seleccion_permanente"]), 18)
	_etiqueta("Eclypsegemas: %d    Tiradas gratis: %d" % [int(_save.data.get("eclypsegemas", 0)), int(_save.data.get("tiradas", 0))], 20, Color(0.7, 0.9, 1.0))
	_etiqueta("Sin 5★: %d / %d    Sin 4★: %d / %d" % [int(e["sin5"]), int(p["garantia_5"]), int(e["sin4"]), int(p["garantia_4"])], 18)
	var c1 := Gacha.costo_gemas(_save, 1, p)
	var c10 := Gacha.costo_gemas(_save, 10, p)
	_boton("Tirar x1  (%d)" % int(p["coste_tirada"]), func() -> void: _tirar(1), c1 >= 0)
	_boton("Tirar x10  (%d)" % (10 * int(p["coste_tirada"])), func() -> void: _tirar(10), c10 >= 0)
	if not _ultimo.is_empty():
		_etiqueta("Resultado", 22, UiEstilo.ORO)
		for it in _ultimo:
			var rar := int(it["rareza"])
			var t := "%s %s" % ["★".repeat(rar), _nombre(str(it["id"]))]
			if bool(it.get("nuevo", false)):
				t += "   ¡NUEVO!"
			if bool(it.get("garantia_180", false)):
				t += "   (garantía de 180)"
			_etiqueta(t, 22, COLOR_RAREZA.get(rar, Color.WHITE))

func _cambiar_banner(d: int) -> void:
	var n: int = _banners["banners"].size()
	_banner_i = posmod(_banner_i + d, n)
	_ultimo = []
	ir("deseos")

func _tirar(n: int) -> void:
	var r := Gacha.tirar(_save, _banner(), _banners, n, _rng)
	if r.is_empty():
		return
	_ultimo = r
	_save.guardar()
	recursos_cambiados.emit()
	ir("deseos")

# ---------- Eventos ----------
func _eventos_ui() -> void:
	_etiqueta("Eventos", 30, UiEstilo.ORO)
	_etiqueta("Nada se pierde: los días que no entres se pueden recuperar y las recompensas se reclaman hasta unos días después de que termine el evento.", 16, Color(0.7, 0.85, 1.0))
	var ahora := _ahora()
	for ev in _eventos["eventos"]:
		if not ev.has("dias"):
			_etiqueta(str(ev["nombre"]), 22, Color(0.8, 0.85, 0.95))
			_etiqueta("Próximamente (%d días)." % int(ev["duracion_dias"]), 16, Color(0.7, 0.75, 0.9))
			continue
		var st := EventManager.estado(_save, str(ev["id"]), ahora)
		var abierto := EventManager.abierto(ev, st, ahora, _seg_dia)
		_etiqueta(str(ev["nombre"]), 24, Color(1.0, 0.92, 0.65))
		if not abierto:
			_etiqueta("Terminado.", 16)
			continue
		var hoy := EventManager.dia_actual(ev, st, ahora, _seg_dia)
		var pend := EventManager.reclamables(ev, st, ahora, _seg_dia)
		var estado := "Día %d de %d   Reclamados: %d" % [hoy, int(ev["duracion_dias"]), (st["reclamados"] as Array).size()]
		if EventManager.terminado(ev, st, ahora, _seg_dia):
			estado = "Terminó. Aún puedes reclamar lo pendiente."
		_etiqueta(estado, 16)
		var listo := ""
		var sig := -1
		for d in pend:
			if not EventManager.recompensa_de(ev, int(d)).is_empty():
				sig = int(d)
				break
		if sig < 0:
			_etiqueta("Sin recompensas por reclamar.", 16, Color(0.7, 0.75, 0.9))
			continue
		var r := EventManager.recompensa_de(ev, sig)
		var partes: Array = []
		for k in r:
			partes.append("%d %s" % [int(r[k]), str(k)])
		listo = "Reclamar día %d  (%s)" % [sig, ", ".join(partes)]
		var evc: Dictionary = ev
		var dia := sig
		_boton(listo, func() -> void: _reclamar(evc, dia))

func _reclamar(ev: Dictionary, dia: int) -> void:
	var r := EventManager.reclamar(_save, ev, dia, _ahora(), _seg_dia)
	if r.is_empty():
		return
	_save.guardar()
	recursos_cambiados.emit()
	ir("eventos")
