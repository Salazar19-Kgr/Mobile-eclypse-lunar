extends Node
## Arranque del juego: carga los ajustes graficos y aplica el limite de FPS.

const GraphicsSettings := preload("res://scripts/settings/graphics_settings.gd")
const LumiUI := preload("res://scripts/lumi/lumi_ui.gd")

func _ready() -> void:
	var gs := GraphicsSettings.new()
	gs.load_from_disk()
	Engine.max_fps = gs.fps_limit
	print("Mobile Eclypse Lunar - calidad: %s, FPS: %d" % [gs.quality, gs.fps_limit])
	add_child(LumiUI.new())
