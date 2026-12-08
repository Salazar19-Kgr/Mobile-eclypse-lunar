extends SceneTree
## Ejecutar: godot --headless --path Game --script res://tests/run_tests.gd
## Sale con codigo 0 si todo pasa y 1 si algo falla.

const GraphicsSettings := preload("res://scripts/settings/graphics_settings.gd")

var _fallos := 0
var _total := 0

func _check(nombre: String, condicion: bool) -> void:
	_total += 1
	if condicion:
		print("OK   ", nombre)
	else:
		_fallos += 1
		print("FALLA ", nombre)

func _init() -> void:
	var gs := GraphicsSettings.new()
	_check("por defecto: calidad baja", gs.quality == "low")
	_check("por defecto: 30 FPS", gs.fps_limit == 30)
	_check("subir calidad pide reinicio", gs.requires_restart("high"))
	_check("misma calidad no pide reinicio", not gs.requires_restart("low"))
	var r := gs.set_quality("high")
	_check("set_quality alta ok y con reinicio", r.ok and r.restart)
	r = gs.set_quality("low")
	_check("bajar calidad es inmediato", r.ok and not r.restart)
	r = gs.set_quality("ultra")
	_check("calidad invalida se rechaza", not r.ok and gs.quality == "low")
	_check("60 FPS permitido", gs.set_fps(60) and gs.fps_limit == 60)
	_check("144 FPS rechazado", not gs.set_fps(144) and gs.fps_limit == 60)
	var ruta := "user://test_graphics.cfg"
	gs.set_quality("medium")
	_check("guardar ajustes", gs.save_to_disk(ruta) == OK)
	var gs2 := GraphicsSettings.new()
	gs2.load_from_disk(ruta)
	_check("cargar ajustes", gs2.quality == "medium" and gs2.fps_limit == 60)
	print("%d pruebas, %d fallos" % [_total, _fallos])
	quit(1 if _fallos > 0 else 0)
