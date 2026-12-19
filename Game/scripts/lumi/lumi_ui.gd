extends CanvasLayer
## Interfaz de Lumi: boton para llamarla, cuadro de dialogo con retrato y escritura progresiva,
## opciones de respuesta, boton de consejos e historial. Paleta: negro, blanco, plata, dorado y azules.

const Dialogue := preload("res://scripts/lumi/lumi_dialogue.gd")
const History := preload("res://scripts/lumi/lumi_history.gd")
const PORTRAIT := "res://art/lumi/lumi_portrait.png"
const TICK_SOUND := "res://audio/lumi_tick.ogg"   ## Pendiente: aun no existe el sonido.

signal dialogo_iniciado
signal dialogo_terminado
signal linea_mostrada(id: String, emocion: String, accion: String)

var dialogue := Dialogue.new()
var history := History.new()

var _call_button: Button
var _panel: PanelContainer
var _name_label: Label
var _text_label: Label
var _choices: HBoxContainer
var _history_box: VBoxContainer
var _history_scroll: ScrollContainer
var voz_activada := true      ## Voz del sistema en espanol (TTS de Android). Pendiente: voces grabadas.
var _voz_id := ""
var _tick: AudioStreamPlayer
var _current_id := ""
var _current_text := ""
var _elapsed := 0.0
var _last_tick := 0

func _ready() -> void:
	layer = 20
	dialogue.load_locale(TranslationServer.get_locale().substr(0, 2))
	if dialogue.ids().is_empty():
		dialogue.load_locale("es")
	history.load_from_disk()
	_elegir_voz()
	_build()

func _elegir_voz() -> void:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return
	var voces := DisplayServer.tts_get_voices_for_language("es")
	if not voces.is_empty():
		_voz_id = voces[0]

func _hablar(texto: String) -> void:
	if not voz_activada or _voz_id == "":
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(texto, _voz_id, 90, 1.35, 1.05)

func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_call_button = Button.new()
	_call_button.text = "Lumi"
	_call_button.custom_minimum_size = Vector2(96, 96)
	_call_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_call_button.offset_left = 16.0
	_call_button.offset_right = 112.0
	_call_button.offset_top = -116.0
	_call_button.offset_bottom = -20.0
	_apply_style(_call_button, 48)
	if ResourceLoader.exists(PORTRAIT):
		_call_button.icon = load(PORTRAIT)
		_call_button.expand_icon = true
		_call_button.text = ""
	_call_button.pressed.connect(_on_call)
	root.add_child(_call_button)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 126
	_panel.offset_right = -300
	_panel.offset_top = -200
	_panel.offset_bottom = -16
	_panel.visible = false
	_apply_style(_panel, 24)
	_panel.gui_input.connect(_on_panel_input)
	root.add_child(_panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_panel.add_child(row)
	if ResourceLoader.exists(PORTRAIT):
		var portrait := TextureRect.new()
		portrait.texture = load(PORTRAIT)
		portrait.custom_minimum_size = Vector2(150, 150)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		row.add_child(portrait)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	_name_label = Label.new()
	_name_label.add_theme_color_override("font_color", Color("ffd36b"))
	col.add_child(_name_label)
	_text_label = Label.new()
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_text_label)
	_choices = HBoxContainer.new()
	col.add_child(_choices)

	_history_scroll = ScrollContainer.new()
	_history_scroll.custom_minimum_size = Vector2(0, 110)
	_history_scroll.visible = false
	_history_box = VBoxContainer.new()
	_history_scroll.add_child(_history_box)
	col.add_child(_history_scroll)

	if ResourceLoader.exists(TICK_SOUND):
		_tick = AudioStreamPlayer.new()
		_tick.stream = load(TICK_SOUND)
		_tick.volume_db = -12.0
		add_child(_tick)

func _apply_style(c: Control, radius: int) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.16, 0.92)
	sb.border_color = Color("ffd36b")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(12)
	c.add_theme_stylebox_override("panel" if c is PanelContainer else "normal", sb)

func _on_call() -> void:
	if _panel.visible:
		cerrar()
	else:
		abrir("regreso")

## Abre el dialogo en la linea indicada.
func abrir(id: String) -> void:
	if not dialogue.has_line(id):
		return
	_panel.visible = true
	dialogo_iniciado.emit()
	_show_line(id)

func cerrar() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		DisplayServer.tts_stop()
	_panel.visible = false
	_history_scroll.visible = false
	history.save_to_disk()
	dialogo_terminado.emit()

func _show_line(id: String) -> void:
	var linea := dialogue.get_line(id)
	_current_id = id
	_current_text = str(linea.get("texto", ""))
	_elapsed = 0.0
	_last_tick = 0
	_name_label.text = dialogue.nombre
	_text_label.text = _current_text
	_text_label.visible_characters = 0
	history.add(id, _current_text)
	_hablar(_current_text)
	_clear_choices()
	linea_mostrada.emit(id, str(linea.get("emocion", "feliz")), str(linea.get("accion", "")))

func _clear_choices() -> void:
	for c in _choices.get_children():
		c.queue_free()

func _process(delta: float) -> void:
	if not _panel.visible or _current_id == "":
		return
	_elapsed += delta
	var n := Dialogue.visible_chars(_current_text, _elapsed)
	_text_label.visible_characters = n
	if _tick != null and n - _last_tick >= 2 and n < _current_text.length():
		_tick.play()
		_last_tick = n
	if Dialogue.is_finished(_current_text, _elapsed) and _choices.get_child_count() == 0:
		_build_choices()

func _build_choices() -> void:
	var linea := dialogue.get_line(_current_id)
	if linea.has("opciones"):
		var i := 0
		for o in linea["opciones"]:
			_add_choice(str(o.get("texto", "")), _on_choice.bind(i))
			i += 1
		return
	if dialogue.next_id(_current_id) != "":
		_add_choice("Continuar", _on_continue)
	_add_choice("Consejo", _on_advice)
	_add_choice("Historial", _on_history)
	_add_choice("Voz: sí" if voz_activada else "Voz: no", _on_voice)
	_add_choice("Cerrar", cerrar)

func _add_choice(text: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(110, 44)
	b.pressed.connect(callback)
	_choices.add_child(b)

func _on_choice(index: int) -> void:
	var nxt := dialogue.next_id(_current_id, index)
	if nxt != "":
		_show_line(nxt)

func _on_continue() -> void:
	_show_line(dialogue.next_id(_current_id))

func _on_advice() -> void:
	var tips := dialogue.advice_ids()
	_show_line(str(tips.pick_random()) if not tips.is_empty() else "sin_consejos")

func _on_voice() -> void:
	voz_activada = not voz_activada
	if not voz_activada and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		DisplayServer.tts_stop()
	_clear_choices()
	_build_choices()

func _on_history() -> void:
	_history_scroll.visible = not _history_scroll.visible
	for c in _history_box.get_children():
		c.queue_free()
	for e in history.entries:
		var l := Label.new()
		l.text = "• " + str(e["text"])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(300, 0)
		_history_box.add_child(l)

## Tocar el cuadro completa la escritura al instante.
func _on_panel_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed):
		_elapsed = 9999.0
