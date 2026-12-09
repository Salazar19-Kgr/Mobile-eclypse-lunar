extends Node
## Arranque del juego: ajustes graficos, mundo de prueba de Lunaria y la interfaz de Lumi.

const GraphicsSettings := preload("res://scripts/settings/graphics_settings.gd")
const PrototypeWorld := preload("res://scripts/world/prototype_world.gd")
const LumiUI := preload("res://scripts/lumi/lumi_ui.gd")
const BootScreen := preload("res://scripts/content/boot_screen.gd")

func _ready() -> void:
	var gs := GraphicsSettings.new()
	gs.load_from_disk()
	Engine.max_fps = gs.fps_limit
	print("Mobile Eclypse Lunar - calidad: %s, FPS: %d" % [gs.quality, gs.fps_limit])
	var boot := BootScreen.new()
	add_child(boot)
	await boot.listo
	var world := PrototypeWorld.new()
	add_child(world)
	world.build(gs)
	var ui := LumiUI.new()
	add_child(ui)
	ui.linea_mostrada.connect(func(_id: String, _emocion: String, accion: String) -> void:
		if accion != "":
			world.companion.play_action(accion))
	if world.combate != null:
		world.combate.peligro.connect(func() -> void: ui.abrir("peligro_vida"))
		world.combate.victoria.connect(func() -> void: ui.abrir("victoria"))
