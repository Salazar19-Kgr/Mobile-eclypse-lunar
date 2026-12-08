extends Node
## Arranque del juego: carga los ajustes graficos y aplica el limite de FPS.

const GraphicsSettings := preload("res://scripts/settings/graphics_settings.gd")

func _ready() -> void:
	var gs := GraphicsSettings.new()
	gs.load_from_disk()
	Engine.max_fps = gs.fps_limit
	print("Mobile Eclypse Lunar - calidad: %s, FPS: %d" % [gs.quality, gs.fps_limit])
