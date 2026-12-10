extends Node
## Arranque del juego: ajustes graficos, descarga de recursos, pantalla de titulo, mundo y la interfaz de Lumi.
## Viajar entre naciones reconstruye el mundo con el tema de la nacion elegida.

const GraphicsSettings := preload("res://scripts/settings/graphics_settings.gd")
const PrototypeWorld := preload("res://scripts/world/prototype_world.gd")
const LumiUI := preload("res://scripts/lumi/lumi_ui.gd")
const BootScreen := preload("res://scripts/content/boot_screen.gd")
const TitleScreen := preload("res://scripts/ui/title_screen.gd")
const SaveGame := preload("res://scripts/progress/save_game.gd")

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
	if op["nuevo"]:
		_save.nuevo(str(op["nombre"]))
		_save.guardar()
	elif not _save.cargar():
		_save.nuevo("Portador")
	_ui = LumiUI.new()
	add_child(_ui)
	_ui.linea_mostrada.connect(func(_id: String, _emocion: String, accion: String) -> void:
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
