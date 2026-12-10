extends CanvasLayer
## Pantalla de entrada: "Preparando recursos". Descarga lo que falte, muestra el progreso y avisa de errores.

const Downloader := preload("res://scripts/content/pack_downloader.gd")
const PackManager := preload("res://scripts/content/pack_manager.gd")

signal listo

var _bar: ProgressBar
var _label: Label
var _retry: Button
var _dl: Node

func _ready() -> void:
	layer = 100
	var bg := ColorRect.new()
	bg.color = Color("050a22")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.custom_minimum_size = Vector2(520, 0)
	box.position = Vector2(-260, -60)
	add_child(box)
	var title := Label.new()
	title.text = "MOBILE ECLYPSE LUNAR"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("ffd36b"))
	box.add_child(title)
	_label = Label.new()
	_label.text = "Preparando recursos…"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_label)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(0, 22)
	_bar.show_percentage = false
	box.add_child(_bar)
	_retry = Button.new()
	_retry.text = "Reintentar"
	_retry.visible = false
	_retry.pressed.connect(_iniciar)
	box.add_child(_retry)
	_iniciar()

func _iniciar() -> void:
	_retry.visible = false
	_label.text = "Buscando recursos…"
	if _dl != null:
		_dl.queue_free()
	_dl = Downloader.new()
	add_child(_dl)
	_dl.hay_descarga.connect(func(total: int) -> void:
		_label.text = "Descargando recursos (%s)…" % PackManager.format_size(total))
	_dl.progreso.connect(func(hecho: int, total: int, nombre: String) -> void:
		_bar.max_value = max(total, 1)
		_bar.value = hecho
		_label.text = "Descargando %s: %s de %s" % [nombre, PackManager.format_size(hecho), PackManager.format_size(total)])
	_dl.terminado.connect(_on_terminado)
	_dl.start()

func _on_terminado(ok: bool, mensaje: String) -> void:
	if ok:
		listo.emit()
		queue_free()
	else:
		_label.text = mensaje
		_retry.visible = true
