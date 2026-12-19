extends Node
## Arranque del juego: ajustes graficos, descarga de recursos, pantalla de titulo, mundo y la interfaz de Lumi.
## Viajar entre naciones reconstruye el mundo con el tema de la nacion elegida.

const GraphicsSettings := preload("res://scripts/settings/graphics_settings.gd")
const PrototypeWorld := preload("res://scripts/world/prototype_world.gd")
const LumiUI := preload("res://scripts/lumi/lumi_ui.gd")
const BootScreen := preload("res://scripts/content/boot_screen.gd")
const TitleScreen := preload("res://scripts/ui/title_screen.gd")
const SaveGame := preload("res://scripts/progress/save_game.gd")
const WelcomeScreen := preload("res://scripts/ui/welcome_screen.gd")
const WelcomeGifts := preload("res://scripts/progress/welcome_gifts.gd")

var _gs
var _save
var _world: Node3D
var _ui: Node

func _ready() -> void:
	_gs = GraphicsSettings.new()
	_gs.load_from_disk()
	Engine.max_fps = _gs.fps_limit
	print("Mobile Eclypse Lunar - calidad: %s, FPS: %d" % [_gs.quality, _gs.fps_limit])
	var boot := BootScreen.new()
	add_child(boot)
	await boot.listo
	_save = SaveGame.new()
	var capa := CanvasLayer.new()
	capa.layer = 30
	add_child(capa)
	var titulo := TitleScreen.new()
	capa.add_child(titulo)
	titulo.configurar(SaveGame.existe())
	var op: Dictionary = await titulo.elegido
	capa.queue_free()
	if op.get("invitado", false):
		_save.nuevo_invitado()
		_save.guardar()
	elif op["nuevo"]:
		_save.nuevo(str(op["nombre"]))
		_save.guardar()
	elif not _save.cargar():
		_save.nuevo("Portador")
	if not bool(_save.data.get("bienvenida_hecha", false)):
		await _bienvenida()
	_ui = LumiUI.new()
	add_child(_ui)
	_ui.linea_mostrada.connect(func(_id: String, _emocion: String, accion: String) -> void:
		if _world != null and _world.quests != null:
			_world.quests.hablar("lumi")
		if accion != "" and _world != null and _world.companion != null:
			_world.companion.play_action(accion))
	_crear_mundo()
	if op["nuevo"]:
		await get_tree().create_timer(1.5).timeout
		_ui.abrir("saludo_inicial")

func _crear_mundo() -> void:
	_world = PrototypeWorld.new()
	add_child(_world)
	_world.build(_gs, _save)
	_world.viajar.connect(_viajar)
	if _world.combate != null:
		_world.combate.peligro.connect(func() -> void: _ui.abrir("peligro_vida"))
		_world.combate.victoria.connect(func() -> void: _ui.abrir("victoria"))

func _viajar(id: String) -> void:
	_save.data["nacion"] = id
	_save.guardar()
	Engine.time_scale = 1.0
	_world.queue_free()
	await get_tree().process_frame
	_crear_mundo()

func _leer(ruta: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	return d if d is Dictionary else {}

## Regalo de bienvenida: elegir personajes de 5 y 4 estrellas. Se repite hasta que la eleccion sea valida.
func _bienvenida() -> void:
	var regalo := _leer("res://data/bienvenida.json")
	var pjs: Array = _leer("res://data/personajes.json").get("personajes", [])
	var armas: Dictionary = _leer("res://data/armas.json").get("armas", {})
	var elementos: Dictionary = _leer("res://data/combate.json").get("elementos", {})
	while true:
		var capa := CanvasLayer.new()
		capa.layer = 30
		add_child(capa)
		var pantalla := WelcomeScreen.new()
		capa.add_child(pantalla)
		pantalla.configurar(pjs, armas, regalo, elementos)
		var eleccion: Dictionary = await pantalla.listo
		capa.queue_free()
		if WelcomeGifts.aplicar(_save, eleccion, regalo):
			_save.guardar()
			return
